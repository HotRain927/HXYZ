extends Node

const LOOKUP:=preload("res://ground_lookup.png")
const NOISE:=preload("res://weather_noise.png")
const LANDSCAPE:=preload("res://landscape.png")
const COURSES:={
    "Travertine":Vector3(8,8,0), "Terracotta":Vector3(8,8,1),
    "Tiles":Vector3(3,3,0), "DarkBrick":Vector3(10,24,1),
    "Slate":Vector3(16,30,1), "Granite":Vector3(4,4,0),
    "BridgeGranite":Vector3(3,3,0), "Gate_Limestone":Vector3(3,3,0),
    "HallBrick":Vector3(12,36,1), "GalleryBrick":Vector3(10,24,1), "GalleryInset":Vector3(12,24,1), "GalleryFloor":Vector3(3,3,0)
}
var lawn:=preload("res://lawn.gd").new()
const SURFACES:=["stone","asphalt","grass","track","tile","wood","brick","water"]
const PAVING:=" GalleryBrick GalleryInset GalleryFloor Asphalt 827f7c Grass TurfLight TurfDark Courts Court Track Terracotta Timber Maple BridgeGranite Granite Travertine Tiles Slate Steps HonedStone Pond Roof AtriumStone HallBrick Gate_Limestone DarkBrick Coping SillStone Plaster Plinth BrownConcrete c08c75 c6bea3 88847b d6d0c2 cb7863 c86959 b88371 85898c 868d94 cbb79c d4bb95 "
# Metres per complete source UV repeat, shared with Campus/Build.py.
const REPEAT_M={"Travertine":5.,"Terracotta":5.,"Granite":4.,"BridgeGranite":2.4,"Slate":2.4,"DarkBrick":2.56}
var paving_profiles:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://Baked/plaza_surface.json"))
const SHORE=preload("res://shore.png")
var basins:=preload("res://basins.gd").new()
var cycle:=preload("res://day_cycle.gd").new()
var underwater:=0.
var water:=ShaderMaterial.new()
var hedges:=preload("res://hedges.gd").new()
var tracks:=preload("res://snow_tracks.gd").new()
var seasons:=preload("res://seasons.gd").new()
var liquid:=0.
var raining:=false
var window_film:=0.0
var strength:=0.0
var saturation:=0.0
var cover:=0.0
var sun:DirectionalLight3D
var env:Environment
var player:CharacterBody3D
var eye_velocity:=Vector3.ZERO
var drops:=MultiMeshInstance3D.new()
var streaks:=ShaderMaterial.new()
var rain_audio:=AudioStreamPlayer.new()
var finishes:Array[ShaderMaterial]=[]
var foliage:Array[ShaderMaterial]=[]
var phone
var balanced:=false
var preset:=0
var dry_preset:=0
var rain_preset:=4
const CLOUDS=[0.,.4,.86,.89,1.]
const RAIN=[0.,0.,0.,.34,1.]
func select(id:int):
    preset=clampi(id,0,4)
    raining=RAIN[preset]>0.
    if raining:rain_preset=preset
    else:dry_preset=preset
    if raining and seasons.weights.w<1. and not rain_audio.playing:rain_audio.play()

func quality(level:int):
    balanced=level<2
    if player and player.campus.has_node("FirstFloor"):
        for glass in player.campus.get_node("FirstFloor").mirrors:glass.quality(level)
    hedges.quality(level)
    tracks.quality(level)
    lawn.quality(level)
    cycle.quality(level)
    water.set_shader_parameter("bend",[.004,.009,.014,.018][level])
    for m in finishes:
        m.set_shader_parameter("detail_range",[8.,13.,19.,26.][level])
    for m in foliage:
        if m.shader==preload("res://canopy.gdshader"):
            m.set_shader_parameter("wind_range",[25.,40.,58.,76.][level])
    if phone:
        phone.quality(level)
    else:
        RenderingServer.directional_shadow_atlas_set_size([2048,4096,8192,8192][level],true)
    var full:=RenderingServer.get_current_rendering_method()=="forward_plus"
    env.ssil_enabled=full and level>=2
    env.ssr_enabled=full and level>0
    env.ssao_enabled=(full or RenderingServer.get_current_rendering_method()=="gl_compatibility") and level>0
    env.ssr_max_steps=[16,24,48,64][level]
    if not phone:player.get_viewport().msaa_3d=[Viewport.MSAA_DISABLED,Viewport.MSAA_2X,Viewport.MSAA_2X,Viewport.MSAA_4X][level]


