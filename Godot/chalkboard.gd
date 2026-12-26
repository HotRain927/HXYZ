extends Control
# Only boards that have been used allocate a texture. Undo applies to the
# current editing session and the finished boards live with the scene.
const Board=preload("res://teaching_board.gd")
const SIZE=Vector2i(520,640)
const COLORS=[Color("fff9e4"),Color("ffda73"),Color("ff9c90"),Color("9ed9ff")]
const NAMES=["白色","黄色","粉色","蓝色","板擦","撤销","清空","完成"]
var font:=SystemFont.new()
var player
var surface:MeshInstance3D
var bitmap:Image
var sheet:ImageTexture
var history:Array[PackedByteArray]=[]
var mode:=0
var area:=Rect2()
var tools:Array[Rect2]=[]
var pen:=Vector2(-1,-1)
var drawing:=0
var touched:=false
var dirty:=false
var old_hud:=true
var old_mouse:=Input.MOUSE_MODE_CAPTURED
var scale_ui:=1.
var pointer:=Vector2.ZERO

func _ready():
    hide()
    set_anchors_and_offsets_preset(PRESET_FULL_RECT)
    mouse_filter=MOUSE_FILTER_STOP
    font.font_names=PackedStringArray(["Microsoft YaHei UI","SimHei"])
    resized.connect(arrange)

func arrange():
    scale_ui=minf(size.x/976.,size.y/(SIZE.y+206.))
    var extent=Vector2(SIZE)*scale_ui
    area=Rect2((size-extent)*.5-Vector2(0,12)*scale_ui,extent)
    tools.clear()
    for i in 8:
        tools.append(Rect2(area.position+Vector2(101*i+(SIZE.x-800)*.5,SIZE.y+22)*scale_ui,Vector2(93,46)*scale_ui))
    queue_redraw()

func begin(p,room:MeshInstance3D,side:int):
    player=p
    var label="Chalk"+str(side)
    surface=room.get_node_or_null(label)
    if not surface:
        surface=MeshInstance3D.new()
        surface.name=label
        var panel:=QuadMesh.new()
        panel.size=Vector2(Board.WRITE_WIDTH,Board.WRITE_HEIGHT)
        surface.mesh=panel
        surface.rotation.y=PI*.5
        surface.position=Vector3(-6.169,Board.HEIGHT,Board.CENTER+Board.WRITE_OFFSET*side)
        surface.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        surface.visibility_range_end=30.
        var mat:=StandardMaterial3D.new()
        mat.roughness=.95
        bitmap=Image.create_empty(SIZE.x,SIZE.y,false,Image.FORMAT_RGBA8)
        bitmap.fill(Color("25473d"))
        sheet=ImageTexture.create_from_image(bitmap)
        mat.albedo_texture=sheet
        surface.material_override=mat
        room.add_child(surface)
    else:
        sheet=surface.material_override.albedo_texture
        bitmap=Image.new()
        bitmap.load_png_from_buffer(surface.get_meta("writing"))
    history.clear()
    touched=false
    drawing=0
    mode=0
    old_hud=p.get_node("HUD").visible
    old_mouse=Input.mouse_mode
    p.get_node("HUD").hide()
    if p.touch==null and DisplayServer.get_name()!="headless":Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
    arrange()
    show()

func finish():
    flush()
    if touched:
        surface.set_meta("writing",bitmap.save_png_to_buffer())
    elif not surface.has_meta("writing"):
        surface.get_parent().remove_child(surface)
        surface.queue_free()
    history.clear()
    drawing=0
    player.get_node("HUD").visible=old_hud
    player.last_space=-1000
    if player.touch==null and DisplayServer.get_name()!="headless" and get_window().has_focus() and not player.has_meta("click_to_play"):Input.mouse_mode=old_mouse
    hide()

func flush():
    if dirty:
        sheet.update(bitmap)
        dirty=false
        queue_redraw()

func _process(_dt):
    if visible:flush()

