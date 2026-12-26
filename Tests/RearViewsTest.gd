extends SceneTree
func _initialize():
    run.call_deferred()
func run():
    var fixture=load(get_script().resource_path.get_base_dir().path_join("VisitorFixture.gd"))
    var main=fixture.create(fixture)
    root.add_child(main)
    var p=main.get_node("Visitor")
    await physics_frame
    var errors=0
    for key in [KEY_COMMA,KEY_PERIOD,KEY_5,KEY_8,KEY_Y,KEY_N]:
        var event=InputEventKey.new()
        event.keycode=key
        event.pressed=true
        p.go({KEY_COMMA:37,KEY_PERIOD:38,KEY_5:5,KEY_8:8,KEY_Y:30,KEY_N:31}[key])
        for frame in range(25):
            await physics_frame
        print("view ",p.last," ",p.global_position," ",p.eye.global_position)
        if p.last!={KEY_COMMA:37,KEY_PERIOD:38,KEY_5:5,KEY_8:8,KEY_Y:30,KEY_N:31}[key] or not p.is_on_floor():errors+=1
    p.set_physics_process(false)
    p.global_position=Vector3(-13.76,.1,-273.3)
    for i in range(166):
        await physics_frame
        p.velocity=Vector3(0,-1.5,3)
        p.move_and_slide()
    print("side landing ",p.global_position)
    if abs(p.global_position.y-2.77)>.14:errors+=1
    print("view checks errors=",errors)
    quit(errors)
