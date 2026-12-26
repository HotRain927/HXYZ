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
    await capture("NorthWing",Vector3(73.,10.4,-237.),Vector3(68.,8.,-221.),49.)
    await capture("WestWing",Vector3(-75.,8.8,-134.),Vector3(-65.,7.4,-113.),48.)
    await capture("Courtyard",Vector3(81.,10.4,-83.),Vector3(66.,8.,-60.),48.)
    await capture("BridgeWing",Vector3(81.,13.5,-134.),Vector3(65.,7.,-148.),58.)
    await capture("Lobby",Vector3(68.94,1.67,-225.76),Vector3(68.94,2.38,-216.57),62.)
    await capture("InsideWindow",Vector3(67.7,9.64,-217.8),Vector3(69.3,9.85,-222.8),67.)
    await capture("ReadingBay",Vector3(56.81,5.7,-218.62),Vector3(56.02,5.96,-222.),65.)
    await capture("BridgeEntry",Vector3(69.,5.71,-119.8),Vector3(69.,5.91,-111.),65.)
    await capture("Gable",Vector3(60.,10.5,-233.),Vector3(62.,8.,-221.),61.)
    await capture("D_Aerial",Vector3(192,86,-196),Vector3(100,0,-182),47.)
    await capture("D_Grooves",Vector3(115,45,-260),Vector3(100,7,-218),58.)
    await capture("D_Return",Vector3(81.2,8.8,-232),Vector3(71.2,7.5,-218),61.)
    await capture("D_OuterHall",Vector3(90.,9.65,-219.25),Vector3(112.,9.31,-220.12),72.)
    await capture("D_InnerHall",Vector3(89.,9.65,-215.25),Vector3(101.,9.58,-215.07),70.)
    for wing in [["A",-1,52],["B",1,52],["C",-1,156],["D",1,156]]:
        await capture(wing[0]+"_Wing",Vector3(106*wing[1],105,-wing[2]-29),Vector3(101*wing[1],0,-wing[2]-27),56.)
        await capture(wing[0]+"_North",Vector3(112*wing[1],37,-wing[2]-104),Vector3(100*wing[1],8,-wing[2]-63),63.)
        await capture(wing[0]+"_Court",Vector3(123*wing[1],12,-wing[2]-42),Vector3(104*wing[1],8,-wing[2]-11),71.)
    print("DONE errors=",errors)
    quit(errors)
