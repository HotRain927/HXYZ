extends "Routes.gd"
# Roadside lanes in both directions and west park forks missed by centreline tests.
func run():
    var scene=load("res://Tour.tscn").instantiate()
    p=scene.get_node("Visitor")
    p.set_meta("click_to_play",true)
    root.add_child(scene)
    p.set_physics_process(false)
    await physics_frame
    await physics_frame
    for side in [-1,1]:
        for y in [29.,31.,32.,33.5]:
            await course("gate "+str(side),[[43*side,y],[61*side,y]])
        var axis:=240. if side>0 else 238.
        for y in [axis-1.,axis,axis+1.]:
            await course("garden link "+str(side),[[17*side,y],[32*side,y]])
    await course("gym sidewalk",[[-257,47],[-265,56],[-274,66]])
    for y in [67.,69.,71.]:
        await course("west track",[[-385,y],[-359,y]])
    for y in [229.,232.,234.]:
        await course("east courts",[[366,y],[388,y]])
    await course("west gate path",[[-433,307],[-433,294],[-432,250],[-430,200],[-417,163],[-412,130]])
    await course("west gate fork",[[-433,294],[-459,284],[-474,260]])
    await course("woodland fork",[[-412,130],[-443,155],[-476,167],[-492,194],[-492,231],[-474,260],[-435,270]])
    await course("park east edge",[[-430,200],[-422,173],[-417,163]])
    await course("orchard path",[[-455,264.872],[-448,266.667],[-441,268.462]])
    print("OuterRoad legs=",total," errors=",errors)
    quit(1 if errors else 0)
