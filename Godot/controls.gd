extends RefCounted

# Positive codes are physical keyboard keys. Negative codes are mouse buttons.
# Logic and prompts refer to the default action ID, never the stored binding.
const WHEEL=-3
const NAMES={
    KEY_W:"前进",KEY_S:"后退",KEY_A:"左移",KEY_D:"右移",KEY_SHIFT:"跑步 / 加速",KEY_CTRL:"下蹲 / 下降",
    KEY_SPACE:"跳跃 / 展翅 / 上升",KEY_Q:"飞行下降 / 潜泳",KEY_E:"开关门",KEY_V:"切换视角",KEY_TAB:"自由镜头",
    WHEEL:"动作轮盘",-1:"出拳",-2:"大笑",KEY_T:"加速键 + 此键螺旋",
    KEY_M:"传送面板",KEY_SEMICOLON:"天气面板",KEY_K:"快速切换雨雪",
    KEY_F:"校园互动",KEY_H:"隐藏 / 显示提示",KEY_BACKSLASH:"切换画质",
    KEY_P:"摄影模式",KEY_F12:"无界面截图",KEY_F5:"保存摄影机位",KEY_F9:"载入摄影机位"
}
const QUALITY=["流畅","均衡","精细","极致"]
const LIMIT=[0,30,60,90,120,144]
const DEFAULTS={"quality":2,"fps":0,"sensitivity":100,"volume":100,"fullscreen":false,"vsync":true}
var options:=DEFAULTS.duplicate()
var bindings:={}
var labels:=NAMES.duplicate()
var path:="user://campus-controls.cfg"
var stick:=Vector2.ZERO
var pressed:={}
var owner
var status:=""

func setup(player):
    owner=player
    defaults()
    if owner.weather.phone!=null:
        options.quality=2
        options.fps=2
    # Diagnostic SceneTree runs must not modify the player's preferences.
    if OS.get_cmdline_args().has("--script"):
        path=""
    # Avoid allocating a default shadow atlas and MSAA buffers before the
    # saved profile is known. New installations still use the phone defaults.
    if not restore() and owner.weather.phone!=null:
        apply("quality")
        apply("fps")

func defaults():
    for id in labels:bindings[id]=id

func restore()->bool:
    var cfg:=ConfigFile.new()
    if path.is_empty() or cfg.load(path)!=OK:return false
    # Honour valid custom keys first, then reserve free defaults. Recover just
    # the missing or corrupt entries without losing unrelated custom controls.
    var seen:={}
    var candidate:={}
    var repaired:=false
    for id in labels:
        if not cfg.has_section_key("controls",str(id)):continue
        var code=cfg.get_value("controls",str(id))
        if typeof(code)!=TYPE_INT or not valid(code):
            repaired=true
            continue
        if seen.has(code):
            repaired=true
            if code!=id:continue
            candidate.erase(seen[code])
        seen[code]=id
        candidate[id]=code
    for id in labels:
        if not candidate.has(id) and not seen.has(id):
            candidate[id]=id
            seen[id]=id
    for id in labels:
        if candidate.has(id):continue
        for code in [KEY_F,KEY_G,KEY_R,KEY_J,KEY_B,KEY_U,KEY_I,KEY_O,KEY_P,KEY_L,KEY_N,KEY_Y,KEY_X,KEY_C,KEY_Z]+range(KEY_0,KEY_9+1)+labels.keys():
            if not seen.has(code):
                candidate[id]=code
                seen[code]=id
                break
    if candidate.size()==labels.size():bindings=candidate
    status="部分键位无效，已保留其余自定义按键" if repaired else ""
    for name in DEFAULTS:
        var value=cfg.get_value("settings",name,options[name])
        if typeof(value)==typeof(DEFAULTS[name]):options[name]=value
    options.quality=clampi(options.quality,0,3)
    options.fps=clampi(options.fps,0,LIMIT.size()-1)
    options.sensitivity=clampi(options.sensitivity,20,240)
    options.volume=clampi(options.volume,0,100)
    for name in options:apply(name)
    return true

func save():
    if path=="":return
    var cfg:=ConfigFile.new()
    for id in bindings:cfg.set_value("controls",str(id),bindings[id])
    for name in options:cfg.set_value("settings",name,options[name])
    status="" if cfg.save(path)==OK else "保存失败，更改仅在本次运行有效"

func apply(name:String):
    match name:
        "quality":owner.weather.quality(options.quality)
        "fps":Engine.max_fps=LIMIT[options.fps]
        "volume":AudioServer.set_bus_volume_db(0,linear_to_db(maxf(.00001,options.volume*.01)))
        "fullscreen":
            if not OS.has_feature("android") and DisplayServer.get_name()!="headless":
                DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if options.fullscreen else DisplayServer.WINDOW_MODE_WINDOWED)
        "vsync":
            if not OS.has_feature("android") and DisplayServer.get_name()!="headless":
                DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED if options.vsync else DisplayServer.VSYNC_DISABLED)

func set_option(name:String,value):
    options[name]=value
    apply(name)
    save()

func valid(code:int)->bool:
    return code in [-1,-2,-3,-8,-9] or (code>0 and code!=KEY_ESCAPE and code!=KEY_UNKNOWN and OS.get_keycode_string(code)!="")

func remap(id:int,code:int):
    if not bindings.has(id) or not valid(code):return
    var old=bindings.find_key(code)
    if old!=null:bindings[old]=bindings[id]
    bindings[id]=code
    save()

func raw(event:InputEvent)->int:
    if event is InputEventKey:
        return event.physical_keycode if event.physical_keycode else event.keycode
    if event is InputEventMouseButton:return -event.button_index
    return 0

func action(event:InputEvent)->int:
    var code:=raw(event)
    if code==KEY_ESCAPE:return KEY_ESCAPE
    var found=bindings.find_key(code)
    return found if found!=null else 0

func down(id:int)->bool:
    if pressed.has(id):return true
    var k:int=bindings[id]
    return Input.is_mouse_button_pressed(-k) if k<0 else Input.is_physical_key_pressed(k)

func title(id:int)->String:
    var k:int=bindings.get(id,id)
    match k:
        -1:return "左键"
        -2:return "右键"
        -3:return "中键"
        -8:return "侧键 1"
        -9:return "侧键 2"
        KEY_SPACE:return "空格"
        KEY_SEMICOLON:return ";"
        KEY_BACKSLASH:return "\\"
        KEY_SLASH:return "/"
        KEY_COMMA:return ","
        KEY_PERIOD:return "."
    return OS.get_keycode_string(k)

