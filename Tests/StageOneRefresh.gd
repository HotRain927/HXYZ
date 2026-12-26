extends SceneTree
# Real menu input and scene state. No display, no window capture, no player profile.
var p
var menu
var keys
var errors:=0
var checks:=0
func _initialize():run.call_deferred()
func check(ok:bool,label:String):
    checks+=1
    if not ok:
        errors+=1
        print("FAIL ",label)
func press(code:int):
    var e:InputEvent
    if code>0:
        e=InputEventKey.new()
        e.keycode=code
        e.physical_keycode=code
    else:
        e=InputEventMouseButton.new()
        e.position=menu.origin
        e.button_index=-code
    e.pressed=true
    root.push_input(e,true)
    e.pressed=false
    root.push_input(e,true)
func run():
    if DisplayServer.get_name()!="headless":quit(2);return
    var scene=load("res://Tour.tscn").instantiate()
    root.add_child(scene)
    p=scene.get_node("Visitor")
    menu=p.panels
    keys=p.keys
    var w=p.weather
    var initial_pointer=Input.mouse_mode
    w.set_physics_process(false)
    await physics_frame
    await physics_frame
    p.set_physics_process(false)
    check(keys.path.is_empty(),"script isolated")
    keys.path="user://stage-one-check-%d.cfg"%OS.get_process_id()
    keys.remap(KEY_W,KEY_UP)
    keys.remap(KEY_M,-8)
    keys.remap(KEY_SEMICOLON,-9)
    keys.remap(KEY_SPACE,KEY_I)
    var cfg=ConfigFile.new()
    check(cfg.load(keys.path)==OK,"read profile")
    cfg.set_value("controls",str(KEY_A),"invalid")
    cfg.set_value("controls",str(KEY_D),KEY_S)
    cfg.set_value("settings","volume",160)
    cfg.save(keys.path)
    keys.defaults()
    keys.restore()
    check(keys.bindings[KEY_W]==KEY_UP and keys.bindings[KEY_SPACE]==KEY_I,"preserve unaffected")
    check(keys.bindings[KEY_A]==KEY_A and keys.bindings[KEY_D]==KEY_D and keys.options.volume==100,"repair")
    for id in keys.labels:
        check(keys.valid(keys.bindings[id]) and keys.bindings.find_key(keys.bindings[id])==id,"bijection "+str(id))
    press(-8)
    check(menu.page==3,"open empty")
    press(-9)
    check(menu.page==2,"switch via mouse")
    press(KEY_DOWN)
    press(KEY_LEFT)
    check(w.preset==1 and w.cycle.selected==0,"weather arrows")
    press(KEY_K)
    check(w.raining,"rain key inside panel")
    press(KEY_UP)
    check(w.preset==3,"pick drizzle")
    press(KEY_K)
    check(w.preset==1 and not w.raining,"return to cloudy")
    press(KEY_K)
    check(w.preset==3 and w.raining,"return to drizzle")
    press(-9)
    check(not menu.visible,"close via mouse")
    press(KEY_ESCAPE)
    menu.section=1
    press(-5)
    check(menu.keypage==1,"wheel forward")
    press(KEY_PAGEUP)
    check(menu.keypage==0,"page up")
    menu.hit("bind"+str(KEY_W))
    press(KEY_S)
    press(KEY_ENTER)
    check(keys.bindings[KEY_W]==KEY_S and keys.bindings[KEY_S]==KEY_UP,"confirm swap")
    menu.hit("section0")
    menu.point(menu.anchor()+Vector2(513.5,450)*menu.ui_scale())
    menu.hit("volume")
    menu.focus_lost()
    check(not menu.visible and menu.drag=="","focus release")
    var restored=preload("res://controls.gd").new()
    restored.setup(p)
    restored.path=keys.path
    restored.restore()
    check(restored.options.volume==50 and restored.bindings==keys.bindings,"reloaded slider and bindings")
    DirAccess.remove_absolute(ProjectSettings.globalize_path(keys.path))
    menu.present(1,true)
    press(KEY_RIGHT)
    press(KEY_ENTER)
    check(p.action=="wave" and not menu.visible,"keyboard gesture")
    check(Input.mouse_mode==initial_pointer,"pointer unchanged")
    var panes=p.campus.glazing.surfaces
    check(panes.size()==2 and p.campus.glazing.painted.size()==2,"two glazing and frame types")
    p.activities.room=p.campus.get_node("Model/Room_A_S101")
    p.activities.slot=1
    p.activities.slide()
    for i in 40:await physics_frame
    check(panes.size()==3,"independent sash")
    print("Widths ",panes[0].get_shader_parameter("open_width")," ",panes[-1].get_shader_parameter("open_width"))
    check(panes[-1].get_shader_parameter("open_width").y>1. and panes[0].get_shader_parameter("open_width")==Vector3.ZERO,"opening isolated")
    w.cycle.select(1)
    w.select(0)
    w.update_weather(90.)
    var pos=p.eye.global_transform
    var energy=INF
    var contrast=INF
    for stage in 5:
        w.select(stage)
        w.update_weather(12.)
        check(w.sun.light_energy<energy and w.sun.shadow_opacity<contrast,"light order "+str(stage))
        energy=w.sun.light_energy
        contrast=w.sun.shadow_opacity
        check(w.env.sky.sky_material.get_shader_parameter("storm")==w.cover,"cloud state "+str(stage))
        print("preset=",stage," energy=",snappedf(energy,.001)," opacity=",snappedf(contrast,.001)," film=",snappedf(w.window_film,.001))
        for mat in panes:
            var amount:Vector2=mat.get_shader_parameter("pane_water")
            check(amount.is_equal_approx(Vector2(w.window_film,w.strength)),"glass sync")
    check(p.eye.global_transform.is_equal_approx(pos),"stationary camera")
    w.select(0)
    w.update_weather(2.)
    check(w.strength==0 and w.window_film>.5,"residual drops")
    w.update_weather(27.)
    check(w.window_film==0. and w.saturation>0.,"window dries before road")
    print("STAGE ONE checks=",checks," errors=",errors)
    quit(1 if errors else 0)