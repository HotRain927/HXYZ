extends Control
# Every contact owns one gesture until release, even if its position crosses another control.
const MOVE=-101
const LOOK=-102
const WINGS=-103
const WHEEL=-104
const ZOOM_IN=-105
const ZOOM_OUT=-106
const MIDDLE=-107
const MINT=Color("95f0d9")
const GOLD=Color("ffda86")
const INK=Color("10232ed4")
const WHITE=Color("f7fbff")
const ACTIONS={"board":"书写","window":"推窗","lamp":"灯光","seat":"坐下","shot":"投篮"}
var p
var font:Font
var contacts:={}
var buttons:={}
var base:=Vector2.ZERO
var modal_finger:=-1
var previous:=[]
var safe:=Rect2()
var radius:=93.
var photo:=false
var help_time:=5.

func setup(player,face:Font):
    p=player
    font=face
    mouse_filter=MOUSE_FILTER_IGNORE
    set_anchors_and_offsets_preset(PRESET_FULL_RECT)
    get_window().focus_exited.connect(reset)
    resized.connect(layout)
    p.panels.visibility_changed.connect(reset)
    p.activities.editor.visibility_changed.connect(reset)
    layout()

func reset():
    contacts.clear()
    modal_finger=-1
    p.keys.pressed.clear()
    p.keys.stick=Vector2.ZERO
    if p.activities.court.charging:p.activities.court.cancel()
    if p.activities.editor.visible:p.activities.editor.drawing=0
    previous=[]
    queue_redraw()

func _notification(what):
    if not is_inside_tree() or not p:return
    if what==NOTIFICATION_APPLICATION_PAUSED:reset()
    if what==NOTIFICATION_WM_GO_BACK_REQUEST:
        if p.panels.visible:p.panels.close(false)
        elif p.activities.editor.visible:p.activities.editor.finish()
        else:send(KEY_ESCAPE)
        get_viewport().set_input_as_handled()

func blocked()->bool:
    return p.panels.visible or p.activities.editor.visible or p.photo_mode.pending

func _process(dt):
    if not p:return
    var a=p.activities
    help_time=maxf(0.,help_time-dt)
    var now=[size,blocked(),p.jet,p.fly,p.swimming,p.third_person,p.near_door,
        p.near_door.get_meta("open",false) if p.near_door else false,
        a.target,a.sitting,p.sprinting(),a.court.charging,a.court.flying,p.photo_mode.active,
        p.photo_mode.slot,p.photo_mode.timer>0.,help_time>0.]
    if now!=previous:
        previous=now
        layout()

func add(id:int,at:Vector2,caption:String,r:=44.,accent:=Color.WHITE):
    buttons[id]=[at,caption,r,accent]

func layout():
    if not p:return
    safe=Rect2(Vector2.ZERO,size)
    if OS.has_feature("android"):
        var cut:=Rect2(DisplayServer.get_display_safe_area())
        if cut.has_area():
            var inner:=safe.intersection(get_viewport().get_screen_transform().affine_inverse()*cut)
            if inner.has_area():safe=inner
    buttons.clear()
    queue_redraw()
    if blocked():return
    var a=p.activities
    var left:=safe.position+Vector2(68,64)
    var right:=Vector2(safe.end.x-71,left.y)
    var corner:=safe.end-Vector2(129,150)
    photo=p.photo_mode.active
    add(KEY_ESCAPE,right,"退出" if photo or a.sitting or a.court.charging else "菜单",43.)
    if a.court.charging:return
    if a.sitting:
        add(KEY_F,corner,"起立",58.,MINT)
        add(KEY_V,left,"视角")
        return
    if not contacts.values().has(MOVE):base=Vector2(safe.position.x+174,safe.end.y-163)
    add(KEY_SEMICOLON,left,"天气")
    add(KEY_V,left+Vector2(106,0),"网格" if photo else ("一人称" if p.third_person else "三人称"))
    if photo:
        add(KEY_E,left+Vector2(212,0),"机位"+str(p.photo_mode.slot+1))
        add(KEY_F5,left+Vector2(318,0),"保存")
        add(KEY_F9,left+Vector2(424,0),"载入")
        add(KEY_F12,corner,"拍摄",61.,GOLD)
        add(ZOOM_IN,right+Vector2(0,110),"拉近")
        add(ZOOM_OUT,right+Vector2(0,210),"拉远")
        add(KEY_SPACE,corner-Vector2(116,59),"上升")
        add(KEY_Q,corner-Vector2(116,-48),"下降")
        return
    if not p.fly:add(WHEEL,right-Vector2(106,0),"动作")
    if p.fly:add(KEY_TAB,right-Vector2(106,0),"返回")
    else:add(WINGS,corner-Vector2(0,135),"收翼" if p.jet else "展翅",51.,MINT)
    var airborne:bool=p.fly or p.jet
    add(KEY_SPACE,corner,"上升" if airborne else ("上浮" if p.swimming else "跳跃"),62.,GOLD)
    add(KEY_Q if airborne or p.swimming else KEY_CTRL,corner-Vector2(127,-38),"下降" if airborne else ("下潜" if p.swimming else ("翻滚" if p.sprinting() else "下蹲")),46.)
    if p.jet:add(KEY_T,corner-Vector2(132,88),"螺旋",49.,MINT)
    if p.near_door and not p.fly:
        add(KEY_E,corner-Vector2(257,32),"关门" if p.near_door.get_meta("open") else "开门",52.,MINT)
    if not airborne and not p.swimming and ACTIONS.has(a.target) and not a.court.flying:
        add(KEY_F,corner-Vector2(132,88),ACTIONS[a.target],50.,MINT)
        if a.target=="seat":add(MIDDLE,corner-Vector2(254,147),"坐中间")

