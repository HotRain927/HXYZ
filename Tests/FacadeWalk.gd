extends "NorthPass.gd"

var rays:=0

func check_panel(x:float, y:float, h:float, glazed:bool):
    var at:=Vector3(x,h,-y)
    for sign_dir in [-1.,1.]:
        var delta:Vector3=Vector3.FORWARD*.51*sign_dir
        var ray=PhysicsRayQueryParameters3D.create(at-delta,at+delta,1,[p.get_rid()])
        var hit=p.get_world_3d().direct_space_state.intersect_ray(ray)
        rays+=1
        if hit.is_empty()==glazed:
            print("FAIL panel at ",at," expected glass=",glazed)
            errors+=1

func run():
    var game=load("res://Tour.tscn").instantiate()
    root.add_child(game)
    p=game.get_node("Visitor")
    p.set_physics_process(false)
    await physics_frame
    await physics_frame
    for k in [-1.,1.]:
        for cy in [105.,209.]:
            for f in 4:
                var h:=2.1+4.*f
                for u in [53.2,54.65,57.45,59.12,61.36,63.74]:
                    check_panel(k*u,cy+12.75,h,true)
                for u in [67.7,69.,70.3]:
                    check_panel(k*u,cy+(12.75 if cy==209. else 7.87),h,cy==209. or f>1)
            for u in [67.7,69.,70.3]:
                var x:float=k*u
                p.position=Vector3(x,.12,-cy-10.85)
                await walk(x,cy+5.2,.07)
                await walk(x,cy+10.85,.07)
                if cy==105.:
                    p.position=Vector3(x,4.11,-cy-11.)
                    await walk(x,cy+5.3,4.07)
                    await walk(x,cy+11.,4.07)
    print("Facade rays=",rays," lobby trips=12 bridge trips=6 errors=",errors)
    quit(errors)

