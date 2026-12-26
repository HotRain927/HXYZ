extends SceneTree
var capture=OS.get_cmdline_user_args()
var player
var weather
var errors:=0

func _initialize():
    run.call_deferred()

func view(label:String,id:int,pitch:float,yaw= null):
    player.go(id)
    player.eye.rotation.x=pitch
    if yaw!=null:player.rotation.y=yaw
    player.update_view(.016)
    player.adjust_distance()
    weather.update_weather(.0)
    if capture.is_empty():return
    for i in 12:await process_frame
    var begin=Time.get_ticks_usec()
    for i in 18:await process_frame
    await RenderingServer.frame_post_draw
    print(label," ms=",snappedf((Time.get_ticks_usec()-begin)/18000.,.1)," draws=",Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)," MB=",int(Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED)/1048576))
    if root.get_texture().get_image().save_png(capture[0]+"/"+label+".png")!=OK:errors+=1

func run():
    var fixture=load(get_script().resource_path.get_base_dir().path_join("VisitorFixture.gd"))
    var game=fixture.create(fixture)
    root.add_child(game)
    player=game.get_node("Visitor")
    player.set_physics_process(false)
    player.get_node("HUD").visible=false
    player.third_person=false
    weather=player.weather
    weather.set_physics_process(false)
    await physics_frame
    await view("Plaza",2,.16)
    await view("Field",26,.26)
    await view("Sky",7,.64,-.9)
    await view("Gate",1,.02)
    await view("Lotus",5,.015)
    await view("Class",4,-.06)
    await view("Court",36,.12)
    await view("Aerial",16,-.035)
    await view("Sun",7,.46,deg_to_rad(-50.))
    await view("Porch",37,-.046)
    await view("Leaves",5,-.61,1.74)
    await view("Rear",38,.33)
    await view("Garden",32,-.19)
    print("foliage materials ",weather.foliage.size())
    if weather.foliage.size()<8:errors+=1
    if weather.env.sky.sky_material.get_shader_parameter("clouds").get_width()!=6144:errors+=1
    weather.toggle_quality()
    await view("Fast",5,.015)
    if not weather.balanced or weather.env.ssil_enabled:errors+=1
    weather.toggle_quality()
    if weather.balanced or not weather.env.ssil_enabled:errors+=1
    weather.toggle()
    for i in 630:weather.update_weather(.05)
    await view("Rain",2,.065)
    await view("WetPorch",37,-.046)
    await view("WetLeaves",5,-.61,1.74)
    weather.toggle()
    weather.update_weather(95.)
    print("DONE errors=",errors)
    quit(errors)
