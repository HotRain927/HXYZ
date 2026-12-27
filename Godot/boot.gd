extends CanvasLayer

# Keep the first scene free of references to the campus or its scripts.
const TOUR="res://Tour.tscn"
const MODEL="res://Huaxian.glb"
var status:Label
var meter:ProgressBar
var retry:Button
var start_ms:=0
var cache:Array[Resource]=[]
var worker:=-1
var busy:=false
var font:=SystemFont.new()

func _ready():
    if not OS.has_feature("android") and not OS.get_cmdline_user_args().has("--phone-profile"):
        get_tree().change_scene_to_file.call_deferred(TOUR)
        return
    font.font_names=PackedStringArray(["Noto Sans CJK SC","Droid Sans Fallback","Microsoft YaHei UI"])
    var bg=ColorRect.new()
    bg.color=Color("102f43")
    add_child(bg)
    bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    var center=CenterContainer.new()
    add_child(center)
    center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    var stack=VBoxContainer.new()
    stack.add_theme_constant_override("separation",16)
    center.add_child(stack)
    var icon=TextureRect.new()
    icon.texture=load("res://campus.svg")
    icon.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
    icon.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
    icon.custom_minimum_size=Vector2(0,112)
    stack.add_child(icon)
    caption(stack,"滑县一中",40,Color("fff4db"))
    var renderer=RenderingServer.get_current_rendering_method()
    print("CampusBoot renderer ",renderer)
    meter=ProgressBar.new()
    meter.custom_minimum_size=Vector2(400,7)
    meter.show_percentage=false
    for part in ["background","fill"]:
        var style=StyleBoxFlat.new()
        style.bg_color=Color("284c60") if part=="background" else Color("7ee2ce")
        style.set_corner_radius_all(4)
        meter.add_theme_stylebox_override(part,style)
    stack.add_child(meter)
    status=caption(stack,"正在启动校园漫游",20,Color("c8e3ea"))
    retry=Button.new()
    retry.text="重新加载"
    retry.add_theme_font_override("font",font)
    retry.custom_minimum_size.y=55
    retry.hide()
    retry.pressed.connect(begin)
    stack.add_child(retry)
    begin.call_deferred()

func caption(parent:Control,words:String,size:int,tint:Color)->Label:
    var label=Label.new()
    label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
    label.add_theme_font_override("font",font)
    label.add_theme_font_size_override("font_size",size)
    label.add_theme_color_override("font_color",tint)
    label.text=words
    parent.add_child(label)
    return label

func stage(words:String,value:float):
    meter.value=value
    status.text=words
    print("CampusBoot ",Time.get_ticks_msec()," ",words)

# Keep the loading UI responsive even while the 3D viewport is suspended.
# Submit the status before the next expensive render-thread operation.
func checkpoint(text:String,percent:int):
    stage(text,percent)
    await get_tree().process_frame
    if DisplayServer.get_name()!="headless":
        await get_tree().process_frame

