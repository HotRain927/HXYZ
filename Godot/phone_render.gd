extends Node
# Use the campus meshes and PBR materials as-is. Work only on visibility,
# shadow rendering and the internal 3D resolution; touch UI stays native.
var view:Viewport
var sun:DirectionalLight3D
var player
var level:=2
var ceiling:=1.
var floor_scale:=.55
var elapsed:=0.
var frames:=0
var gpu_total:=0.
var misses:=0
var good:=0
var cooldown:=1.
var last_sample:=0
var last_cell:=Vector3i.MAX
var batches:Array=[]
var tuning:=true
var slow_frames:=0
var pressure:=0
var last_reduction:=0

func install(visitor,campus,light,environment:Environment):
    player=visitor
    sun=light
    view=get_viewport()
    view.use_occlusion_culling=true
    campus.index_nearby()
    # Cloud pixels still use the full source map. This only sizes the
    # filtered reflection cache refreshed as the sun or clouds move.
    if environment.sky:environment.sky.radiance_size=Sky.RADIANCE_SIZE_128
    view.size_changed.connect(resize)
    tuning=DisplayServer.get_name()!="headless" and not OS.get_cmdline_user_args().has("--fixed-profile")
    if tuning:RenderingServer.viewport_set_measure_render_time(view.get_viewport_rid(),true)
    # Bind the exact desktop sky and transport maps even when the device uses
    # a different texture compression family. Restore the sky on context loss.
    bind_sky(environment)
    get_window().focus_entered.connect(bind_sky.bind(environment))
    var model=campus.get_node("Model")
    var occlusion:={}
    var prepared:Dictionary={}
    var hits:=0
    if FileAccess.file_exists("res://mobile_walls.bin") and not OS.get_cmdline_user_args().has("--bake-walls"):
        var file=FileAccess.open_compressed("res://mobile_walls.bin",FileAccess.READ,FileAccess.COMPRESSION_ZSTD)
        if file:
            var records=file.get_var()
            if records is Dictionary:prepared=records
    var clusters:={}
    for item in model.get_children():
        if not item is MeshInstance3D:continue
        var kind=String(item.name).get_slice("_",0)
        if kind=="Fitout" and item.has_node("PupilDesks"):
            var desks=item.get_node("PupilDesks")
            var proxy=MeshInstance3D.new()
            proxy.mesh=item.get_node("DeskDistance").mesh
            proxy.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
            proxy.custom_aabb=desks.custom_aabb
            proxy.visibility_range_end=desks.visibility_range_end
            proxy.layers=desks.layers
            item.add_child(proxy)
            desks.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        if kind in ["Room","Bay","Stair","EndStair","WaterRoom","Hall"] and item.has_node("Distant"):
            # The far shell already contains the PC silhouettes and window cutouts.
            # Reuse its depth mesh in the shadow passes only; never alter visible materials.
            var shell=item.get_node("Distant")
            if item.cast_shadow==GeometryInstance3D.SHADOW_CASTING_SETTING_ON:
                var shade=MeshInstance3D.new()
                shade.mesh=shell.mesh
                shade.layers=item.layers
                shade.custom_aabb=item.get_aabb()
                shade.visibility_range_end=item.visibility_range_end
                shade.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
                item.add_child(shade)
                item.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        if kind in ["Room","A","B","C","D","Dining","Residence","Gym","Forum","Hall","Stair","EndStair"]:
            if not occlusion.has(item.mesh):
                # Offline triangles avoid GPU readbacks on the first frame.
                var entry:Array=prepared.get(String(item.name),[])
                if entry.size() in [2,4] and entry[0]==item.mesh.get_aabb() and entry[1]==item.mesh.get_surface_count():
                    var shape:ArrayOccluder3D
                    if entry.size()==4:
                        shape=ArrayOccluder3D.new()
                        shape.set_arrays(entry[2],entry[3])
                    occlusion[item.mesh]=shape
                    hits+=1
                else:
                    occlusion[item.mesh]=walls(item)
            if occlusion[item.mesh]!=null:
                var blocker=OccluderInstance3D.new()
                blocker.occluder=occlusion[item.mesh]
                item.add_child(blocker)
        if kind in ["Room","Bay","Stair","EndStair","WaterRoom","Hall"] and item.has_node("Distant"):
            var distant=item.get_node("Distant")
            var cell=Vector2i(floori(item.global_position.x/55.),floori(item.global_position.z/55.))
            var key=[cell,distant.mesh]
            if not clusters.has(key):clusters[key]=[]
            clusters[key].append(distant)
    print("CampusBoot prepared walls ",hits,"/",occlusion.size())
    for group in clusters.values():
        if group.size()<3:continue
        var center:Vector3=Vector3.ZERO
        for o in group:center+=o.global_position
        center/=group.size()
        var buffer=MultiMesh.new()
        buffer.transform_format=MultiMesh.TRANSFORM_3D
        buffer.mesh=group[0].mesh
        buffer.instance_count=group.size()
        var batch=MultiMeshInstance3D.new()
        batch.multimesh=buffer
        batch.visible=false
        campus.add_child(batch)
        batch.global_position=center
        var radius=0.
        for j in group.size():
            var o:MeshInstance3D=group[j]
            buffer.set_instance_transform(j,batch.global_transform.affine_inverse()*o.global_transform)
            radius=maxf(radius,center.distance_to(o.global_transform*o.get_aabb().get_center())+o.visibility_range_begin)
        batches.append([center,radius+12.,batch,group])
    update_clusters()

