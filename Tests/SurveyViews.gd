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
    await capture("Gate",Vector3(-8,1.74,11),Vector3(-13,4.45,0),54.)
    await capture("West",Vector3(-548,2,-307),Vector3(-525,3,-307),48.)
    await capture("WestRoad",Vector3(-522,2,-307),Vector3(-481,3,-307),56.)
    await capture("WestDorms",Vector3(-355,11,-304),Vector3(-332,11,-340),43.)
    await capture("Residence",Vector3(-329.5,1.65,-318),Vector3(-329.5,3,-333),58.)
    await capture("Lobby",Vector3(-329.5,1.65,-332),Vector3(-330,1.6,-340),72.)
    await capture("Hall",Vector3(-324,1.65,-340),Vector3(-340,1.55,-340),68.)
    await capture("Bedroom",Vector3(-332,1.65,-341.85),Vector3(-332,1.5,-347.8),78.)
    await capture("BedroomDoor",Vector3(-332,1.65,-347),Vector3(-332,1.55,-341),75.)
    await capture("East",Vector3(40.6,3.9,-78.5),Vector3(50,8.2,-78.5),69.)
    await capture("NorthEast",Vector3(37,2,-182.5),Vector3(49,6.7,-182.5),72.)
    await capture("SouthWest",Vector3(-41,2,-78.5),Vector3(-49,4.4,-78.5),65.)
    await capture("NorthWest",Vector3(-37,2,-182.5),Vector3(-49,6.7,-182.5),72.)
    await capture("Forum",Vector3(3,3,-132),Vector3(0,9,-173),50.)
    await capture("Fountain",Vector3(-108.8,1.87,-248),Vector3(-96,1.84,-249),49.)
    await capture("Bridge",Vector3(-103,3.8,-236),Vector3(-96,1.54,-248),52.)
    await capture("Number",Vector3(41,1.65,-78.5),Vector3(49,3.2,-78.5),55.)
    await capture("Front",Vector3(67,1.7,-32),Vector3(69,3.2,-44),49.)
    weather.cycle.select(3)
    weather.update_weather(20.)
    await capture("GalleryNight",Vector3(43,1.67,-217.5),Vector3(43,1.08,-238),63.)
    await capture("ResidenceNight",Vector3(-329.5,1.65,-325),Vector3(-329.5,1.92,-336),59.)
    print("DONE errors=",errors)
    quit(errors)
