extends SceneTree
var p
var errors:=0
var checks:=0
func _initialize():run.call_deferred()
func check(ok:bool,label:String):
    checks+=1
    if not ok:
        print("FAIL ",label)
        errors+=1
func key(code:int):
    var e=InputEventKey.new()
    e.keycode=code
    e.pressed=true
    p._unhandled_input(e)
    e.pressed=false
    p._unhandled_input(e)
func run():
    if DisplayServer.get_name()!="headless":
        quit(2)
        return
    var cursor=Input.mouse_mode
    var scene=load("res://Tour.tscn").instantiate()
    root.add_child(scene)
    p=scene.get_node("Visitor")
    await physics_frame
    await physics_frame
    p.set_physics_process(false)
    var c=p.photo_mode
    c.path="user://testphoto-%s.cfg"%OS.get_process_id()
    c.shots="user://shots"
    var start:Transform3D=p.eye.global_transform
    var pos:Vector3=p.global_position
    var f:float=p.eye.fov
    var previous_look:float=p.campus.get_node("Sun").directional_shadow_max_distance
    p.get_node("HUD").hide()
    key(KEY_P)
    check(c.active and c.is_visible_in_tree() and not p.hud.visible,"enter")
    key(KEY_V)
    check(c.grid,"grid")
    key(KEY_H)
    check(not c.ui,"hidden")
    key(KEY_H)
    key(KEY_E)
    check(c.slot==1,"choose")
    key(KEY_F9)
    check(c.message.contains("为空"),"empty")
    var wheel=InputEventMouseButton.new()
    wheel.button_index=MOUSE_BUTTON_WHEEL_UP
    wheel.pressed=true
    p._unhandled_input(wheel)
    for i in 60:c.move_camera(1./60.,Vector3.FORWARD,7.2)
    check(absf(p.eye.fov-f+3.)<.02 and start.origin.distance_to(p.eye.global_position)>6.2,"motion and zoom")
    check(p.global_position.is_equal_approx(pos),"no player displacement")
    var stored:Transform3D=p.eye.global_transform
    key(KEY_F5)
    check(FileAccess.file_exists(c.path),"save")
    c.saved.clear()
    c.slot=4
    c.restore()
    check(c.slot==1 and c.saved.has_section_key("slots","1"),"fresh config load")
    c.angles.x=.35
    c.angles.y=.9
    c.move_camera(.2,Vector3.UP,35.)
    key(KEY_F9)
    check(p.eye.global_position.distance_to(stored.origin)<.001 and p.eye.global_basis.z.distance_to(stored.basis.z)<.001,"restore pose")
    check(c.speed==Vector3.ZERO,"stop")
    key(KEY_SEMICOLON)
    check(p.panels.visible and p.panels.page==2 and not c.is_visible_in_tree(),"weather")
    p.panels.close(false)
    check(c.is_visible_in_tree(),"return to camera")
    key(KEY_ESCAPE)
    check(not c.active and not p.get_node("HUD").visible and p.eye.global_transform.is_equal_approx(start),"restore player")
    check(p.eye.fov==f and is_equal_approx(previous_look,p.campus.get_node("Sun").directional_shadow_max_distance),"restore lens")
    p.keys.remap(KEY_P,KEY_I)
    key(KEY_I)
    check(c.active,"remapped camera")
    key(KEY_I)
    var frame:=Image.create(64,32,false,Image.FORMAT_RGB8)
    frame.fill(Color("bfe8c1"))
    var first:String=c.save_image(frame)
    var second:String=c.save_image(frame)
    check(first!=second and Image.load_from_file(first).get_data()==frame.get_data(),"png roundtrip and unique names")
    for q in [0,1,3,2]:
        p.weather.quality(q)
        for mirror in p.campus.get_node("FirstFloor").mirrors:
            if not mirror.capture:mirror.create_view()
            print(q," ",mirror.target_size," actual ",mirror.capture.size)
            check(mirror.capture.size==Vector2i(22,17)*[12,18,24,32][q],"reflection quality")
            check(mirror.material_override.shader.get_shader_uniform_list().size()>=2,"shader compiled")
    check(Input.mouse_mode==cursor,"pointer unchanged")
    print("Photo checks=",checks," errors=",errors)
    quit(1 if errors else 0)
