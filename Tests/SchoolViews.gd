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
    await capture("Stair",Vector3(136.85,1.64,-215.05),Vector3(141.9,1.79,-219.65),58.)
    await capture("Step",Vector3(137.47,1.57,-221.37),Vector3(146.3,1.85,-221.2),62.)
    await capture("Turn",Vector3(147.44,3.69,-221.38),Vector3(140.44,1.61,-221.16),68.)
    await capture("Corridor",Vector3(144.4,1.65,-215.07),Vector3(136,1.51,-215.93),64.)
    await capture("West",Vector3(-136.85,1.64,-215.05),Vector3(-141.9,1.79,-219.65),58.)
    await capture("Meeting",Vector3(135.31,1.68,-58.36),Vector3(138.99,1.65,-65.91),62.)
    await capture("DoorInside",Vector3(136.31,1.60,-69.52),Vector3(136.25,1.65,-64),67.)
    await capture("Divider",Vector3(137.84,1.59,-64.99),Vector3(141.85,1.41,-62.32),69.)
    await capture("Field",Vector3(194,11,-98),Vector3(148,8,-101),36.)
    await capture("FieldWide",Vector3(287,35,-127),Vector3(141,7,-131),43.)
    await capture("South",Vector3(103,22,50),Vector3(100,8,-46),36.)
    await capture("Plaza",Vector3(4.6,4,-77.8),Vector3(51,8,-78.5),49.)
    await capture("Fins",Vector3(26,1.7,-93),Vector3(52,8,-100),52.)
    await capture("Gallery",Vector3(92,2,-186),Vector3(111,7,-167),60.)
    print("DONE errors=",errors)
    quit(errors)
