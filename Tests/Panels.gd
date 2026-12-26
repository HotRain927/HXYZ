extends SceneTree
var player
var menu
var errors:=0
var out:=OS.get_cmdline_user_args()

func _initialize():
    run.call_deferred()
func check(label,ok):
    print(label," ",ok)
    if not ok:errors+=1
func send_key(key,down:=true):
    var e=InputEventKey.new()
    e.pressed=down
    e.keycode=key
    e.physical_keycode=key
    root.push_input(e,true)
func mouse(pos,button=0,pressed=true):
    var e=InputEventMouseMotion.new() if button==0 else InputEventMouseButton.new()
    e.position=pos
    if button:
        e.button_index=button
        e.pressed=pressed
    root.push_input(e,true)
func click(x,y):
    var pos=menu.anchor()+Vector2(x,y)
    mouse(pos,1,true)
    mouse(pos,1,false)
    await process_frame
    await process_frame
func shot(tag):
    for i in 3:await process_frame
    if out.is_empty():return
    for i in 6:await process_frame
    await RenderingServer.frame_post_draw
    if root.get_texture().get_image().save_png(out[0]+"/"+tag+".png")!=OK:errors+=1
func run():
    var main=load("res://Tour.tscn").instantiate()
    root.add_child(main)
    player=main.get_node("Visitor")
    menu=player.panels
    var keys=player.keys
    keys.path=("user://test-bindings-%d.cfg" % OS.get_process_id()) if out.is_empty() else out[0]+"/test.cfg"
    await physics_frame
    check("gate",player.position.distance_to(player.SOUTH_GATE)<.18 and not player.fly)
    await shot("Start")
    check("body visible",not player.avatar.shadow_only)
    for k in [KEY_0,KEY_5,KEY_F1,KEY_G,KEY_Y,KEY_COMMA,KEY_SLASH,KEY_R]:send_key(k)
    check("unused locations",player.position.distance_to(player.SOUTH_GATE)<.2)
    send_key(KEY_ESCAPE)
    await shot("Settings")
    check("open",menu.visible and menu.page==0)
    await click(337,204)
    check("low preset",player.weather.balanced and not player.weather.env.ssr_enabled)
    await click(610,204)
    check("high preset",not player.weather.balanced and player.weather.env.ssr_enabled)
    await click(242,150)
    await shot("Controls")
    check("controls",menu.section==1)
    await click(333,201)
    send_key(KEY_S)
    await shot("Conflict")
    check("occupied",menu.conflict==KEY_S)
    await click(324,355)
    check("swap",keys.bindings[KEY_S]==KEY_W and keys.bindings[KEY_W]==KEY_S)
    await click(335,202)
    send_key(KEY_ESCAPE)
    await shot("Cancel")
    check("cancel",menu.visible and menu.listening==0)
    await click(336,202)
    send_key(KEY_UP)
    print("key ",keys.bindings[KEY_W]," listening ",menu.listening," saved ",keys.status)
    keys.defaults()
    keys.restore()
    check("saved",keys.title(KEY_W)=="Up" or keys.bindings[KEY_W]==KEY_UP)
    await process_frame
    await process_frame
    await click(336,202)
    mouse(menu.origin,8,true)
    mouse(menu.origin,8,false)
    check("mouse binding",keys.bindings[KEY_W]==-8)
    await process_frame
    await process_frame
    await click(754,149)
    check("reset",keys.bindings[KEY_W]==KEY_W)
    send_key(KEY_ESCAPE)
    send_key(KEY_M)
    await shot("Empty")
    check("empty",menu.page==3)
    send_key(KEY_ESCAPE)
    send_key(KEY_SEMICOLON)
    await shot("Weather")
    for period in [0,2,3,1]:
        await click(76+101*period,142)
        player.weather.update_weather(3.)
        check("time "+str(period),player.weather.cycle.selected==period and player.weather.cycle.visible==(period!=1))
    for i in [1,2,3,4,0]:
        await click(155,200+i*69)
        player.weather.update_weather(12.)
        check("weather "+str(i),player.weather.preset==i and player.weather.raining==(i>2))
        if i==3:await shot("Drizzle")
    send_key(KEY_ESCAPE)
    mouse(menu.origin,3)
    for i in 4:await process_frame
    mouse(menu.origin+Vector2.UP*150)
    await shot("Wheel")
    print("wheel ",menu.page," ",menu.pick," cursor ",menu.cursor," ",Input.mouse_mode)
    check("wave selected",menu.pick==0 and menu.visible)
    mouse(menu.origin+Vector2.UP*150,3,false)
    check("release",not menu.visible and player.action=="wave")
    for i in 34:await physics_frame
    await shot("Wave")
    mouse(menu.origin,3)
    mouse(menu.origin+Vector2(153,-88),1)
    check("click confirms",not menu.visible and player.action=="cheer")
    mouse(menu.origin,3,false)
    mouse(menu.origin,3)
    mouse(menu.origin,3,false)
    check("neutral",player.action=="cheer")
    for gesture in ["dance","bow","laugh","punch"]:
        player.emote(gesture)
        check(gesture,player.action==gesture)
        await physics_frame
    await create_timer(.2).timeout
    main.queue_free()
    await process_frame
    await process_frame
    print("DONE errors=",errors)
    quit(errors)