func remember():
    touched=true
    if history.size()>=12:history.pop_front()
    history.append(bitmap.save_png_to_buffer())

func choose(i:int):
    if i<5:mode=i
    elif i==5 and not history.is_empty():
        bitmap.load_png_from_buffer(history.pop_back())
        dirty=true
    elif i==6:
        remember()
        bitmap.fill(Color("25473d"))
        dirty=true
    elif i==7:finish()
    queue_redraw()

func stroke(at:Vector2):
    if not area.has_point(at):
        pen=Vector2(-1,-1)
        return
    var dest:Vector2=(at-area.position)/scale_ui
    if pen.x<0:pen=dest
    var erase:=drawing==MOUSE_BUTTON_RIGHT or mode==4
    var r:=20 if erase else 3
    var tint:=Color("25473d") if erase else Color(COLORS[mode])
    var steps:=maxi(1,ceili(pen.distance_to(dest)/float(r)))
    for i in range(1,steps+1):
        var pt:=pen.lerp(dest,float(i)/steps)
        bitmap.fill_rect(Rect2i(int(pt.x)-r,int(pt.y)-r,2*r+1,2*r+1).intersection(Rect2i(Vector2i.ZERO,SIZE)),tint)
    pen=dest
    dirty=true

func _input(e:InputEvent):
    if not visible:return
    if e is InputEventKey:
        if e.pressed and not e.echo:
            if e.keycode in [KEY_ESCAPE,KEY_ENTER,KEY_KP_ENTER]:finish()
            elif e.ctrl_pressed and e.keycode==KEY_Z:choose(5)
    elif e is InputEventMouseMotion:
        pointer=e.position
        if drawing:stroke(pointer)
        queue_redraw()
    elif e is InputEventMouseButton and e.button_index in [MOUSE_BUTTON_LEFT,MOUSE_BUTTON_RIGHT]:
        if not e.pressed:
            drawing=0
        elif area.has_point(e.position):
            remember()
            drawing=e.button_index
            pen=Vector2(-1,-1)
            stroke(e.position)
        elif e.button_index==MOUSE_BUTTON_LEFT:
            for i in tools.size():
                if tools[i].has_point(e.position):choose(i)
    get_viewport().set_input_as_handled()

func text_at(pos:Vector2,label:String,width:float,px:int,tint:Color):
    draw_string(font,pos,label,HORIZONTAL_ALIGNMENT_CENTER,width*scale_ui,maxi(10,roundi(px*scale_ui)),tint)

func _draw():
    if not visible or not sheet:return
    var u=scale_ui
    draw_rect(Rect2(Vector2.ZERO,size),Color(.026,.054,.079,.86))
    draw_rect(area.grow(9*u),Color("82988e"))
    draw_rect(area.grow(5*u),Color("162e29"))
    draw_texture_rect(sheet,area,false)
    text_at(area.position+Vector2(0,-30*u),"黑 板 书 写",SIZE.x,26,Color("e8f0e9"))
    for i in tools.size():
        var rect=tools[i]
        var selected:=mode==i or i==7
        var col=Color("a7ddca") if selected else (Color("405b60") if rect.has_point(pointer) else Color("243943"))
        if i<4:
            col=COLORS[i]
            if selected:draw_rect(rect.grow(4*u),Color.WHITE,false,2*u)
        draw_rect(rect,col)
        text_at(rect.position+Vector2(0,30*u),NAMES[i],93,18,Color("173338") if selected or i<4 else Color.WHITE)
    text_at(area.position+Vector2((SIZE.x-800)*.5,SIZE.y+100)*u,"手指书写    点击板擦切换擦除    完成后返回教室" if player.touch else "左键书写    右键擦除    Ctrl + Z 撤销    Esc 完成并返回教室",800,16,Color("d3dfdf"))
    if area.has_point(pointer):draw_circle(pointer,(20 if drawing==2 or mode==4 else 4)*u,Color.WHITE,false,1.5,true)