func bind_sky(environment:Environment):
    if not is_instance_valid(environment):return
    environment.background_mode=Environment.BG_SKY
    var sky=environment.sky
    if sky==null:
        sky=Sky.new()
        environment.sky=sky
    var mat=sky.sky_material as ShaderMaterial
    if not mat:
        mat=ShaderMaterial.new()
        sky.sky_material=mat
    mat.shader=preload("res://atmosphere.gdshader")
    mat.set_shader_parameter("clouds",preload("res://cumulus.png"))
    mat.set_shader_parameter("nimbus",preload("res://nimbus.png"))
    mat.set_shader_parameter("field",preload("res://weather_noise.png"))

# Only large opaque triangles from the rendered mesh. No approximate boxes
# across windows, gates, stairwells or passages. Reuse for identical rooms.
func walls(o:MeshInstance3D):
    var vertices:=PackedVector3Array()
    var indices:=PackedInt32Array()
    for slot in o.mesh.get_surface_count():
        var surface=o.get_active_material(slot)
        if surface is StandardMaterial3D:
            if surface.transparency!=BaseMaterial3D.TRANSPARENCY_DISABLED or "Glass" in surface.resource_name or surface.albedo_color.a<.999:continue
        elif not (surface is ShaderMaterial and surface.shader==preload("res://pavement.gdshader")):continue
        var data=o.mesh.surface_get_arrays(slot)
        if not data[Mesh.ARRAY_INDEX]:continue
        var pts:PackedVector3Array=data[Mesh.ARRAY_VERTEX]
        var ids:PackedInt32Array=data[Mesh.ARRAY_INDEX]
        for j in range(0,ids.size(),3):
            var a:=pts[ids[j]]
            var b:=pts[ids[j+1]]
            var c:=pts[ids[j+2]]
            if (b-a).cross(c-a).length_squared()<16.:continue
            var n:=vertices.size()
            vertices.append(a)
            vertices.append(b)
            vertices.append(c)
            indices.append(n)
            indices.append(n+1)
            indices.append(n+2)
    if vertices.is_empty():return null
    var wall:=ArrayOccluder3D.new()
    wall.set_arrays(vertices,indices)
    return wall

func update_clusters():
    var camera:Camera3D=view.get_camera_3d()
    if not camera:return
    var pos:=camera.global_position
    var cell:=Vector3i((pos/4.).floor())
    if cell==last_cell:return
    last_cell=cell
    for group in batches:
        var batch:MultiMeshInstance3D=group[2]
        var far:=pos.distance_to(group[0])>float(group[1])+(0. if batch.visible else 5.)
        if batch.visible==far:continue
        for o in group[3]:o.visible=not far
        batch.visible=far

