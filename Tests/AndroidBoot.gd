extends SceneTree
# --headless --rendering-method mobile --script ../Tests/AndroidBoot.gd -- --phone-profile --touch-preview
func _initialize():
    run.call_deferred()

func run():
    if not OS.get_cmdline_user_args().has("--phone-profile"):
        push_error("Use -- --phone-profile --touch-preview")
        quit(1)
        return
    var first=ProjectSettings.get_setting("application/run/main_scene")
    var boot=load(first).instantiate()
    var initial_disabled=root.disable_3d
    root.add_child(boot)
    current_scene=boot
    await process_frame
    if not boot.get("meter") or not boot.get("status") or boot.has_node("Campus"):
        push_error("Expected the standalone loading screen")
        quit(1)
        return
    var stages:={}
    while current_scene==boot:
        stages[int(boot.meter.value)]=true
        if Time.get_ticks_msec()>120000 or boot.retry.visible:
            push_error("Campus startup failed at "+boot.status.text)
            quit(1)
            return
        await process_frame
    for i in 4:await process_frame
    var visitor=current_scene.get_node("Visitor")
    var ok=visitor.touch!=null and visitor.weather.phone!=null and visitor.campus.shape_count>20000
    ok=ok and visitor.weather.env.background_mode==Environment.BG_SKY
    var env=visitor.weather.env
    var mobile=RenderingServer.get_current_rendering_method()=="mobile"
    ok=ok and ProjectSettings.get_setting("rendering/renderer/rendering_method.android")=="mobile"
    ok=ok and ProjectSettings.get_setting("rendering/renderer/rendering_method.mobile")=="mobile"
    ok=ok and ProjectSettings.get_setting("rendering/rendering_device/driver.android")=="vulkan"
    ok=ok and visitor.eye.environment==null and env.sky!=null
    ok=ok and env.sky.sky_material.shader==load("res://atmosphere.gdshader")
    for key in ["clouds","nimbus","field"]:
        ok=ok and env.sky.sky_material.get_shader_parameter(key)!=null
    if mobile:
        ok=ok and stages.has(94) and not env.ssil_enabled and not env.ssr_enabled and not env.ssao_enabled
        ok=ok and is_equal_approx(root.scaling_3d_scale,visitor.weather.phone.ceiling)
        var room=visitor.campus.get_node("Model/Room_A_S101")
        var contact=false
        for i in room.mesh.get_surface_count():
            var mat=room.get_active_material(i)
            if mat is ShaderMaterial and mat.resource_name=="Plaster":
                contact=mat.get_shader_parameter("room_plaster")==true
        ok=ok and contact
    elif RenderingServer.get_current_rendering_method()=="forward_plus":
        ok=ok and env.ssil_enabled and env.ssr_enabled and env.ssao_enabled
    print("Startup renderer=",RenderingServer.get_current_rendering_method()," sky=",env.sky.sky_material.get_shader_parameter("clouds").get_width()," AA=",root.msaa_3d," scale=",root.scaling_3d_scale)
    ok=ok and visitor.shoes.banks.size()==36 and visitor.eye.is_current()
    for bank in visitor.shoes.banks.values():
        if bank.has(null):ok=false
    ok=ok and visitor.eye.cull_mask!=0 and root.disable_3d==initial_disabled
    var plants=visitor.weather.hedges
    ok=ok and plants.beds==330 and plants.crowns==8254 and plants.detail_tiles.size()==93
    ok=ok and visitor.weather.lookup.get_size()==Vector2i(4096,2048)
    ok=ok and visitor.weather.basins.mask.get_size()==Vector2i(2048,1024)
    ok=ok and visitor.weather.lawn.cells.get_size()==Vector2i(256,128)
    for n in [78,79,80,81,82,83,85,86,87,88,89,90,91,92,93,95,98]:
        if not stages.has(n):ok=false
    ok=ok and visitor.campus.get_node("Sun").shadow_enabled and is_equal_approx(visitor.eye.far,1450.)
    ok=ok and visitor.can_process() and visitor.touch.can_process()
    var origin=visitor.global_position
    visitor.touch.layout()
    var press=InputEventScreenTouch.new()
    press.index=1
    press.position=visitor.touch.base
    press.pressed=true
    root.push_input(press,true)
    var drag=InputEventScreenDrag.new()
    drag.index=1
    drag.relative=Vector2.UP*120.
    drag.position=press.position+drag.relative
    root.push_input(drag,true)
    for i in 24:await physics_frame
    press.pressed=false
    root.push_input(press,true)
    var walked=visitor.global_position.distance_to(origin)
    ok=ok and walked>.5 and visitor.is_on_floor()
    print("Boot stages=",stages.keys()," walked=",walked)
    print("AndroidBoot passed=",ok," elapsed_ms=",Time.get_ticks_msec())
    quit(0 if ok else 1)
