extends SceneTree
var bad:=0
func ck(what:String,ok:bool):
    print(what," ",ok)
    if not ok:bad+=1

func _initialize():
    run.call_deferred()
func run():
    var fixture=load(get_script().resource_path.get_base_dir().path_join("VisitorFixture.gd"))
    var game=fixture.create(fixture)
    root.add_child(game)
    var p=game.get_node("Visitor")
    var w=p.avatar.wings
    p.set_physics_process(false)
    p.get_node("HUD").visible=false
    var render:=OS.get_cmdline_user_args().size()>0
    var key:=InputEventKey.new()
    key.keycode=KEY_SPACE
    key.pressed=true
    p.go(2)
    await physics_frame
    await physics_frame
    p._unhandled_input(key)
    p.update_view(.016)
    ck("single hidden",not w.visible and not p.jet)
    p.last_space=Time.get_ticks_msec()-500
    p._unhandled_input(key)
    ck("late hidden",not p.jet)
    p._unhandled_input(key)
    ck("double starts",p.jet and p.third_person and not w.visible)
    p.global_position=Vector3(4,9,-96)
    p.rotation.y=0
    p.eye.rotation.x=-.1
    for j in range(66):
        p.update_view(1.0/60)
        if j==14:ck("partial",w.visible and w.spread>.35 and w.spread<.54)
        if j==34:ck("spread",w.visible and w.spread==1.0)
        if render and j in [14,34,56]:
            await shot(p.eye,"Wings"+str(j))
    if render:
        var camera:=Camera3D.new()
        root.add_child(camera)
        camera.far=1100
        camera.current=true
        camera.fov=36
        for angle in [0.0,.72,PI]:
            camera.position=p.position+Vector3(sin(angle)*3.73,1.48,-cos(angle)*3.73)
            camera.look_at(p.position+Vector3.UP*.98)
            await shot(camera,"Flight"+str(int(angle*10)))
    for fast in [false,true,false]:
        for j in 40:
            await physics_frame
            p.drive(1.0/60,Vector3.FORWARD,fast)
            p.update_view(1.0/60)
            if j==5 and fast:ck("ramp",-p.velocity.z>15 and -p.velocity.z<32)
        ck("speed "+str(-p.velocity.z),is_equal_approx(-p.velocity.z,32.0 if fast else 15.0))
        ck("pitch "+str(p.avatar.rotation.x),abs(p.avatar.rotation.x-(.67 if fast else .0))<.02)
        ck("field "+str(p.eye.fov),abs(p.eye.fov-(72 if fast else 63))<.1)
        if render and fast:
            await shot(p.eye,"DashBack")
            var cam:=Camera3D.new()
            root.add_child(cam)
            cam.fov=35
            cam.position=p.position+Vector3(3,1.6,-2.85)
            cam.look_at(p.position+Vector3(0,1,0))
            await shot(cam,"Dash")
    for j in 17:
        await physics_frame
        p.drive(1.0/60,Vector3.ZERO,true)
        p.update_view(1.0/60)
    var tap:=InputEventKey.new()
    tap.keycode=KEY_SHIFT
    tap.pressed=true
    p._unhandled_input(tap)
    tap.pressed=false
    p._unhandled_input(tap)
    for i in range(19):
        await physics_frame
        p.drive(1.0/60,Vector3.FORWARD,false)
        p.update_view(1.0/60)
    ck("tap boost",p.velocity.length()>31 and p.avatar.rotation.x>.47)
    for i in range(36):
        await physics_frame
        p.drive(1.0/60,Vector3.ZERO,true)
        p.update_view(1.0/60)
    ck("hover upright",abs(p.avatar.rotation.x)<.01 and p.velocity.length()<.02)
    p.velocity=Vector3(0,9,-32)
    var before:Vector3=p.global_position
    p._unhandled_input(key)
    p._unhandled_input(key)
    await physics_frame
    p.drive(1./60.,Vector3.ZERO,false)
    ck("drop on first tick",p.global_position.y<before.y-.08 and absf(p.global_position.z-before.z)<.001)
    p.update_view(.16)
    ck("fold",not p.jet and w.visible and w.spread>0 and w.spread<1)
    p.update_view(.25)
    ck("folded",not w.visible)
    p._unhandled_input(key)
    p._unhandled_input(key)
    p.update_view(.32)
    p.go(23)
    ck("reset",not w.visible and not p.jet)
    print("DONE errors=",bad)
    for channel in p.effects.values():
        channel.stop()
    await create_timer(.35).timeout
    game.queue_free()
    await process_frame
    await process_frame
    quit(bad)
func shot(cam:Camera3D,id:String):
    cam.current=true
    for i in 5:await RenderingServer.frame_post_draw
    print(id," ",root.get_texture().get_image().save_png(OS.get_cmdline_user_args()[0]+"/"+id+".png"))