func quality(q:int):
    level=q
    view.mesh_lod_threshold=[2.5,2.,1.5,1.][q]
    sun.directional_shadow_mode=DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
    sun.directional_shadow_split_1=[.24,.21,.19,.16][q]
    sun.directional_shadow_blend_splits=true
    shadow_distance(player.global_position.y)
    # Broad, flat plaza meshes need more depth precision than a D16 cascade.
    # Use fixed-radius filtering on phones, including after a time change.
    sun.shadow_bias=.10
    sun.shadow_normal_bias=1.25
    sun.light_angular_distance=0.
    RenderingServer.directional_shadow_atlas_set_size([1024,2048,2048,4096][q],false)
    # Keep the same single-sample render pass across startup and dynamic
    # resolution changes. FXAA stays on for all four phone profiles.
    view.msaa_3d=Viewport.MSAA_DISABLED
    view.screen_space_aa=Viewport.SCREEN_SPACE_AA_FXAA
    resize()

func shadow_distance(height:float):
    sun.directional_shadow_max_distance=clampf(height*1.65,[48.,62.,82.,112.][level],280.)

func resize():
    if not view:return
    var pixels=maxf(1.,get_window().size.y)
    ceiling=minf(1.,[864.,990.,1080.,1440.][level]/pixels)
    floor_scale=minf(ceiling,maxf(.40,[576.,648.,720.,810.][level]/pixels))
    view.scaling_3d_scale=ceiling
    cooldown=1.
    reset_samples()

func reset_samples():
    elapsed=0.
    frames=0
    gpu_total=0.
    misses=0
    good=0
    pressure=0

func _process(dt:float):
    update_clusters()
    if not tuning:return
    var now=Time.get_ticks_usec()
    var interval=float(now-last_sample)*.000001
    last_sample=now
    if interval>.75 or player.panels.visible:
        cooldown=.65
        reset_samples()
        return
    slow_frames=slow_frames+1 if interval>.070 else 0
    if slow_frames>=5 and not player.photo_mode.active and view.scaling_3d_scale>floor_scale+.01:
        view.scaling_3d_scale=maxf(floor_scale,view.scaling_3d_scale*.8)
        slow_frames=0
        last_reduction=now
        cooldown=1.
        reset_samples()
        return
    # React to a sustained overrun before the long averaging window.
    # Ignore isolated shader compiles and cap the frequency of reallocations.
    var target=Engine.max_fps if Engine.max_fps>0 else 60
    var budget=1000./minf(target,120.)
    var gpu=RenderingServer.viewport_get_measured_render_time_gpu(view.get_viewport_rid())
    var load_ms=gpu if gpu>.05 else interval*1000.
    pressure=mini(6,pressure+1) if load_ms>budget*1.22 and interval*1000.>budget*1.15 else 0
    if pressure>=6 and now-last_reduction>900000 and not player.photo_mode.active and view.scaling_3d_scale>floor_scale+.01:
        var factor=clampf(sqrt(budget/load_ms),.77,.91)
        view.scaling_3d_scale=maxf(floor_scale,view.scaling_3d_scale*factor)
        last_reduction=now
        cooldown=1.
        reset_samples()
        return
    if cooldown>0.:
        cooldown-=dt
        return
    elapsed+=interval
    frames+=1
    gpu_total+=gpu
    if elapsed<.45:return
    var current=view.scaling_3d_scale
    var next=current
    var cost=gpu_total/frames
    var avg=elapsed*1000./frames
    # With no GPU timestamps, the frame cap keeps wall time near the budget
    # even when the GPU has spare capacity. Probe upwards after stable frames.
    var stable=avg<budget*1.04 if cost<=.05 else (cost<budget*.72 and avg<budget*1.08)
    if cost<=.05:cost=avg*.88
    misses=misses+1 if cost>budget*1.02 or (avg>budget*1.13 and cost>budget*.85) else 0
    good=good+1 if stable else 0
    if misses>=2:next=maxf(floor_scale,current-.08)
    elif good>=7:next=minf(ceiling,current+.04)
    elapsed=0.
    frames=0
    gpu_total=0.
    if absf(next-current)>.005 and not player.photo_mode.active:
        if next<current:last_reduction=now
        view.scaling_3d_scale=next
        cooldown=1.5
        reset_samples()