func toggle_quality() -> void:
    quality(2 if balanced else 0)

var lookup:Image
var drift:=0.0
var tick:=0.0
var ambient_level:=0.0

func setup(campus:Node3D, visitor:CharacterBody3D, progress:=Callable(), prepared:Resource=null):
    player=visitor
    sun=campus.get_node("Sun")
    env=campus.get_node("Daylight").environment
    # The phone already has these images in CPU memory, independent of the
    # live compressed textures. Avoid a render-thread fence for get_image().
    lookup=prepared.get_meta("ground_lookup") if prepared else LOOKUP.get_image()
    basins.install(campus,prepared)
    water.resource_name="Pond"
    water.shader=preload("res://water.gdshader")
    water.set_shader_parameter("shore",SHORE)
    water.set_shader_parameter("field",NOISE)
    water.set_shader_parameter("ground",LOOKUP)
    for region in [Vector4(-93,-246,84,43),Vector4(-467,-211,36,57),Vector4(-48.75,-181,6,68)]:
        # A local fallback for buildings and trees outside the SSR viewport.
        var probe:=ReflectionProbe.new()
        probe.position=Vector3(region.x,.96,region.y)
        probe.size=Vector3(region.z,21.,region.w)
        probe.box_projection=true
        probe.max_distance=105.
        probe.cull_mask=1
        probe.intensity=.74
        probe.enable_shadows=false
        probe.update_mode=ReflectionProbe.UPDATE_ONCE
        campus.add_child(probe)
    if progress.is_valid():await progress.call("布置灯光和荷塘",82)
    cycle.install(campus)
    foliage.append(preload("res://lotus.gd").install(campus.get_node("Model"),basins))
    foliage.append(campus.get_node("Model/PondBank").material_override)
    preload("res://lotus.gd").seasonal_plants(campus.get_node("Model"),foliage)
    if progress.is_valid():await progress.call("准备地面和建筑",83)
    var seen:={}
    var converted:={}
    var mobile_rooms:={}
    var mobile=RenderingServer.get_current_rendering_method()=="mobile"
    var slice_start=Time.get_ticks_msec()
    for instance in campus.get_node("Model").find_children("*","MeshInstance3D",true,false):
        var mesh:Mesh=instance.mesh
        if not mesh or seen.has(mesh):
            continue
        if progress.is_valid() and Time.get_ticks_msec()-slice_start>=12:
            await get_tree().process_frame
            slice_start=Time.get_ticks_msec()
        seen[mesh]=true
        for i in mesh.get_surface_count():
            var base:=mesh.surface_get_material(i) as StandardMaterial3D
            if not base:continue
            var label:=base.resource_name
            if label=="Pond":
                mesh.surface_set_material(i,water)
                continue
            if label.begins_with("FacadeGlass"):
                base.roughness=.145
                base.metallic=.24
                base.metallic_specular=.59
            if label=="eeeede":
                base.emission_enabled=true
                base.emission=Color("e3e4de")
                base.emission_energy_multiplier=.29
            if label in ["b8c3c6","99a6aa","a9b6be"]:
                base.metallic=.56
                base.roughness=.34 if label=="b8c3c6" else .43
            if label=="fffde9":
                base.emission_enabled=true
                base.emission=Color("fff2d6")
                base.emission_energy_multiplier=2.6
            if (instance.name=="LotusWalk" and label=="f5f0d9") or (instance.name=="Court" and label=="Plaster"):
                # Only these two surfaces are lamp covers. The rest of the
                # campus shares the same original wall and cream materials.
                var lens:=base.duplicate() as StandardMaterial3D
                lens.emission_enabled=true
                lens.emission=Color("ffc277")
                instance.set_surface_override_material(i,lens)
                cycle.lanterns.append(lens)
                continue
            if label.begins_with("Foliage") and base.albedo_texture:
                if not converted.has(base):
                    var canopy:=ShaderMaterial.new()
                    canopy.resource_name=label
                    canopy.shader=preload("res://canopy.gdshader")
                    canopy.set_shader_parameter("foliage",base.albedo_texture)
                    foliage.append(canopy)
                    converted[base]=canopy
                mesh.surface_set_material(i,converted[base])
                continue
            if not PAVING.contains(" "+label+" "):continue
            if not converted.has(base):
                converted[base]=finish(base,label)
            # The mobile renderer has no screen-space AO. Keep the shared
            # exterior plaster untouched and shade the room's own corners.
            if mobile and label=="Plaster" and instance.name.begins_with("Room_"):
                if not mobile_rooms.has(base):
                    var walls=converted[base].duplicate()
                    walls.set_shader_parameter("room_plaster",true)
                    mobile_rooms[base]=walls
                    finishes.append(walls)
                mesh.surface_set_material(i,mobile_rooms[base])
            else:
                mesh.surface_set_material(i,converted[base])
    var apron:=campus.get_node_or_null("Model/Campus_Base") as MeshInstance3D
    if apron:
        for i in apron.mesh.get_surface_count():
            var mat:=apron.get_surface_override_material(i) as StandardMaterial3D
            if mat:apron.set_surface_override_material(i,finish(mat,"Asphalt"))
            var original:=apron.mesh.surface_get_material(i)
            if original.resource_name in ["Grass","719457"]:
                var cut:ShaderMaterial
                if original is StandardMaterial3D:
                    cut=finish(original,original.resource_name)
                else:
                    cut=original.duplicate()
                    finishes.append(cut)
                cut.set_shader_parameter("soil_layer",true)
                cut.set_shader_parameter("shore",SHORE)
                apron.set_surface_override_material(i,cut)
    if progress.is_valid():await progress.call("布置绿篱和草地",85)
    campus.add_child(lawn)
    hedges.install(campus,foliage,LOOKUP,prepared)
    lawn.install(foliage,prepared)
    for m in foliage:
        if m.shader in [preload("res://lawn.gdshader"),preload("res://shore.gdshader")]:
            m.set_shader_parameter("ground",LOOKUP)
    if progress.is_valid():await progress.call("准备天气和四季",86)
    setup_rain()
    seasons.install(campus,LOOKUP)
    if OS.has_feature("android") or OS.get_cmdline_user_args().has("--phone-profile"):
        if progress.is_valid():await progress.call("准备建筑遮挡",87)
        phone=preload("res://phone_render.gd").new()
        add_child(phone)
        phone.install(visitor,campus,sun,env)
    update_weather(0.0)