func begin():
    if busy:return
    busy=true
    start_ms=Time.get_ticks_msec()
    retry.hide()
    stage("正在读取校园模型",2)
    # Give Android a real first frame before parsing the large imported scene.
    await get_tree().process_frame
    await get_tree().process_frame
    worker=WorkerThreadPool.add_task(warm_assets)
    if not await fetch(MODEL,2,53):
        fail("校园模型")
        return
    stage("正在加载场景和材质",54)
    if not await fetch(TOUR,54,75):
        fail("校园场景")
        return
    var packed=cache.back() as PackedScene
    stage("正在准备光照和声音",76)
    while not WorkerThreadPool.is_task_completed(worker):
        await get_tree().process_frame
    finish_worker()
    if not packed:
        fail("校园场景")
        return
    if not prepared or not prepared.has_meta("hedges") or not prepared.has_meta("ground_lookup") or not prepared.has_meta("shore") or not prepared.has_meta("lawn_cells"):
        fail("校园地形数据")
        return
    stage("正在布置校园",77)
    await get_tree().process_frame
    var game=packed.instantiate()
    if not game:
        fail("场景初始化")
        return
    var tree=get_tree()
    var player=game.get_node("Visitor")
    var sun=game.get_node("Campus/Sun")
    var shadows=sun.shadow_enabled
    var camera=player.get_node("Eye")
    var distance=camera.far
    # Do not attach the camera when adding the campus. This lets the
    # collision and lightmap work complete before starting a GPU frame.
    player.owner=null
    game.remove_child(player)
    game.process_mode=Node.PROCESS_MODE_DISABLED
    sun.shadow_enabled=false
    camera.far=56.
    # Attaching the camera must not start drawing an incomplete 3D world.
    var viewport=tree.root
    var was_disabled=viewport.disable_3d
    viewport.disable_3d=true
    await checkpoint("布置教学楼和道路",78)
    tree.root.add_child(game)
    await checkpoint("加载人物骨骼",79)
    player.set_meta("staged_start",true)
    game.add_child(player)
    player.owner=game
    await checkpoint("准备人物和动作",80)
    await player.prepare_player(checkpoint,prepared)
    prepared=null
    cache.clear()
    warmed.clear()
    if not is_instance_valid(player.get("touch")) or not is_instance_valid(player.get("weather")):
        viewport.disable_3d=was_disabled
        game.queue_free()
        fail("人物和触控")
        return
    # Limit the first draw to the south entrance. Do not run gameplay
    # until the selected quality and original view distance are restored.
    # The first render target is hidden under the loader. Start at the
    # selected profile's lower bound, with no reflection or post processing.
    var mobile=RenderingServer.get_current_rendering_method()=="mobile"
    var original_env=camera.environment
    if mobile:
        await checkpoint("初始化移动渲染",91)
        var clear=Environment.new()
        clear.background_mode=Environment.BG_COLOR
        clear.ambient_light_source=Environment.AMBIENT_SOURCE_DISABLED
        clear.reflected_light_source=Environment.REFLECTION_SOURCE_DISABLED
        camera.environment=clear
        viewport.scaling_3d_scale=player.weather.phone.floor_scale
    else:
        await checkpoint("绘制天空",91)
    var layers=camera.cull_mask
    camera.cull_mask=0
    viewport.disable_3d=was_disabled
    await tree.process_frame
    if mobile:
        await checkpoint("加载云层和天光",92)
        camera.environment=original_env
        await tree.process_frame
    await checkpoint("绘制人物",93 if mobile else 92)
    camera.cull_mask=layers & 2
    await tree.process_frame
    await checkpoint("绘制南门",94 if mobile else 93)
    if mobile:
        # Re-evaluate the window size in case orientation changed during boot.
        player.weather.phone.resize()
    camera.cull_mask=layers
    await tree.process_frame
    await checkpoint("绘制校园远景",95)
    camera.far=distance
    await tree.process_frame
    await checkpoint("准备阳光和阴影",98)
    sun.shadow_enabled=shadows
    if mobile and DisplayServer.get_name()!="headless":
        # process_frame precedes drawing. Keep the loader up until the
        # final-size viewport with both shadow cascades has actually drawn.
        await RenderingServer.frame_post_draw
        await tree.process_frame
        await RenderingServer.frame_post_draw
    await tree.process_frame
    game.process_mode=Node.PROCESS_MODE_INHERIT
    tree.current_scene=game
    print("CampusBoot playable ",Time.get_ticks_msec()," elapsed ",Time.get_ticks_msec()-start_ms)
    queue_free()

func fetch(path:String,low:float,high:float)->bool:
    if ResourceLoader.load_threaded_request(path)!=OK:return false
    var progress=[]
    var caption_text=status.text
    while true:
        var state=ResourceLoader.load_threaded_get_status(path,progress)
        if state==ResourceLoader.THREAD_LOAD_LOADED:
            var asset=ResourceLoader.load_threaded_get(path)
            if not asset:return false
            cache.append(asset)
            return true
        if state!=ResourceLoader.THREAD_LOAD_IN_PROGRESS:
            if state==ResourceLoader.THREAD_LOAD_FAILED:ResourceLoader.load_threaded_get(path)
            return false
        if progress.size()>0:meter.value=lerpf(low,high,clampf(progress[0],0.,1.))
        var seconds=int((Time.get_ticks_msec()-start_ms)/1000.)
        status.text=caption_text+"  ·  "+str(seconds)+" s"
        await get_tree().process_frame
    return false

# Keep strong references until the normal setup code has taken ownership.
# These resources are otherwise opened synchronously in _ready().
var warmed:Array[Resource]=[]
var prepared:Resource
func warm_assets():
    prepared=load("res://mobile_start.res")
    warmed.append(load("res://mobile_pond.res"))
    for folder in ["res://sfx/shoes/","res://sfx/","res://Baked/"]:
        for file in ResourceLoader.list_directory(folder):
            if file.ends_with(".wav") or file.ends_with(".res") or file.ends_with(".lmbake") or file.ends_with("_NR.png") or file.ends_with("_Color.png"):
                var asset=ResourceLoader.load(folder+file)
                if asset:warmed.append(asset)

func finish_worker():
    if worker!=-1:
        WorkerThreadPool.wait_for_task_completion(worker)
        worker=-1

func _exit_tree():
    finish_worker()

func fail(part:String):
    stage(part+"加载失败，请重试",0)
    finish_worker()
    cache.clear()
    warmed.clear()
    busy=false
    retry.show()

func _input(event:InputEvent):
    if not busy and retry and retry.visible and event is InputEventScreenTouch and event.pressed:
        if retry.get_global_rect().has_point(event.position):
            get_viewport().set_input_as_handled()
            begin()
