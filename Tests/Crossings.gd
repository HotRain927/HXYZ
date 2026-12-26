extends "Routes.gd"
func run():
    var game=load("res://Tour.tscn").instantiate()
    p=game.get_node("Visitor")
    p.set_meta("click_to_play",true)
    root.add_child(game)
    p.set_physics_process(false)
    await physics_frame
    await physics_frame
    for d in [-2.,0.,2.]:
        await course("North transverse "+str(d),[[-166.,367.+d],[0.,367.+d],[166.,367.+d]])
    for d in [-1.,0.,1.]:
        await course("West bridge to bank "+str(d),[[-81.,229.+d],[-43.,229.+d]])
        await course("East dorm bend "+str(d),[[150.,271.+d],[174.2+d,271.+d],[174.2+d,278.+d],[191.,278.+d]])
    print("Crossings legs=",total," errors=",errors)
    quit(errors)
