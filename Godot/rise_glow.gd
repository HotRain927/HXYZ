extends CanvasLayer

# Render the silhouette throughout the ascent and hover. The mask camera
# shares the actual posed meshes, so the light also follows the feathers.
const MASK_LAYER := 20
var mask:=SubViewport.new()
var camera:=Camera3D.new()
var halo:=TextureRect.new()
var glow:=ShaderMaterial.new()

func setup(avatar:Node3D) -> void:
    layer=0
    visible=false
    for mesh in avatar.find_children("*","MeshInstance3D",true,false):
        mesh.set_layer_mask_value(MASK_LAYER,true)
    mask.transparent_bg=true
    mask.render_target_update_mode=SubViewport.UPDATE_DISABLED
    mask.positional_shadow_atlas_size=0
    mask.size=Vector2i(640,360)
    add_child(mask)
    camera.cull_mask=1 << (MASK_LAYER-1)
    camera.environment=Environment.new()
    camera.environment.background_mode=Environment.BG_COLOR
    camera.environment.background_color=Color.TRANSPARENT
    mask.add_child(camera)
    camera.current=true
    halo.mouse_filter=Control.MOUSE_FILTER_IGNORE
    halo.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
    halo.texture=mask.get_texture()
    glow.shader=preload("res://rise_glow.gdshader")
    halo.material=glow
    add_child(halo)
    halo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

func stop() -> void:
    visible=false
    mask.render_target_update_mode=SubViewport.UPDATE_DISABLED

func follow(eye:Camera3D, source:Vector3, power:float) -> void:
    if eye.is_position_behind(source):
        if visible:
            stop()
        return
    var aspect:=eye.get_viewport().get_visible_rect().size.aspect()
    var resolution:=Vector2i(roundi(360.0*aspect),360)
    if mask.size!=resolution:
        mask.size=resolution
    camera.global_transform=eye.global_transform
    camera.fov=eye.fov
    camera.near=eye.near
    camera.far=eye.far
    var size:=eye.get_viewport().get_visible_rect().size
    var center:=eye.unproject_position(source)
    var unit:=eye.unproject_position(source+eye.global_basis.y).distance_to(center)
    glow.set_shader_parameter("center",center/size)
    glow.set_shader_parameter("scale_uv",size/maxf(1.0,unit))
    glow.set_shader_parameter("strength",power)
    mask.render_target_update_mode=SubViewport.UPDATE_ALWAYS
    visible=true