func label(center:Vector2,words:String,px:int,color:Color,width:=150.):
    draw_string(font,center+Vector2(-width*.5,px*.34),words,HORIZONTAL_ALIGNMENT_CENTER,width,px,color)

func _draw():
    if not p or blocked():return
    if not p.activities.sitting and not p.activities.court.charging:
        draw_circle(base,radius,Color("10232e72"))
        draw_arc(base,radius,0,TAU,64,Color("ffffff82"),2,true)
        var stick:Vector2=p.keys.stick
        var knob:=base+stick*radius*.78
        draw_circle(knob,40,Color("f8ffffac") if stick.length()<.87 else MINT,true,-1,true)
        if stick.length()>.87 and not photo:label(knob,"跑",21,INK)
        if help_time>0 and not photo and not p.jet and not p.fly:
            label(base-Vector2(0,radius+31),"推到底奔跑",21,WHITE)
            label(Vector2(safe.end.x-275,safe.get_center().y-50),"滑动转向",21,WHITE)
    for id in buttons:
        var b:Array=buttons[id]
        var active:=contacts.values().has(id)
        draw_circle(b[0],b[2],b[3] if active else INK,true,-1,true)
        draw_arc(b[0],b[2]-2,0,TAU,64,Color(b[3],.74),2,true)
        label(b[0],b[1],21 if b[1].length()>=3 else 24,INK if active else b[3])
    if photo and p.photo_mode.timer>0.:
        label(Vector2(safe.get_center().x,safe.end.y-64),p.photo_mode.message,19,WHITE,720.)

func send(id:int,down:=true,shifted:=false):
    if id==KEY_T:
        if down:p.start_spiral()
        return
    var code:int=p.keys.bindings.get(id,id)
    var event:InputEvent
    if code<0:
        event=InputEventMouseButton.new()
        event.button_index=-code
    else:
        event=InputEventKey.new()
        event.keycode=code
        event.physical_keycode=code
    event.pressed=down
    event.shift_pressed=shifted
    p._unhandled_input(event)

func route_ui(e):
    # The existing menus and writing surface use mouse coordinates. Only
    # forward one contact, so closing a panel cannot also advance the player.
    var m:InputEventMouse
    if e is InputEventScreenTouch:
        if e.pressed and modal_finger<0:modal_finger=e.index
        if e.index!=modal_finger:return
        m=InputEventMouseButton.new()
        m.button_index=MOUSE_BUTTON_LEFT
        m.pressed=e.pressed and not e.canceled
        if not e.pressed:modal_finger=-1
    else:
        if e.index!=modal_finger:return
        m=InputEventMouseMotion.new()
        m.relative=e.relative
    m.position=e.position
    if p.panels.visible:p.panels._input(m)
    elif p.activities.editor.visible:p.activities.editor._input(m)

func begin(index:int,at:Vector2):
    var id:=0
    for key in buttons:
        var b:Array=buttons[key]
        if at.distance_to(b[0])<=b[2]+5:
            id=key
            break
    if not id:
        if at.x<safe.position.x+safe.size.x*.41 and at.y>safe.get_center().y and not p.activities.sitting:
            id=MOVE
        else:id=LOOK
    if contacts.values().has(id):return
    contacts[index]=id
    match id:
        MOVE:base=at
        LOOK:pass
        WHEEL:p.panels.present(1)
        WINGS:p.toggle_wings()
        ZOOM_IN,ZOOM_OUT:p.photo_mode.target_fov=clampf(p.photo_mode.target_fov+(-6. if id==ZOOM_IN else 6.),18.,94.)
        MIDDLE:send(KEY_F,true,true)
        _:
            if id in [KEY_SPACE,KEY_CTRL,KEY_Q]:p.keys.pressed[id]=true
            if not (id==KEY_SPACE and (p.jet or p.fly or photo)):send(id)
    queue_redraw()

func _input(e:InputEvent):
    if not (e is InputEventScreenTouch or e is InputEventScreenDrag):return
    get_viewport().set_input_as_handled()
    if blocked():
        if not p.photo_mode.pending:route_ui(e)
        return
    if e is InputEventScreenTouch and e.pressed and not e.canceled:
        begin(e.index,e.position)
        return
    var id:int=contacts.get(e.index,0)
    if not id:return
    if e is InputEventScreenTouch:
        contacts.erase(e.index)
        p.keys.pressed.erase(id)
        if id==MOVE:p.keys.stick=Vector2.ZERO
        if id==KEY_F:
            if e.canceled:p.activities.court.cancel()
            else:send(KEY_F,false)
    elif id==MOVE:
        var motion:Vector2=(e.position-base)/radius
        p.keys.stick=motion.normalized()*clampf((motion.length()-.12)/.88,0.,1.)
    elif id==LOOK:
        var look:=InputEventMouseMotion.new()
        look.relative=e.relative*1.55
        p._unhandled_input(look)
    queue_redraw()
