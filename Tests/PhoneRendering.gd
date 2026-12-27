extends SceneTree
# Run with -- --phone-profile. No input capture or changes to user settings.
var checks:=0
var errors:=0

func check(ok:bool, label:String):
    checks+=1
    if not ok:
        push_error(label)
        errors+=1

func _initialize():
    run.call_deferred()

func run():
    var game=load("res://Tour.tscn").instantiate()
    var p=game.get_node("Visitor")
    p.set_meta("click_to_play",true)
    root.add_child(game)
    p.set_physics_process(false)
    var phone=p.weather.phone
    if not phone:
        push_error("Use -- --phone-profile")
        quit(1)
        return
    check(p.keys.options.quality==2 and Engine.max_fps==60,"mobile defaults")
    var env=p.weather.env
    var campus=p.campus
    for level in 4:
        p.keys.options.quality=level
        p.keys.apply("quality")
        check(phone.floor_scale>0 and phone.floor_scale<=phone.ceiling and phone.ceiling<=1.,"scale bounds")
        p.weather.cycle.update(3.,float(level)/3.,true)
        check(phone.sun.shadow_enabled and phone.sun.shadow_bias>=.09 and phone.sun.shadow_normal_bias>=1.,"plaza shadow bias")
        check(is_zero_approx(phone.sun.light_angular_distance),"stable sun filter")
        check(root.msaa_3d==Viewport.MSAA_DISABLED and root.screen_space_aa==Viewport.SCREEN_SPACE_AA_FXAA,"single sample with FXAA")
        env.background_mode=Environment.BG_COLOR
        root.focus_entered.emit()
        check(env.background_mode==Environment.BG_SKY,"sky after focus")
        var mat=env.sky.sky_material
        check(mat.shader==load("res://atmosphere.gdshader"),"desktop sky shader")
        for key in ["clouds","nimbus","field"]:
            check(mat.get_shader_parameter(key)!=null,key)
    check(not phone.batches.is_empty(),"distance batches")
    for pos in [Vector3(-5,2,8),Vector3(-80,2,-52),Vector3(95,42,-125)]:
        p.eye.global_position=pos
        phone.update_clusters()
        for group in phone.batches:
            for instance in group[3]:
                check(instance.visible!=group[2].visible,"exactly one distance representation")
    for door in campus.doors:
        for offset in [Vector3(2.15,1,0),Vector3(-2.15,1,0),Vector3(0,1,2.15),Vector3(0,1,-2.15)]:
            var at=door.to_global(Vector3(.61,1,0))+offset-Vector3.UP
            var fast=campus.closest_door(at)
            var cells=campus.door_cells
            campus.door_cells={}
            var reference=campus.closest_door(at)
            campus.door_cells=cells
            check(fast==reference,"door lookup")
    print("PhoneRendering checks=",checks," errors=",errors)
    game.queue_free()
    await process_frame
    quit(errors)
