extends SceneTree
var errors:=0
var checks:=0
func verify(ok:bool,label:String):
    checks+=1
    if not ok:
        errors+=1
        if errors<16:print("FAIL ",label)

func press(panel,code:int):
    var e:=InputEventKey.new()
    e.pressed=true
    e.keycode=code
    e.physical_keycode=code
    panel._input(e)

func _initialize():run.call_deferred()
func run():
    var game=load("res://Tour.tscn").instantiate()
    var p=game.get_node("Visitor")
    p.set_meta("click_to_play",true)
    root.add_child(game)
    var w=p.weather
    var s=w.seasons
    var panel=p.panels
    p.set_physics_process(false)
    w.set_physics_process(false)
    await physics_frame
    await physics_frame
    verify(s.selected==1 and s.weights==Vector4(0,1,0,0) and not w.raining,"dry summer")
    verify(s.scatter.multimesh.instance_count>100 and not s.scatter.visible,"localized scatter")
    print("Windfall ",s.scatter.multimesh.instance_count," materials ",w.foliage.size())
    panel.present(2)
    await process_frame
    await process_frame
    for i in 4:
        var present:=false
        for z in panel.zones:
            if z[1]=="season"+str(i) and z[0].has_point(Vector2(74+101*i,533)):present=true
        verify(present,"season hit zone "+str(i))
    press(panel,KEY_PAGEDOWN)
    verify(s.selected==2,"panel autumn")
    w.update_weather(1.2)
    var between:Vector4=s.weights
    verify(between.z>0. and between.y>0.,"season fade")
    press(panel,KEY_PAGEUP)
    verify(s.selected==1 and s.weights==between,"reverse without jump")
    w.update_weather(5.)
    panel.hit("season3")
    w.update_weather(4.)
    verify(panel.sky_label(3)=="小雪" and panel.sky_label(4)=="大雪","snow labels")
    press(panel,KEY_K)
    for j in 140:w.update_weather(.05)
    verify(w.drops.visible and s.snow>.1 and s.snow<.7,"snow accumulation")
    verify(w.saturation==0. and w.window_film==0. and w.liquid==0. and not w.rain_audio.playing,"silent dry flakes")
    var before:float=s.snow
    press(panel,KEY_K)
    w.update_weather(2.)
    verify(not w.drops.visible and s.snow>0. and s.snow<before,"residual snow")
    panel.hit("sky4")
    w.update_weather(19.)
    panel.hit("season0")
    for j in 80:w.update_weather(.05)
    verify(w.rain_audio.playing and w.liquid>.999 and s.snow<.001 and panel.sky_label(4)=="大雨","spring thaw and rain")
    var combinations:=0
    for i in 4:
        var current:int=w.preset
        var previous:int=w.cycle.selected
        panel.hit("season"+str(i))
        w.update_weather(5.)
        verify(current==w.preset and previous==w.cycle.selected,"independent controls")
        verify(s.weights==s.STOPS[i] and w.cycle.season==s.weights,"season target")
        verify(s.scatter.visible==(i in [0,2]),"spring or fall only")
        for m in w.foliage+w.finishes:
            verify(m.get_shader_parameter("season")==s.weights,"plant or road "+str(m.resource_name))
        var rgb=s.profiles[i].absorption
        var absorption:=Vector3(rgb[0],rgb[1],rgb[2])
        verify(w.water.get_shader_parameter("absorption")==absorption and w.basins.bed.get_shader_parameter("absorption")==absorption,"water/bed profile")
        for j in 4:
            panel.hit("time"+str(j))
            for k in 5:
                panel.hit("sky"+str(k))
                w.update_weather(18.)
                combinations+=1
                verify(w.cycle.blend==w.cycle.STOPS[j] and w.preset==k and s.selected==i,"mixed controls")
                verify(w.drops.visible==(k>=3) and is_equal_approx(w.strength,w.RAIN[k]),"precipitation")
                verify(is_equal_approx(w.streaks.get_shader_parameter("snow"),float(i==3)),"flake mix")
                verify(is_equal_approx(w.water.get_shader_parameter("rain"),0. if i==3 else w.RAIN[k]),"water rings")
                verify(is_equal_approx(w.basins.bed.get_shader_parameter("daylight"),0.)==(j==3 or k==4),"caustic attenuation")
                verify(w.rain_audio.playing==(i!=3 and k>=3),"liquid audio")
    verify(s.snow==1. and w.finishes[0].get_shader_parameter("snow_cover")==1.,"ground cover")
    verify(not w.exposed(Vector3(-77.69,.13,-50.)) and w.exposed(Vector3(4.,.13,-66.)),"roof mask")
    verify(w.swimmable(Vector3(-97.,.1,-241.)) and not w.swimmable(Vector3(-97.,.1,-237.)),"winter pond and deck")
    p.dive_depth=1.2
    p.eye.global_position=Vector3(-97.,-1.,-241.)
    w.update_weather(.05)
    verify(not w.drops.visible and w.underwater>.99,"snow hidden underwater")
    panel.close(false)
    verify(Input.mouse_mode!=Input.MOUSE_MODE_CAPTURED,"no pointer capture")
    print("Season combinations=",combinations," checks=",checks," errors=",errors)
    quit(errors)
