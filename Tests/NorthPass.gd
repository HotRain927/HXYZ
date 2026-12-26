extends SceneTree
# Exercise the released scene, with the same player capsule used in play.
var p:CharacterBody3D
var errors:=0
var shots=OS.get_cmdline_user_args()
func _initialize():
    run.call_deferred()

func walk(x:float,y:float,h:float):
    var target:=Vector3(x,h,-y)
    var v:=(target-p.position)*Vector3(1,0,1)
    for i in ceili(v.length()*60./4.)+40:
        if (target-p.position).dot(v.normalized())<.04:break
        await physics_frame
        p.velocity=v.normalized()*4.+Vector3.DOWN*1.2
        p.move_and_slide()
    if p.position.distance_to(target)>.16 or not p.is_on_floor():
        print("FAIL walk ",p.position," expected ",target)
        errors+=1

func capture(label:String,pos:Vector3,target:Vector3,fov:float):
    if shots.is_empty():return
    p.global_position=pos-Vector3.UP*1.53
    var eye:Camera3D=p.get_node("Eye")
    eye.global_position=pos
    eye.look_at(target)
    eye.fov=fov
    for i in 15:await process_frame
    await RenderingServer.frame_post_draw
    var screen=root.get_texture().get_image()
    if screen.save_png(shots[0]+"/"+label+".png")!=OK:errors+=1
    print(label," draws=",Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))

func run():
    var game=load("res://Tour.tscn").instantiate()
    root.add_child(game)
    p=game.get_node("Visitor")
    p.set_physics_process(false)
    p.set_process_unhandled_input(false)
    p.get_node("HUD").visible=false
    p.set("third_person",false)
    p.get("avatar").visible=false
    p.get("contact").visible=false
    var weather=p.get("weather")
    weather.quality(2)
    weather.set_physics_process(false)
    weather.update_weather(20.)
    await physics_frame
    await physics_frame
    var model=game.get_node("Campus/Model")
    if model.find_children("WaterRoom_*","MeshInstance3D",false,false).size()!=32:errors+=1
    if not model.has_node("DiningRoad") or model.has_node("SchoolSeal"):errors+=1
    if shots.is_empty():
        var space=p.get_world_3d().direct_space_state
        var tested:=0
        for side in [-1,1]:
            for cy in [52,105,156,209]:
                for level in 4:
                    var point:=Vector3(135.75*side,1.62+level*4,-cy-6)
                    var ray=PhysicsRayQueryParameters3D.create(point+Vector3.BACK*6,point+Vector3.FORWARD*4,1,[p.get_rid()])
                    if not space.intersect_ray(ray).is_empty():
                        print("FAIL water/stair access ",point)
                        errors+=1
                    # Use the live capsule as well. The head-height ray misses
                    # thresholds, missing floors and low furniture.
                    var h:=.07+4.*level
                    var x:float=135.75*side
                    p.position=Vector3(x,h+.04,-cy-10)
                    await walk(x,cy-5,h)
                    await walk(x,cy+10,h)
                    tested+=1
        print("Water room to landing round trips ",tested)
        # On both walks, check the outside of the seating as well as the
        # centre line used in Routes.gd. Merge at the marked crossing.
        var centres=JSON.parse_string(FileAccess.get_file_as_string("res://grove_centres.json"))
        if centres.size()!=28:errors+=1
        for door in [78,114]:
            for offset in [-3.,3.]:
                p.position=Vector3(door+offset,.12,-229)
                await walk(door+offset,270,.07)
                await walk(door,273,.07)
                await walk(door,285,.07)
        print("Grove edge to entrance walks 4")
        for k in [-1,1]:
            p.position=Vector3(k*78,.12,-279)
            await walk(k*78,285,.07)
            for point in [[35.5,284.2,.07],[28.42,284.2,2.07],[28.42,286.49,2.07],[35.5,286.49,4.07],[37.5,285.,4.07],[37.5,298.5,4.07],[43.,298.5,4.07],[43.,278.,4.07],[43.,285.,4.07],[35.5,286.49,4.07],[28.42,286.49,2.07],[28.42,284.2,2.07],[35.5,284.2,.07]]:
                await walk(k*point[0],point[1],point[2])
            await walk(k*114,285,.07)
            await walk(k*114,279,.07)
    else:
        await capture("North",Vector3(315,132,-159),Vector3(189,0,-259),49.)
        await capture("Forecourt",Vector3(78,1.68,-245),Vector3(78,2.74,-284),64.)
        await capture("Entry",Vector3(88,1.62,-272),Vector3(77,3.94,-284),60.)
        await capture("Servery",Vector3(79,1.65,-300),Vector3(74,1.75,-306),63.)
        await capture("Lunch",Vector3(78,1.63,-286),Vector3(94,1.46,-299),63.)
        await capture("Upstairs",Vector3(44,5.7,-286),Vector3(61,5.35,-300),63.)
        await capture("Landing",Vector3(37.5,1.69,-284.7),Vector3(29.58,2.38,-285.4),67.)
        await capture("Stairs",Vector3(135.75,1.68,-57.9),Vector3(143.4,1.75,-62.5),69.)
        await capture("Water",Vector3(135.75,1.65,-57.1),Vector3(135.4,1.45,-51.2),65.)
        await capture("Grove",Vector3(113,31,-214),Vector3(87,1,-270),58.)
        await capture("Dorm",Vector3(214,1.68,-217),Vector3(240,7,-256),64.)
        await capture("Field",Vector3(321,3,-166),Vector3(229,16,-296),62.)
        await capture("Court",Vector3(105,1.67,-85),Vector3(102,7,-64),61.)
        weather.select(3)
        weather.update_weather(20.)
        await capture("Cloud",Vector3(321,3,-166),Vector3(229,32,-296),62.)
        weather.cycle.select(3)
        weather.update_weather(20.)
        await capture("Late",Vector3(78,1.63,-286),Vector3(94,1.46,-299),63.)
    print("DONE errors=",errors)
    quit(errors)
