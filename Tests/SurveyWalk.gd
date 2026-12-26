extends "Routes.gd"

func run():
    var game=load("res://Tour.tscn").instantiate()
    root.add_child(game)
    p=game.get_node("Visitor")
    p.set_physics_process(false)
    await physics_frame
    await physics_frame
    await course("west",[[-548,307],[-508,307]])
    await course("residence",[[-329.5,307],[-329.5,340],[-332,340],[-332,345]])
    await course("north-west",[[-332,340],[-338.66,340],[-338.66,345]])
    await course("north-east",[[-332,340],[-325.34,340],[-325.34,345]])
    await course("south-west",[[-332,340],[-338.66,340],[-338.66,335]])
    await course("south",[[6,-12],[6,9]])
    p.global_position=Vector3(-102.,.125,-249.)
    for i in 305:
        await physics_frame
        p.drive(1./60.,Vector3.RIGHT,true)
        if i>25 and not p.swimming:
            print("FAIL fountain swim ",p.global_position)
            errors+=1
            break
    print("Cross fountain ",p.global_position)
    if p.global_position.x< -91.:errors+=1
    print("DONE legs=",total," errors=",errors)
    quit(errors)
