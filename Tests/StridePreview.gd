extends SceneTree

# Side tracking shot of the normal controller and its real-time positional mix.
func _initialize():
    run.call_deferred()

func run():
    var fixture=load(get_script().resource_path.get_base_dir().path_join("VisitorFixture.gd"))
    var game=fixture.create(fixture)
    root.add_child(game)
    var p=game.get_node("Visitor")
    p.set_physics_process(false)
    p.get_node("HUD").visible=false
    p.third_person=true
    p.go(2)
    p.rotation.y=0
    p.avatar.reset_face(PI)
    p.position=Vector3(4,.11,-63)
    var cam=Camera3D.new()
    root.add_child(cam)
    cam.fov=42
    cam.current=true
    var dt=1./60.
    for tick in 569:
        var moving=tick>=31 and tick<399
        if tick in [286,461]:
            p.last_space=-1000
            p.space_pressed()
        var before=p.foot
        p.drive(dt,Vector3.FORWARD if moving else Vector3.ZERO,moving and tick>=195)
        p.update_view(dt)
        var track=Vector3(4,.99,p.position.z-.32)
        cam.position=track+Vector3(3.71,.32,-1.16)
        cam.look_at(track)
        if p.foot!=before:print("CONTACT ",tick," ",p.last_contact," ",p.last_step)
        await physics_frame
    print("DONE")
    quit()
