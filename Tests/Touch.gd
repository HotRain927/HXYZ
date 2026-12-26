extends SceneTree
# Launch with --headless --script ../Tests/Touch.gd -- --touch-preview
var p
var pad
var errors:=0
var checks:=0
func check(ok:bool,what:String):
    checks+=1
    if not ok:
        print("FAIL: ",what)
        errors+=1
func touch(id:int,pos:Vector2,down:=true):
    var e:=InputEventScreenTouch.new()
    e.index=id
    e.position=pos
    e.pressed=down
    root.push_input(e,true)
func drag(id:int,pos:Vector2,delta:Vector2):
    var e:=InputEventScreenDrag.new()
    e.index=id
    e.position=pos
    e.relative=delta
    root.push_input(e,true)
func tap(id:int):
    pad.layout()
    check(pad.buttons.has(id),"button "+str(id))
    if not pad.buttons.has(id):return
    var pos:Vector2=pad.buttons[id][0]
    touch(7,pos)
    touch(7,pos,false)
func frames(count:int):
    for i in count:
        await physics_frame
        p._physics_process(1./60.)
func place(pos:Vector3):
    p.position=pos+Vector3.UP*.09
    p.velocity=Vector3.ZERO
    await frames(10)
    p.activities.scan()
    pad.layout()
func _initialize():run.call_deferred()
func run():
    var game=load("res://Tour.tscn").instantiate()
    root.add_child(game)
    p=game.get_node("Visitor")
    pad=p.touch
    if not pad:quit(2);return
    await physics_frame
    await process_frame
    p.set_physics_process(false)
    pad.layout()
    var start:Vector2=pad.base
    var x:float=p.rotation.y
    touch(1,start)
    drag(1,start+Vector2.UP*116,Vector2.UP*116)
    check(p.held(KEY_W)>.95,"move")
    touch(2,Vector2(830,356))
    drag(2,Vector2(902,351),Vector2(72,-5))
    check(absf(p.rotation.y-x)>.05 and p.keys.stick.y<-.9,"look while moving")
    tap(pad.WINGS)
    check(p.jet,"wings")
    tap(KEY_T)
    check(p.spiraling,"spiral")
    var up:Vector2=pad.buttons[KEY_SPACE][0]
    touch(3,up)
    check(p.held(KEY_SPACE)>0 and p.held(KEY_W)>0,"three contacts")
    touch(2,Vector2.ZERO,false)
    check(p.held(KEY_SPACE)>0 and p.held(KEY_W)>0,"release independently")
    touch(3,up,false)
    tap(pad.WINGS)
    check(not p.jet,"fold")
    tap(KEY_ESCAPE)
    check(p.panels.visible and p.keys.stick==Vector2.ZERO and pad.contacts.is_empty(),"menu cancels motion")
    await process_frame
    var back:Vector2=p.panels.anchor()+Vector2(824,34)*p.panels.ui_scale()
    touch(5,back)
    touch(5,back,false)
    check(not p.panels.visible,"touch close")
    p.panels.close(false)
    tap(KEY_SEMICOLON)
    check(p.panels.page==2,"weather panel")
    p.panels.close(false)
    tap(pad.WHEEL)
    check(p.panels.page==1,"wheel")
    p.panels.close(false)
    tap(KEY_V)
    check(not p.third_person,"perspective")
    pad.send(KEY_P)
    check(p.photo_mode.active,"camera")
    var f:float=p.photo_mode.target_fov
    tap(pad.ZOOM_IN)
    check(p.photo_mode.target_fov<f,"zoom")
    tap(KEY_ESCAPE)
    check(not p.photo_mode.active,"leave camera")
    var room=p.campus.get_node("Model/Room_A_S101")
    var board=p.activities.editor
    board.begin(p,room,1)
    touch(4,board.area.get_center())
    drag(4,board.area.get_center()+Vector2(32,12),Vector2(32,12))
    touch(4,board.area.get_center(),false)
    check(board.touched and board.drawing==0,"draw")
    touch(4,board.tools[7].get_center())
    touch(4,board.tools[7].get_center(),false)
    check(not board.visible,"finish writing")
    pad.reset()
    p.third_person=true
    p.rotation.y=room.rotation.y+PI*.5
    p.avatar.reset_face(p.rotation.y+PI)
    await place(room.to_global(Vector3(-4.05,0,-3.09)))
    check(p.activities.target=="lamp","lamp range")
    var lamp=p.campus.active_lamp
    if lamp:
        tap(KEY_F)
        check(not lamp.visible,"turn off")
        tap(KEY_F)
        check(lamp.visible,"turn on")
    await place(room.to_global(Vector3(-2.73,0,3.49)))
    var chosen=p.activities.middle_seat
    tap(pad.MIDDLE)
    await frames(34)
    check(p.activities.sitting and p.activities.point==chosen,"middle seat")
    tap(KEY_F)
    await frames(34)
    check(not p.activities.sitting,"stand")
    await place(Vector3(190,0,-43.1))
    check(p.activities.target=="shot","free throw line")
    if pad.buttons.has(KEY_F):
        var hold:Vector2=pad.buttons[KEY_F][0]
        touch(1,hold)
        await frames(36)
        check(p.activities.court.charging,"hold to charge")
        touch(1,hold,false)
        check(p.activities.court.flying and not p.activities.court.charging,"throw on release")
        await frames(214)
    await place(Vector3(4,0,-66))
    tap(KEY_SPACE)
    tap(KEY_SPACE)
    check(not p.jet,"double tapping jump does not toggle wings")
    var base:Vector2=pad.base
    touch(8,base)
    drag(8,base+Vector2.UP*110,Vector2.UP*110)
    await frames(64)
    tap(KEY_CTRL)
    check(p.action=="roll","rolling at speed")
    pad._notification(Node.NOTIFICATION_APPLICATION_PAUSED)
    check(p.keys.stick==Vector2.ZERO and pad.contacts.is_empty(),"app pause")
    p.near_door=Node3D.new()
    p.add_child(p.near_door)
    p.near_door.set_meta("open",false)
    for dim in [Vector2(1366,768),Vector2(1730,768),Vector2(1366,1024)]:
        pad.size=dim
        for state in ["ground","flight","swim","seat","photo"]:
            p.jet=state=="flight"
            p.swimming=state=="swim"
            p.activities.target="seat" if state=="seat" else ""
            p.photo_mode.active=state=="photo"
            pad.layout()
            for a in pad.buttons:
                var first:Array=pad.buttons[a]
                check(pad.safe.grow(-first[2]).has_point(first[0]),"edge "+state)
                for b in pad.buttons:
                    if b<=a:continue
                    var second:Array=pad.buttons[b]
                    check(first[0].distance_to(second[0])>=first[2]+second[2],"overlap "+state+" "+str(a)+" "+str(b))
    p.photo_mode.active=false
    print("Touch checks=",checks," errors=",errors)
    quit(int(errors>0))
