extends MeshInstance3D
# The reflected eye looks through an asymmetric frustum bounded by the glass.
# Layer 20 belongs only to the live surface. The metal backing stays visible at distance.
const WIDTH:=2.64
const HEIGHT:=2.04
# Keep the 22:17 reflection aspect exact at each resolution. Allocate on first use.
var limit:=17.5
var target_size:=Vector2i(528,408)
var hz:=24.
func quality(level:int):
    var scale:int=[12,18,24,32][level]
    target_size=Vector2i(22,17)*scale
    hz=[12.,18.,24.,30.][level]
    limit=[11.,14.,17.5,20.][level]
    if capture and capture.size!=target_size:
        capture.size=target_size
        elapsed=1.

var capture:SubViewport
var lens:Camera3D
var elapsed:=1.

func _ready():
    layers=1<<19
    mesh=QuadMesh.new()
    mesh.size=Vector2(WIDTH,HEIGHT)
    cast_shadow=SHADOW_CASTING_SETTING_OFF
    gi_mode=GI_MODE_DISABLED
    visible=false
    if DisplayServer.get_name()=="headless":set_process(false)

func create_view():
    capture=SubViewport.new()
    capture.size=target_size
    capture.render_target_update_mode=SubViewport.UPDATE_DISABLED
    capture.gui_disable_input=true
    capture.positional_shadow_atlas_size=0
    add_child(capture)
    lens=Camera3D.new()
    lens.keep_aspect=Camera3D.KEEP_HEIGHT
    lens.cull_mask=0xFFFFF ^ layers
    capture.add_child(lens)
    lens.current=true
    var mirror:=ShaderMaterial.new()
    mirror.shader=preload("res://hall_mirror.gdshader")
    mirror.set_shader_parameter("reflection",capture.get_texture())
    mirror.set_shader_parameter("film",preload("res://Baked/FinishMicro.png"))
    material_override=mirror

func frame(eye:Vector3):
    var d:=eye.z
    lens.global_transform=global_transform*Transform3D(Basis(Vector3.UP,PI),Vector3(eye.x,eye.y,-d))
    lens.set_frustum(HEIGHT,Vector2(eye.x,-eye.y),d,d+39.)

func _process(delta:float):
    var main:=get_viewport().get_camera_3d()
    if not main:return
    elapsed+=delta
    var eye:=to_local(main.global_position)
    if eye.z<.16 or eye.length_squared()>limit*limit or not main.is_position_in_frustum(global_position) and not main.is_position_in_frustum(to_global(Vector3(1.25,0,0))) and not main.is_position_in_frustum(to_global(Vector3(-1.25,0,0))):
        visible=false
        return
    if visible and elapsed<(1./hz if eye.z<10. else 2./hz):return
    elapsed=0.
    if not capture:create_view()
    frame(eye)
    capture.render_target_update_mode=SubViewport.UPDATE_ONCE
    visible=true
