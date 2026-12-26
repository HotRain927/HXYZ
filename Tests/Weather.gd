extends SceneTree
var errors:=0
var output:=OS.get_cmdline_user_args()
func check(label:String,ok:bool):
    print(label," ",ok)
    if not ok:errors+=1

func _initialize():
    run.call_deferred()

func shot(label:String):
    if output.size()==0:return
    for i in 12:await process_frame
    var t0:=Time.get_ticks_usec()
    for i in 18:await process_frame
    print("PERF ",label," ms=",snappedf((Time.get_ticks_usec()-t0)/18000.,.01)," calls=",Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)," triangles=",Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)," MB=",int(Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED)/1048576))
    await RenderingServer.frame_post_draw
    check(label,root.get_texture().get_image().save_png(output[0]+"/"+label+".png")==OK)

func run():
    var fixture=load(get_script().resource_path.get_base_dir().path_join("VisitorFixture.gd"))
    var game=fixture.create(fixture)
    root.add_child(game)
    var p=game.get_node("Visitor")
    p.set_physics_process(false)
    p.set_process_unhandled_input(false)
    Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
    var w=p.weather
    w.set_physics_process(false)
    p.get_node("HUD").visible=false
    p.third_person=false
    p.go(2)
    p.eye.rotation.x=-.09
    await physics_frame
    print("materials ",w.finishes.size())
    check("surface materials",w.finishes.size()>20)
    check("rain loop",w.rain_audio.stream.loop_mode==AudioStreamWAV.LOOP_FORWARD)
    check("dry start",not w.drops.visible and not w.raining and w.saturation==0.)
    check("roof",w.exposed(p.position) and not w.exposed(p.positions[4][0]))
    for id in [1,2,4,6,26]:
        p.global_position=p.positions[id][0]
        p.footfall(false)
        var goal={1:"asphalt",2:"stone",4:"tile",6:"grass",26:"track"}[id]
        check("step "+p.last_step,p.last_step==goal)
    for entry in [[-47.75,-207.75,"wood"],[-432.,-213.25,"brick"]]:
        p.global_position=Vector3(entry[0],.07,entry[1])
        p.footfall(false)
        check("step "+p.last_step,p.last_step==entry[2])
    p.go(2)
    p.eye.rotation.x=-.09
    await shot("PlazaSun")
    var key:=InputEventKey.new()
    key.keycode=KEY_K
    key.pressed=true
    p._unhandled_input(key)
    check("K no teleport",p.last==2 and w.raining)
    for i in 100:w.update_weather(.05)
    var early:float=w.saturation
    check("early",w.drops.visible and early>.01 and early<.25)
    await shot("PlazaFirstRain")
    for i in 448:w.update_weather(.05)
    check("pools",w.saturation>early+.5 and w.saturation<1.)
    p.footfall(false)
    check("wet footfall",p.effects.water0.playing)
    await shot("PlazaRain")
    p.eye.rotation.x=-.54
    await shot("PlazaGround")
    p.go(4)
    w.drops.global_position=p.eye.global_position
    await shot("ClassRain")
    p.go(1)
    w.drops.global_position=p.eye.global_position
    await shot("GateRain")
    p._unhandled_input(key)
    w.update_weather(2.)
    check("stop slow dry",not w.raining and not w.drops.visible and w.saturation>.55)
    w.update_weather(88.)
    check("dry again",w.saturation==0. and w.cover==0.)
    await shot("GateSun")
    p.go(4)
    await shot("ClassSun")
    p.go(26)
    await shot("CourtSun")
    p.go(32)
    await shot("GallerySun")
    for channel in p.effects.values():channel.stop()
    # Let the audio mixer consume the stop requests before destroying the scene.
    await create_timer(.35).timeout
    game.queue_free()
    await process_frame
    await process_frame
    print("DONE errors=",errors)
    quit(errors)
