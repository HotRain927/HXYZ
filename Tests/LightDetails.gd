extends SceneTree
var errors=0
var out=OS.get_cmdline_user_args()
func ck(title,valid):
    print(title," ",valid)
    if not valid:errors+=1
func _initialize():
    run.call_deferred()
func shot(name):
    if not out.size():return
    for i in 10:await process_frame
    await RenderingServer.frame_post_draw
    ck(name,root.get_texture().get_image().save_png(out[0]+"/"+name+".png")==OK)
func run():
    var fixture=load(get_script().resource_path.get_base_dir().path_join("VisitorFixture.gd"))
    var game=fixture.create(fixture)
    root.add_child(game)
    var p=game.get_node("Visitor")
    var campus=game.get_node("Campus")
    p.get_node("HUD").visible=false
    p.set_physics_process(false)
    var flags=campus.find_children("NationalFlag","MeshInstance3D",true,false)
    ck("flag count",flags.size()==160)
    for flag in flags:
        if not flag.transform.basis.z.is_equal_approx(Vector3.RIGHT) or not is_equal_approx(flag.mesh.size.aspect(),1.5):errors+=1
    ck("flag texture",flags[0].mesh.material.albedo_texture.get_width()*2==flags[0].mesh.material.albedo_texture.get_height()*3)
    ck("courtyard flag",campus.get_node("Model/Ceremony").mesh.surface_get_material(2).albedo_texture==flags[0].mesh.material.albedo_texture)
    ck("all rooms equipped",campus.find_children("ClassEquipment","MeshInstance3D",true,false).size()==160)
    p.third_person=true
    p.go(2)
    p.rotation.y=.87
    p.eye.rotation.x=-.39
    await physics_frame
    p.update_view(.016)
    ck("shadow casters",p.avatar.casters.size()>45 and p.avatar.visible)
    await shot("SunShadow")
    p.third_person=false
    p.rotation.y=deg_to_rad(130.)
    p.eye.rotation.x=-.92
    p.update_view(.016)
    ck("first person casts",p.avatar.visible and p.avatar.casters.all(func(c):return c.cast_shadow==GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY))
    await shot("FirstShadow")
    p.third_person=true
    p.rotation.y=.87
    p.jet=true
    p.position.y+=1.28
    p.eye.rotation.x=-.57
    for i in 52:p.update_view(.016)
    ck("flight",p.avatar.wings.visible and not p.avatar.shadow_only)
    await shot("WingShadow")
    p.go(4)
    p.eye.rotation.x=-.49
    p.update_view(.016)
    ck("classroom shadow",campus.active_lamp!=null and campus.active_lamp.shadow_enabled)
    await shot("ClassShadow")
    p.go(0)
    p.update_view(.016)
    ck("free camera",not p.avatar.visible and not p.contact.visible and campus.active_lamp==null)
    print("DONE errors=",errors)
    quit(errors)