func finish(base:StandardMaterial3D,label:String) -> ShaderMaterial:
    var m:=ShaderMaterial.new()
    m.resource_name=label
    m.shader=preload("res://pavement.gdshader")
    m.set_shader_parameter("ground",LOOKUP)
    m.set_shader_parameter("field",NOISE)
    m.set_shader_parameter("fine_map",preload("res://Baked/FinishMicro.png"))
    m.set_shader_parameter("brick",label in ["GalleryBrick","GalleryInset","DarkBrick","HallBrick","Slate"])
    m.set_shader_parameter("tint",base.albedo_color)
    if base.albedo_texture:m.set_shader_parameter("base_tex",base.albedo_texture)
    if base.normal_texture:m.set_shader_parameter("relief",base.normal_texture)
    var grain:=.84 if base.normal_texture else 0.0
    var arcade:=label in ["85898c","868d94"]
    m.set_shader_parameter("terrain",LANDSCAPE)
    m.set_shader_parameter("courses",COURSES.get("Tiles" if arcade else label,Vector3.ZERO))
    m.set_shader_parameter("masonry",label in ["GalleryBrick","GalleryInset","Plaster","DarkBrick","Slate","HallBrick","Gate_Limestone","Granite","Terracotta"])
    m.set_shader_parameter("lawn",label=="Grass")
    var profile:="res://Baked/"+("Tiles" if arcade else label)
    m.set_shader_parameter("arcade",arcade)
    if ResourceLoader.exists(profile+"_NR.png"):
        m.set_shader_parameter("base_tex",load(profile+"_Color.png"))
        m.set_shader_parameter("relief",load(profile+"_NR.png"))
        m.set_shader_parameter("baked",true)
        grain=1.22
    var rough:=.7
    var pool:=.95
    match label:
        "Grass","TurfLight","TurfDark":
            pool=.08
            rough=.94
        "Track","Courts","Court":
            pool=.62
            rough=.83
            m.set_shader_parameter("tint",base.albedo_color*Color(.85,.88,.89))
        "Timber","Maple":
            pool=.51
            rough=.52
        "GalleryFloor","Tiles","HonedStone","Granite","Travertine","BridgeGranite","AtriumStone":
            rough=.43
            grain*=.56
        "GalleryBrick","GalleryInset","Plaster","DarkBrick","HallBrick":
            rough=.84
            pool=.32
        "Asphalt","Terracotta":
            rough=.86
            grain*=1.23
    if paving_profiles.has(label):
        var recipe:Dictionary=paving_profiles[label]
        rough=recipe.roughness
        m.set_shader_parameter("joint_uv",recipe.joint_m*.5/REPEAT_M[label])
    if arcade:
        m.set_shader_parameter("tint",Color(.90,.924,.945))
        rough=.34
    m.set_shader_parameter("dry_roughness",rough)
    m.set_shader_parameter("grain",grain)
    m.set_shader_parameter("retention",pool)
    m.set_shader_parameter("stone",label in ["Asphalt","Grass","TurfLight","TurfDark","Courts","Court","Track"])
    finishes.append(m)
    return m

