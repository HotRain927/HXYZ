extends Control
# Camera-only travel. The collision capsule and avatar stay at the player's location.
const COUNT:=6
var player
var eye:Camera3D
var keys
var active:=false
var pending:=false
var slot:=0
var grid:=false
var ui:=true
var path:="user://camera-positions.cfg"
var shots:=""
var saved:=ConfigFile.new()
var home:Transform3D
var home_fov:=63.
var home_near:=.045
var home_shadow:=139.
var home_hud:=true
var old_visibility:={}
var speed:=Vector3.ZERO
var angles:=Vector2.ZERO
var target_fov:=63.
var message:=""
var timer:=0.
var font:Font
var plate:=StyleBoxFlat.new()

func setup(p,f:Font):
    player=p
    eye=p.eye
    keys=p.keys
    font=f
    mouse_filter=Control.MOUSE_FILTER_IGNORE
    set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    plate.bg_color=Color("0b2029ed")
    plate.set_corner_radius_all(11)
    plate.border_color=Color("5ba39981")
    plate.set_border_width_all(1)
    if OS.get_cmdline_args().has("--script"):
        path=""
    else:
        var folder:=OS.get_system_dir(OS.SYSTEM_DIR_PICTURES)
        if OS.has_feature("android"):folder=""
        shots=folder.path_join("滑县一中校园漫游") if not folder.is_empty() else "user://Photos"
        restore()
    hide()

func restore():
    saved.clear()
    if path!="" and saved.load(path)==OK:
        var index=saved.get_value("photo","selected",0)
        if typeof(index)==TYPE_INT:slot=clampi(index,0,COUNT-1)

func status(s:String):
    message=s
    timer=2.6
    queue_redraw()

func store_pose():
    if path.is_empty():return
    var next:=ConfigFile.new()
    next.parse(saved.encode_to_text())
    next.set_value("photo","selected",slot)
    next.set_value("slots",str(slot),[eye.global_position,angles,eye.fov])
    if next.save(path)!=OK:
        status("无法保存机位")
        return
    saved=next
    status("已保存机位 %d"%(slot+1))

func recall():
    var row=saved.get_value("slots",str(slot),[])
    if not row is Array or row.size()!=3 or typeof(row[0])!=TYPE_VECTOR3 or typeof(row[1])!=TYPE_VECTOR2 or typeof(row[2]) not in [TYPE_FLOAT,TYPE_INT]:
        status("机位 %d 为空，按 %s 保存"%[slot+1,keys.title(KEY_F5)])
        return
    if not row[0].is_finite() or not row[1].is_finite() or not is_finite(row[2]) or row[0].length()>2000.:
        status("机位数据无效")
        return
    speed=Vector3.ZERO
    eye.global_position=row[0]
    angles=row[1]
    angles.x=clampf(angles.x,-1.56,1.56)
    target_fov=clampf(row[2],18.,94.)
    eye.fov=target_fov
    orient()
    status("已载入机位 %d"%(slot+1))

func enter():
    if active:return
    home=eye.transform
    home_fov=eye.fov
    home_near=eye.near
    home_shadow=player.campus.get_node("Sun").directional_shadow_max_distance
    home_hud=player.get_node("HUD").visible
    for child in player.get_node("HUD").get_children():
        if child is CanvasItem and child!=self:
            old_visibility[child]=child.visible
            child.hide()
    player.get_node("HUD").show()
    active=true
    grid=false
    ui=true
    speed=Vector3.ZERO
    var dir:Vector3=-eye.global_basis.z
    angles=Vector2(asin(clampf(dir.y,-1.,1.)),atan2(-dir.x,-dir.z))
    target_fov=eye.fov
    player.shoes.stop()
    player.last_space=-1000
    timer=0.
    show()
    orient()
    queue_redraw()

func leave():
    if not active:return
    active=false
    hide()
    eye.transform=home
    eye.fov=home_fov
    eye.near=home_near
    player.campus.get_node("Sun").directional_shadow_max_distance=home_shadow
    player.get_node("HUD").visible=home_hud
    for child in old_visibility:
        if is_instance_valid(child):child.visible=old_visibility[child]
    old_visibility.clear()
    player.last_space=-1000
    player.campus.set_player_room(player.global_position,player.fly)

func orient():
    eye.global_basis=Basis.from_euler(Vector3(angles.x,angles.y,0.))
    var h:=eye.global_position.y
    eye.near=clampf((h-31.)*.008,.045,3.5)
    player.campus.get_node("Sun").directional_shadow_max_distance=clampf(h*2.42,139.,1150.)

func move_camera(dt:float,direction:Vector3,rate:float):
    var wish:Vector3=eye.global_basis*Vector3(direction.x,0.,direction.z)+Vector3.UP*direction.y
    var goal:=wish.limit_length(1.)*rate
    var decay:=exp(-dt*10.)
    # Analytic integral of the damped velocity, independent of the frame rate.
    var at:=eye.global_position+goal*dt+(speed-goal)*((1.-decay)*.1)
    speed=goal+(speed-goal)*decay
    if speed.length_squared()<.000001:speed=Vector3.ZERO
    eye.global_position=at.clamp(Vector3(-590.,.12,-490.),Vector3(485.,760.,80.))
    eye.fov=lerpf(eye.fov,target_fov,1.-exp(-dt*14.))
    orient()

