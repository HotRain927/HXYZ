extends RefCounted
# The GLB kit is authored in the west wing. The collision file uses positive
# transverse distances toward the building end on BOTH sides of campus.
const AXIS=2.46
const SHELL=[preload("res://Baked/WashShellW.res"),preload("res://Baked/WashShellE.res")]
const KIT=[preload("res://Baked/WashFixturesW.res"),preload("res://Baked/WashFixturesE.res")]
static var finish:ShaderMaterial

static func install(host:MeshInstance3D):
    if finish==null:
        finish=ShaderMaterial.new()
        finish.shader=preload("res://washroom.gdshader")
        finish.set_shader_parameter("micro",preload("res://Baked/FinishMicro.png"))
        finish.set_shader_parameter("floor_contact",preload("res://Baked/WashFloor.res"))
    var east=int(host.position.x>0.)
    host.mesh=SHELL[east]
    host.material_override=finish
    var detail=MeshInstance3D.new()
    detail.name="WashFixtures"
    detail.mesh=KIT[east]
    detail.material_override=finish
    detail.visibility_range_end=40.
    detail.visibility_range_end_margin=3.
    host.add_child(detail)
    for x in [-AXIS,AXIS]:
        for z in [-2.22,4.]:
            var lamp=OmniLight3D.new()
            lamp.position=Vector3(x,2.94,z)
            lamp.omni_range=4.32
            lamp.light_energy=.54
            lamp.light_specular=.24
            lamp.light_color=Color(.917,.963,1.)
            lamp.distance_fade_enabled=true
            lamp.distance_fade_begin=12.
            lamp.distance_fade_length=6.
            host.add_child(lamp)

static func align_sign(label:Node3D,male:bool):
    label.position.x=signf(label.position.x)*(143.5+(AXIS if male else -AXIS))

static func obsolete(a:Array)->bool:
    if absf(absf(a[0])-143.5)>5.:return false
    # Keep the floor, full-height separator, outside walls and window barriers.
    # wall_collisions.py also recovered the eight previous stall fronts.
    if a[3]==.051 and a[4]==1.882 and a[5]==1.246:return true
    return (a[5]==.22 and ((a[4]==3.82 and a[3] in [2.85,.78]) or (a[4]==1.56 and a[3]==1.38))) or (
        a[3]==1.89 and a[4]==2.06 and a[5]==.076) or (a[3]==.92 and a[4]==.225 and a[5]==3.35)

static func collisions(model:Node3D,shapes:Array)->Array:
    var rows=JSON.parse_string(FileAccess.get_file_as_string("res://washroom_hits.json"))
    var rebuilt=shapes.filter(func(a):return not obsolete(a))
    var removed=shapes.size()-rebuilt.size()
    var count=0
    for host in model.get_children():
        if not String(host.name).begins_with("WC_"):continue
        count+=1
        var k=signf(host.position.x)
        for a in rows:
            var p=host.position+Vector3(k*a[0],a[1],a[2])
            rebuilt.append([p.x,p.y,p.z,a[3],a[4],a[5],k*a[6],a[7]])
    assert(count==32 and removed==26*count,"Unexpected legacy washroom collision inventory")
    return rebuilt