func setup_rain() -> void:
    var mm:=MultiMesh.new()
    mm.transform_format=MultiMesh.TRANSFORM_3D
    mm.use_custom_data=true
    mm.mesh=QuadMesh.new()
    mm.instance_count=18500
    var rng:=RandomNumberGenerator.new()
    rng.seed=607
    # Ordered density ranks let light precipitation skip inactive instances.
    for i in mm.instance_count:
        mm.set_instance_transform(i,Transform3D.IDENTITY)
        mm.set_instance_custom_data(i,Color(rng.randf(),rng.randf(),rng.randf(),(i+.5)/mm.instance_count))
    drops.multimesh=mm
    drops.custom_aabb=AABB(Vector3(-20,-15,-20),Vector3(40,32,40))
    drops.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    drops.ignore_occlusion_culling=true
    streaks.shader=preload("res://rain.gdshader")
    streaks.set_shader_parameter("ground",LOOKUP)
    drops.material_override=streaks
    drops.visible=false
    add_child(drops)
    drops.top_level=true
    rain_audio.stream=preload("res://sfx/rain.wav")
    rain_audio.volume_db=-80
    add_child(rain_audio)

func sample_at(p:Vector3) -> Color:
    return lookup.get_pixel(clampi(floori((p.x+560.)*4.),0,4095),clampi(floori((p.z+464.)*4.),0,2047))

func surface_at(p:Vector3) -> String:
    var info:=sample_at(p)
    if p.y>5.5:return "tile" if info.r*63.75>p.y+.45 else "stone"
    return SURFACES[clampi(roundi((info.g if p.y<.48 else info.b)*8.5),0,7)]

func swimmable(p:Vector3) -> bool:
    return basins.sample_water(p).g>.5

func exposed(p:Vector3) -> bool:
    return sample_at(p).r*63.75<p.y+.36

func toggle() -> void:
    select(dry_preset if raining else rain_preset)

func _physics_process(dt:float) -> void:
    lawn.follow(player.eye.global_position)
    if drops.visible:
        var eye:Vector3=player.eye.global_position
        var step:=eye-drops.global_position
        # Never turn teleports and changes of viewpoint into long streaks.
        var movement:=Vector3.ZERO
        if dt>.0001 and step.length_squared()<1.:
            movement=(step/dt).limit_length(12.)
        eye_velocity=eye_velocity.lerp(movement,1.-exp(-16.*dt)) if step.length_squared()<1. else Vector3.ZERO
        streaks.set_shader_parameter("eye_velocity",eye_velocity)
        drops.global_position=eye
    tick+=dt
    if tick>=.05:
        update_weather(tick)
        tick=0.0

