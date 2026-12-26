extends SceneTree
var p
var a
var room:MeshInstance3D
var cam:Camera3D
var bad:=0
var checks:=0
var out:=OS.get_cmdline_user_args()
const DT=1./60.
func _initialize():run.call_deferred()
func ck(what:String,ok:bool):
    checks+=1
    if not ok:
        print("FAIL ",what," target=",a.target," player=",p.global_position," local=",room.to_local(p.global_position))
        bad+=1
func key(id,press=true,shifted=false):
    var e:=InputEventKey.new()
    e.shift_pressed=shifted
    e.keycode=id
    e.physical_keycode=id
    e.pressed=press
    if a.editor.visible:a.editor._input(e)
    else:p._unhandled_input(e)
func ticks(n):
    for i in n:
        await physics_frame
        p._physics_process(DT)
func place(pos):
    p.position=pos+Vector3.UP*.09
    p.velocity=Vector3.ZERO
    p.fall_time=0.
    await ticks(9)
    a.scan()
    ck("floor",p.is_on_floor())
func shot(label,pos=Vector3.ZERO,aim=Vector3.ZERO,angle=52.):
    if out.is_empty():return
    if pos==Vector3.ZERO:p.eye.current=true
    else:
        cam.current=true
        cam.position=pos
        cam.look_at(aim)
        cam.fov=angle
    for i in 7:await process_frame
    await RenderingServer.frame_post_draw
    ck(label,root.get_texture().get_image().save_png(out[0]+"/"+label+".png")==OK)
    p.eye.current=true
func at_room(label,pos,aim,fov=54.):
    p.get_node("HUD").hide()
    await shot(label,room.to_global(pos),room.to_global(aim),fov)
    p.get_node("HUD").show()

