extends RefCounted

const NAMES:=["春季","夏季","秋季","冬季"]
const STOPS:=[Vector4(1,0,0,0),Vector4(0,1,0,0),Vector4(0,0,1,0),Vector4(0,0,0,1)]
var selected:=1
var weights:=STOPS[1] as Vector4
var start:=weights
var age:=1.
var snow:=0.
var profiles:Array=JSON.parse_string(FileAccess.get_file_as_string("res://Baked/season_water.json"))
var scatter:=MultiMeshInstance3D.new()
var drift:=ShaderMaterial.new()

func install(campus:Node3D,ground:Texture2D):
    # The model retains the source transforms even for trees drawn by Grove batches.
    var points:=PackedVector3Array()
    var rng:=RandomNumberGenerator.new()
    rng.seed=202612
    for tree in campus.get_node("Model").get_children():
        if not tree is MeshInstance3D or not tree.name.begins_with("Plant_"):continue
        var bounds:AABB=tree.get_aabb()
        if bounds.size.y<3.:continue
        var origin:Vector3=tree.global_transform*Vector3(0.,bounds.position.y,0.)
        var height:float=tree.global_basis.y.length()*bounds.size.y
        for j in 5:
            var offset:=Vector3(rng.randf_range(-1.35,1.35),height*rng.randf_range(.53,.82),rng.randf_range(-1.35,1.35))
            points.append(origin+offset)
    var mm:=MultiMesh.new()
    mm.transform_format=MultiMesh.TRANSFORM_3D
    mm.use_custom_data=true
    mm.mesh=QuadMesh.new()
    mm.instance_count=points.size()
    for i in points.size():
        mm.set_instance_transform(i,Transform3D(Basis.IDENTITY,points[i]))
        mm.set_instance_custom_data(i,Color(rng.randf(),rng.randf(),rng.randf(),rng.randf()))
    scatter.name="Windfall"
    scatter.multimesh=mm
    scatter.extra_cull_margin=10.
    scatter.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    drift.shader=preload("res://windfall.gdshader")
    drift.set_shader_parameter("ground",ground)
    drift.set_shader_parameter("terrain",preload("res://landscape.png"))
    scatter.material_override=drift
    scatter.visible=false
    campus.add_child(scatter)

func select(id:int):
    if id==selected or id<0 or id>=4:return
    start=weights
    selected=id
    age=0.

func advance(dt:float,precipitation:float,w)->bool:
    var changed:=age<1. or dt==0.
    if changed:
        age=minf(1.,age+dt/4.)
        weights=start.lerp(STOPS[selected],smoothstep(0.,1.,age))
        w.cycle.season=weights
        w.streaks.set_shader_parameter("snow",weights.w)
        scatter.visible=weights.x+weights.z>.001
        drift.set_shader_parameter("season",weights)
        var absorption:=Vector3.ZERO
        var roughness:=0.
        for i in 4:
            var rgb:Array=profiles[i].absorption
            absorption+=Vector3(rgb[0],rgb[1],rgb[2])*weights[i]
            roughness+=profiles[i].roughness*weights[i]
        w.water.set_shader_parameter("absorption",absorption)
        w.water.set_shader_parameter("smooth_roughness",roughness)
        w.water.set_shader_parameter("water_specular",profiles[0].specular)
        w.water.set_shader_parameter("season",weights)
        w.basins.bed.set_shader_parameter("absorption",absorption)
        for m in w.finishes:m.set_shader_parameter("season",weights)
        for m in w.foliage:m.set_shader_parameter("season",weights)
    var previous:=snow
    # A light dusting and a sustained snowfall have different equilibrium depths.
    # The winter preset starts with old snow, even on a clear day.
    var base:=.52*weights.w
    snow=maxf(snow,base)
    var target:=base+.48*weights.w*precipitation
    snow=move_toward(snow,target,dt*(.024 if snow<target else lerpf(.30,.013,weights.w)))
    snow=minf(snow,weights.w)
    if snow!=previous or dt==0.:
        for m in w.finishes:m.set_shader_parameter("snow_cover",snow)
        for m in w.foliage:
            if m.shader!=preload("res://lotus.gdshader"):m.set_shader_parameter("snow_cover",snow)
    return changed
