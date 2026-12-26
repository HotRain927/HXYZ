extends Node3D
# South exterior, centred on the existing security enclosure. Front frames
# 7120193859744812325_0..2 show a low light-coloured plinth and a wide LED.
func trim(label:String,at:Vector3,size:Vector3,color:String,metal:float):
    var node=MeshInstance3D.new()
    node.name=label
    var shape=BoxMesh.new()
    shape.size=size
    var finish=StandardMaterial3D.new()
    finish.albedo_color=Color(color)
    finish.metallic=metal
    finish.roughness=.46
    shape.material=finish
    node.mesh=shape
    node.position=at
    node.gi_mode=GeometryInstance3D.GI_MODE_DISABLED
    add_child(node)
func _ready():
    trim("Base",Vector3(0,.405,1.99),Vector3(5.58,.73,.39),"d5d6d5",.09)
    trim("Frame",Vector3(0,2.20,2.056),Vector3(5.58,2.96,.276),"2b3138",.54)
    trim("Sill",Vector3(0,.744,2.10),Vector3(5.59,.046,.25),"a9b0b2",.57)
    var media=ShaderMaterial.new()
    media.shader=preload("res://gate_display.gdshader")
    var face=MeshInstance3D.new()
    face.name="Video"
    face.mesh=QuadMesh.new()
    face.mesh.size=Vector2(5.44,2.824)
    face.mesh.material=media
    face.position=Vector3(0,2.20,2.202)
    face.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    face.gi_mode=GeometryInstance3D.GI_MODE_DISABLED
    add_child(face)
    var backing=StaticBody3D.new()
    var collider=CollisionShape3D.new()
    collider.shape=BoxShape3D.new()
    collider.shape.size=Vector3(5.58,3.64,.4)
    collider.position=Vector3(0,1.86,2.01)
    backing.add_child(collider)
    add_child(backing)