func run():
    var game=load("res://Tour.tscn").instantiate()
    root.add_child(game)
    p=game.get_node("Visitor")
    a=p.activities
    p.set_physics_process(false)
    p.set_process_unhandled_input(false)
    p.weather.set_physics_process(false)
    p.weather.update_weather(20.)
    cam=Camera3D.new()
    root.add_child(cam)
    await physics_frame
    var host=p.campus.get_node("Model")
    room=host.get_node("Room_A_S101")
    print("Bay ",room.global_transform)
    var rooms:=0
    for lamp in p.campus.room_lamps:
        if lamp.get_parent().has_node("LightSwitches") and lamp.get_parent().has_node("Sash2"):rooms+=1
    ck("rooms",rooms==160)
    for sample in ["Room_A_S101","Room_D_N405"]:
        room=host.get_node(sample)
        p.rotation.y=room.rotation.y+PI*.5
        p.avatar.reset_face(p.rotation.y+PI)
        await place(room.to_global(Vector3(-4.05,0,-3.09)))
        ck("switch",a.target=="lamp")
        var lamp=p.campus.active_lamp
        if not lamp:continue
        key(KEY_F)
        ck("only here",not lamp.visible and not room.get_node("BoardLamp").visible and room.get_node("HallLamp1").visible)
        p.weather.cycle.select(3)
        p.weather.update_weather(20.)
        ck("night respects choice",not lamp.visible)
        if sample=="Room_A_S101":await at_room("LightsOff",Vector3(4.77,1.82,2.),Vector3(-5,1.56,2.))
        key(KEY_F)
        ck("on",lamp.visible and room.get_node("BoardLamp").visible)
        if sample=="Room_A_S101":await at_room("LightsOn",Vector3(4.77,1.82,2.),Vector3(-5,1.56,2.))
        p.weather.cycle.select(1)
        p.weather.update_weather(20.)
        for i in 3:
            await place(room.to_global(Vector3(a.PANES[i],0,7.04)))
            ck("window",a.target=="window" and a.slot==i)
            var knob=room.get_node("Sash"+str(i))
            key(KEY_F)
            key(KEY_F)
            await ticks(39)
            ck("opened",knob.position.x>a.PANES[i]+1. and a.busy.is_empty())
            if i==1 and sample=="Room_A_S101":await at_room("Window",Vector3(-1.23,1.74,5.18),Vector3(-.36,1.75,7.82),53.)
            key(KEY_F)
            await ticks(39)
            ck("shut",absf(knob.position.x-a.PANES[i])<.002)
        await place(room.to_global(Vector3(-2.73,0,3.49)))
        ck("stool",a.target=="seat")
        var origin:Vector3=p.position
        for j in 2:
            var chosen=a.point if j==0 else a.middle_seat
            key(KEY_F,true,j==1)
            await ticks(27)
            ck("chosen stool",a.point==chosen and (j==0 or is_equal_approx(absf(a.point.z-2.),2.985) or is_equal_approx(a.point.z,2.)))
            ck("sit",a.sitting and a.seat_time==1. and p.position==origin)
            if not j and sample=="Room_A_S101":
                await at_room("Seated",a.point+Vector3(-1.28,1.09,-1.96),a.point+Vector3(0,.46,0),53.)
                await shot("SeatedView")
            var look=InputEventMouseMotion.new()
            look.relative=Vector2(158,46)
            p._unhandled_input(look)
            await ticks(3)
            ck("turn seated",absf(a.glance.x)>.15)
            key(KEY_ESCAPE if j else KEY_F)
            await ticks(30)
            ck("stand",not a.sitting and p.position.distance_to(origin)<.025 and not p.panels.visible)
        await place(room.to_global(Vector3(-5.18,0,3.48)))
        ck("board",a.target=="board")
        key(KEY_F)
        ck("open editor",a.editor.visible)
        if a.editor.visible:
            var board=a.editor
            var empty=board.bitmap.get_data()
            var paths=[[[110,340],[230,122],[346,340],[110,340]],[[192,184],[250,184],[250,231]],
                [[417,263],[475,263]],[[447,232],[447,291]],[[545,319],[545,164],[699,164],[699,319],[545,319]]]
            var k:=0
            for path in paths:
                board.choose([0,1,2,2,3][k])
                board.remember()
                board.drawing=1
                board.pen=Vector2(-1,-1)
                for vertex in path:
                    board.stroke(board.area.position+Vector2(vertex[0],vertex[1])*.7*board.scale_ui)
                board.drawing=0
                k+=1
            board.flush()
            var drawn=board.bitmap.get_data()
            ck("chalk",empty!=drawn)
            board.choose(6)
            ck("clear",empty==board.bitmap.get_data())
            board.choose(5)
            ck("undo",drawn==board.bitmap.get_data())
            board.flush()
            if sample=="Room_A_S101":await shot("Chalk")
            key(KEY_ESCAPE)
            ck("close editor",not board.visible and not p.panels.visible)
            if sample=="Room_A_S101":await at_room("Blackboard",Vector3(-3.45,1.7,4.47),Vector3(-6.12,1.68,3.48),54.)
            key(KEY_F)
            ck("saved board",drawn==board.bitmap.get_data())
            key(KEY_ENTER)
    print("Classrooms ",rooms," checks ",checks," errors=",bad)
    await place(Vector3(4,0,-66))
    key(KEY_F)
    ck("out of range",a.target=="" and not a.sitting and not a.editor.visible)
    var court=a.court
    for i in court.hoops.size():
        var hoop:Vector3=court.hoops[i]
        var here:=Vector3(hoop.x,.08,hoop.z+(-4.13 if i%2==0 else 4.13))
        ck("free throw line",court.find_line(here) and court.basket==hoop)
    await place(Vector3(190,0,-43.1))
    ck("line",a.target=="shot")
    p.rotation.y=0.
    key(KEY_F)
    await ticks(7)
    key(KEY_ESCAPE)
    ck("cancel",not court.charging and not court.ball.visible)
    key(KEY_F)
    await ticks(36)
    await shot("Aim")
    key(KEY_F,false)
    await ticks(60)
    p.get_node("HUD").hide()
    await shot("Shot",Vector3(195,3.62,-49),Vector3(190,2.73,-45.3),56.)
    p.get_node("HUD").show()
    await ticks(154)
    ck("ball sound",court.bounces>0 and court.speaker.stream==court.audio.bounce)
    ck("score",court.made==1 and court.attempts==1 and not court.flying)
    await place(Vector3(-187.,0,-65.9))
    key(KEY_F)
    await ticks(6)
    key(KEY_F,false)
    await ticks(206)
    ck("miss",court.attempts==2 and court.made==1 and not court.flying)
    # Simulate a fifth-stage player who had already assigned F to jump.
    var settings=ConfigFile.new()
    var legacy="user://activities-legacy-check.cfg"
    settings.set_value("controls",str(KEY_SPACE),KEY_F)
    ck("write old profile",settings.save(legacy)==OK)
    var binding=load("res://controls.gd").new()
    binding.setup(p)
    binding.path=legacy
    binding.restore()
    ck("keep old bindings",binding.bindings[KEY_SPACE]==KEY_F and binding.bindings[KEY_F]!=KEY_F)
    binding.remap(KEY_F,KEY_J)
    binding.defaults()
    binding.restore()
    ck("persist new binding",binding.bindings[KEY_SPACE]==KEY_F and binding.bindings[KEY_F]==KEY_J)
    p.keys.remap(KEY_F,KEY_G)
    key(KEY_F)
    ck("old key",not court.charging)
    key(KEY_G)
    ck("rebound key",court.charging)
    a.cancel()
    p.jet=true
    key(KEY_G)
    ck("airborne",not court.charging)
    print("Interactions checks=",checks," errors=",bad)
    game.queue_free()
    await process_frame
    await process_frame
    quit(bad)
