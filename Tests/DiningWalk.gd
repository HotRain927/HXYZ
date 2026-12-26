extends "NorthPass.gd"
func run():
    var game=load("res://Tour.tscn").instantiate()
    root.add_child(game)
    p=game.get_node("Visitor")
    p.set_physics_process(false)
    await physics_frame
    await physics_frame
    var trips=0
    for k in [-1.,1.]:
        for h in [.07,4.07]:
            for y in [283.82,285.72]:
                p.position=Vector3(35.35*k,h+.043,-y)
                await walk(129*k,y,h)
                await walk(35.35*k,y,h)
                trips+=1
            for u in [37.5,43.,78.,114.]:
                p.position=Vector3(u*k,h+.045,-284.69)
                await walk(k*u,300. if u==37.5 else 288.33,h)
                await walk(k*u,284.69,h)
                trips+=1
            for u in [33.,48.,73.,100.,123.]:
                var q=Vector3(k*u,h+1.38,-286.16)
                var ray=PhysicsRayQueryParameters3D.create(q,q+Vector3.FORWARD*(1.95 if u==33. else 1.13),1,[p.get_rid()])
                if p.get_world_3d().direct_space_state.intersect_ray(ray).is_empty():
                    print("FAIL pane ",q)
                    errors+=1
        p.position=Vector3(k*43.,.117,-163.)
        await walk(k*43.,196.,.07)
    print("Dining round trips=",trips," errors=",errors)
    quit(errors)
