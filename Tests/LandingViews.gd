extends "NorthPass.gd"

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
    for k in [-1.,1.]:
        var prefix="A" if k<0. else "B"
        for cy in [52.,105.]:
            var face:float=k if cy==52. else -k
            var tag="Landing_"+prefix+("_South" if cy==52. else "_North")
            var camera=Vector3(62.5*k,5.69,-cy-face*7.36)
            var aim=Vector3(k*62.5,5.36,-cy+face*.35)
            await capture(tag,camera,aim,76.)
            if cy==52.:
                var campus=game.get_node("Campus")
                var door=campus.closest_door(Vector3(59.17*k,4.15,-cy-face*5.4))
                campus.toggle(door)
                for i in 27:await physics_frame
                await capture(tag+"_Door",camera+Vector3.RIGHT*face*1.08,Vector3(59.72*k,5.54,-cy-face*3),70.)
            await capture(tag+"_Turn",Vector3(62.5*k,7.69,-cy+face*3.44),Vector3(62.5*k,7.6,-cy-face*3.6),74.)
    print("DONE errors=",errors)
    quit(errors)