func update_weather(dt:float) -> void:
    var old:=strength
    var old_liquid:=liquid
    var wet:=saturation
    var previous_cover:=cover
    strength=move_toward(strength,RAIN[preset],dt/(2.8 if raining else 1.4))
    cover=move_toward(cover,CLOUDS[preset],dt/(3.8 if raining else 8.0))
    var shifting:=seasons.advance(dt,strength,self)
    tracks.advance(dt,player.eye.global_position,seasons.snow,strength*seasons.weights.w)
    liquid=strength*(1.-seasons.weights.w)
    saturation=clampf(saturation+dt*(liquid/34.0 if raining and liquid>.001 else -1.0/83.0),0,1)
    # Windows shed water sooner than the pavement. Do not keep uploading
    # uniforms once the weather has settled.
    var before:=window_film
    window_film=move_toward(window_film,sqrt(liquid),dt/(4.8 if raining else 26.))
    if before!=window_film or old_liquid!=liquid or dt==0.:
        player.campus.glazing.set_rain(window_film,liquid)
    if wet!=saturation or old_liquid!=liquid or dt==0.:
        for m in finishes:
            m.set_shader_parameter("saturation",saturation)
            m.set_shader_parameter("rain",liquid)
        if old_liquid!=liquid or dt==0.:
            water.set_shader_parameter("rain",liquid)
            for m in foliage:m.set_shader_parameter("rain",liquid)
    if old!=strength or dt==0.:
        streaks.set_shader_parameter("intensity",strength)
        drops.multimesh.visible_instance_count=ceili(strength*drops.multimesh.instance_count)
        if old==0. or strength==0.:
            eye_velocity=Vector3.ZERO
            drops.global_position=player.eye.global_position
            streaks.set_shader_parameter("eye_velocity",eye_velocity)
    if liquid>0.:
        if not rain_audio.playing:rain_audio.play()
        var outside:=exposed(player.eye.global_position if player.photo_mode.active else player.global_position+Vector3.UP)
        ambient_level=lerpf(ambient_level,liquid*(.33 if outside else .064)*(1.-.84*underwater),1.-exp(-dt*4.0))
        rain_audio.volume_db=linear_to_db(maxf(.0001,ambient_level))
    elif rain_audio.playing:
        rain_audio.stop()
        rain_audio.volume_db=-80.
        ambient_level=0.
    drift=fmod(drift+dt*.00083,1.)
    var sky:=env.sky.sky_material as ShaderMaterial
    # Sky prefiltering is expensive. Subpixel drift can be updated less often.
    if floori(drift*4800.)!=floori((drift-dt*.00083)*4800.):
        sky.set_shader_parameter("drift",drift)
    var relight:=previous_cover!=cover or shifting or cycle.age<1.
    cycle.update(dt,cover,relight)
    if relight:
        var daylight:=cycle.blend.dot(Vector4(.34,1.,.24,0.))*(1.-cover)
        basins.bed.set_shader_parameter("daylight",daylight)
        streaks.set_shader_parameter("night",cycle.blend.w)
    if relight or dt==0.:
        streaks.set_shader_parameter("sun_axis",sun.global_basis.z)
        streaks.set_shader_parameter("daylight",cycle.blend.dot(Vector4(.53,1.,.43,.06))*(1.-.24*cover))
    var eye_y:float=player.eye.global_position.y
    underwater=smoothstep(-.02,.27,.042-eye_y) if player.dive_depth>0. else 0.
    basins.update_view(player.eye.global_position,underwater,cycle.blend.w)
    var haze:float=(lerpf(.00106,.0031,cover)+.0014*strength)/(1.+maxf(0.,(player.eye.global_position.y if player.photo_mode.active else player.global_position.y)-15.)*.019)
    haze*=1.+.17*seasons.weights.x-.1*seasons.weights.z+seasons.weights.w*(.13+.83*strength)
    env.fog_density=lerpf(haze,.166,underwater)
    env.fog_sky_affect=lerpf(.04,.96,underwater)
    env.fog_light_color=cycle.haze.lerp(Color("387477").lerp(Color("0b2537"),cycle.blend.w),underwater)
    drops.visible=strength>0 and underwater<.5