func step(dt:float):
    if pending:return
    player.marker.hide()
    var v:=Vector3(player.held(KEY_D)-player.held(KEY_A),player.held(KEY_SPACE)-player.held(KEY_Q),player.held(KEY_S)-player.held(KEY_W))
    var rate:=1.25 if keys.down(KEY_CTRL) else (35. if keys.down(KEY_SHIFT) else 7.2)
    move_camera(dt,v,rate)
    if Engine.get_physics_frames()%6==0:
        player.campus.set_player_room(eye.global_position-Vector3.UP*1.53,false)
    if timer>0.:
        timer-=dt
        if timer<=0.:queue_redraw()
    if ui and Engine.get_physics_frames()%4==0:queue_redraw()

func consume(e:InputEvent)->bool:
    if pending:return true
    if active and e is InputEventMouseMotion:
        if player.touch!=null or Input.mouse_mode==Input.MOUSE_MODE_CAPTURED:
            var gain:float=.000023*keys.options.sensitivity*minf(1.,eye.fov/63.)
            angles.x=clampf(angles.x-e.relative.y*gain,-1.56,1.56)
            angles.y-=e.relative.x*gain
            orient()
        return true
    if not (e is InputEventKey or e is InputEventMouseButton) or not e.pressed or e.is_echo():return active
    var id:int=keys.action(e)
    if id==KEY_F12:
        shutter()
        return true
    if not active:
        if id!=KEY_P:return false
        if player.activities.court.flying or player.activities.court.charging or player.activities.sitting:return false
        enter()
        return true
    match id:
        KEY_P,KEY_ESCAPE:leave()
        KEY_F5:store_pose()
        KEY_F9:recall()
        KEY_E:
            slot=(slot+1)%COUNT
            timer=0.
        KEY_V:grid=not grid
        KEY_H:ui=not ui
        KEY_SEMICOLON:
            speed=Vector3.ZERO
            player.panels.present(2)
        KEY_K:player.weather.toggle()
        _:
            if e is InputEventMouseButton and e.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
                target_fov=clampf(target_fov+(-3. if e.button_index==MOUSE_BUTTON_WHEEL_UP else 3.),18.,94.)
    queue_redraw()
    return true

func save_image(img:Image)->String:
    if not img or img.is_empty() or shots.is_empty():return ""
    var folder:=ProjectSettings.globalize_path(shots)
    if DirAccess.make_dir_recursive_absolute(folder)!=OK:return ""
    var stem:=Time.get_datetime_string_from_system().replace(":","-").replace("T","_")
    var out:=folder.path_join(stem+".png")
    var i:=1
    while FileAccess.file_exists(out):
        out=folder.path_join(stem+"_%02d.png"%i)
        i+=1
    return out if img.save_png(out)==OK else ""

func shutter():
    if pending or DisplayServer.get_name()=="headless":return
    pending=true
    var overlay:CanvasLayer=player.get_node("HUD")
    var shown:=overlay.visible
    overlay.hide()
    if player.touch:
        player.touch.reset()
        player.touch.hide()
    await RenderingServer.frame_post_draw
    if not is_inside_tree():return
    var image:=get_viewport().get_texture().get_image()
    overlay.visible=shown
    if player.touch:player.touch.show()
    pending=false
    var out:=save_image(image)
    var note:="截图保存失败，请检查图片目录" if out.is_empty() else "已保存   "+out
    if active:status(note)
    else:
        player.notice=note
        player.display_time=3.2

func caption(pos:Vector2,s:String,px:int,color:Color):
    draw_string(font,pos,s,HORIZONTAL_ALIGNMENT_LEFT,-1,px,color)

func _draw():
    if not active or not ui:return
    if grid:
        for t in [1./3.,2./3.]:
            draw_line(Vector2(size.x*t,0),Vector2(size.x*t,size.y),Color(1.,1.,1.,.42),1.)
            draw_line(Vector2(0,size.y*t),Vector2(size.x,size.y*t),Color(1.,1.,1.,.42),1.)
    if player.touch!=null:return
    var sc:=minf(1.,size.x/964.)
    var accent:=Color("94e3cf")
    var ink:=Color("eef5f3")
    var dim:=Color("c4d4da")
    draw_set_transform(Vector2(size.x*.5-454.*sc,size.y-110.*sc),0.,Vector2.ONE*sc)
    draw_style_box(plate,Rect2(0,0,908,88))
    caption(Vector2(20,31),"摄影",19,accent)
    caption(Vector2(86,31),"视角 %d°    高度 %.1f m"%[roundi(eye.fov),eye.global_position.y],16,ink)
    for i in COUNT:
        var r:=Rect2(325+i*36,11,30,28)
        draw_rect(r,accent if i==slot else Color("30515b"))
        caption(r.position+Vector2(10,20),str(i+1),16,Color("0c2630") if i==slot else ink)
        if saved.has_section_key("slots",str(i)):draw_line(r.position+Vector2(7,25),r.position+Vector2(23,25),Color("da8738"),2.)
    caption(Vector2(562,31),"%s 选机位     %s 保存     %s 载入     %s 拍照"%[keys.title(KEY_E),keys.title(KEY_F5),keys.title(KEY_F9),keys.title(KEY_F12)],16,ink)
    var help:="%s%s%s%s 移动    %s / %s 升降    %s 慢移    滚轮变焦    %s 网格    %s 天气    %s 隐藏    Esc 退出"%[keys.title(KEY_W),keys.title(KEY_A),keys.title(KEY_S),keys.title(KEY_D),keys.title(KEY_SPACE),keys.title(KEY_Q),keys.title(KEY_CTRL),keys.title(KEY_V),keys.title(KEY_SEMICOLON),keys.title(KEY_H)]
    draw_string(font,Vector2(20,68),message if timer>0 else help,HORIZONTAL_ALIGNMENT_LEFT,873,16,accent if timer>0 else dim)
