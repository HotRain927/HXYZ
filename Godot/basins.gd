extends RefCounted
const SHORE=preload("res://shore.png")
const REGIONS:=[Vector4(-93.,-245.5,84.,40.),Vector4(-467.,-211.,35.,56.),Vector4(-48.75,-181.,4.68,66.18)]
var mask:Image
var bed:=ShaderMaterial.new()
var particles:=MultiMeshInstance3D.new()

func install(campus:Node3D,prepared:Resource=null):
    mask=prepared.get_meta("shore") if prepared else SHORE.get_image()
    bed.shader=preload("res://bed.gdshader")
    bed.set_shader_parameter("shore",SHORE)
    bed.set_shader_parameter("field",preload("res://weather_noise.png"))
    for r in REGIONS:
        var mesh:=PlaneMesh.new()
        mesh.size=Vector2(r.z,r.w)
        mesh.subdivide_width=ceili(r.z*5.)
        mesh.subdivide_depth=ceili(r.w*5.)
        var floor_mesh:=MeshInstance3D.new()
        floor_mesh.mesh=mesh
        floor_mesh.position=Vector3(r.x,0.,r.y)
        floor_mesh.material_override=bed
        floor_mesh.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        floor_mesh.extra_cull_margin=4.
        floor_mesh.gi_mode=GeometryInstance3D.GI_MODE_DISABLED
        campus.add_child(floor_mesh)
    var mm:=MultiMesh.new()
    mm.transform_format=MultiMesh.TRANSFORM_3D
    mm.use_custom_data=true
    mm.mesh=QuadMesh.new()
    mm.instance_count=1780
    var rng:=RandomNumberGenerator.new()
    rng.seed=2385
    for i in mm.instance_count:
        mm.set_instance_transform(i,Transform3D.IDENTITY)
        mm.set_instance_custom_data(i,Color(rng.randf(),rng.randf(),rng.randf(),rng.randf()))
    particles.multimesh=mm
    particles.custom_aabb=AABB(Vector3(-8,-4,-8),Vector3(16,8,16))
    particles.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    particles.layers=4
    particles.material_override=ShaderMaterial.new()
    particles.material_override.shader=preload("res://suspended.gdshader")
    particles.visible=false
    campus.add_child(particles)

func update_view(eye:Vector3,submerged:float,night:float):
    particles.visible=submerged>.01
    if particles.visible:
        particles.position=eye
        particles.material_override.set_shader_parameter("clarity",submerged*(1.-.85*night))

func sample_water(p:Vector3) -> Color:
    var uv:Vector2
    if p.x>=-134. and p.x<=-52. and p.z>=-265. and p.z<=-226.:
        uv=Vector2(p.x+140.,p.z+270.)*14.
    elif p.x>=-484. and p.x<=-450. and p.z>=-238.5 and p.z<=-183.5:
        uv=Vector2(p.x+485.,p.z+240.)*14.+Vector2(1300,0)
    elif p.x>=-51. and p.x<=-46.5 and p.z>=-212.91 and p.z<=-148.:
        uv=Vector2(p.x+52.,p.z+215.)*14.+Vector2(1870,0)
    else:return Color.BLACK
    return mask.get_pixel(int(uv.x),int(uv.y))

func depth(p:Vector3) -> float:
    var c:=sample_water(p)
    if c.g<.5:return 0.
    return .12+3.52*smoothstep(0.,.57,c.r)

# The physical capsule stays on the original collision plane. Only the
# submerged camera needs an extra test against the sloping bed and decks.
func clip_boom(pivot:Vector3,boom:Vector3) -> float:
    var steps:=ceili(boom.length()/.14)
    for i in range(1,steps+1):
        var at:=pivot+boom*(float(i)/steps)
        if at.y<.10 and depth(at)<.24-at.y:return float(i-1)/steps
    return 1.
