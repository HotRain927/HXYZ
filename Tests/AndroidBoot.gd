extends SceneTree
# --headless --script ../Tests/AndroidBoot.gd -- --phone-profile --touch-preview
func _initialize():
    run.call_deferred()

func run():
    if not OS.get_cmdline_user_args().has("--phone-profile"):
        push_error("Use -- --phone-profile --touch-preview")
        quit(1)
        return
    var first=ProjectSettings.get_setting("application/run/main_scene")
    var boot=load(first).instantiate()
    root.add_child(boot)
    current_scene=boot
    await process_frame
    if not boot.get("meter") or not boot.get("status") or boot.has_node("Campus"):
        push_error("Expected the standalone loading screen")
        quit(1)
        return
    while current_scene==boot:
        if Time.get_ticks_msec()>120000 or boot.retry.visible:
            push_error("Campus startup failed at "+boot.status.text)
            quit(1)
            return
        await process_frame
    for i in 4:await process_frame
    var visitor=current_scene.get_node("Visitor")
    var ok=visitor.touch!=null and visitor.weather.phone!=null and visitor.campus.shape_count>20000
    ok=ok and visitor.weather.env.background_mode==Environment.BG_SKY
    ok=ok and visitor.shoes.banks.size()==36 and visitor.eye.is_current()
    for bank in visitor.shoes.banks.values():
        if bank.has(null):ok=false
    print("AndroidBoot passed=",ok," elapsed_ms=",Time.get_ticks_msec())
    quit(0 if ok else 1)
