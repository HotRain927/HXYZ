extends "NorthPass.gd"

func run():
    var game=load("res://Tour.tscn").instantiate()
    root.add_child(game)
    p=game.get_node("Visitor")
    p.set_physics_process(false)
    var campus=game.get_node("Campus")
    await physics_frame
    await physics_frame
    var space=p.get_world_3d().direct_space_state
    for k in [-1.,1.]:
        for cy in [52.,105.,156.,209.]:
            var y=cy+6.
            p.position=Vector3(147.11*k,.12,-y)
            var door=campus.closest_door(p.position+Vector3.UP)
            if not door or not str(door.name).begins_with("ExitGlass_"):
                print("FAIL door ",p.position)
                errors+=1
                continue
            for step in 3:
                var state:=step==1
                for h in [1.36,5.36,9.36,13.36]:
                    for offset in [-.63,.63]:
                        var a=Vector3(147.6*k,h,-y+offset)
                        var ray=PhysicsRayQueryParameters3D.create(a,a+Vector3.RIGHT*1.8*k,1,[p.get_rid()])
                        if space.intersect_ray(ray).is_empty()!=(state and h<4.):
                            print("FAIL exit ",a," open=",state)
                            errors+=1
                if state:
                    await walk(151.1*k,y,.07)
                    await walk(147.11*k,y,.07)
                if step<2:
                    campus.toggle(door)
                    for frame in 28:await physics_frame
        for h in [.07,4.07]:
            # North stair end opens onto the avenue and its overhead walkway.
            for lane in [-.83,0.,.83]:
                var y:float=214.75+lane
                p.position=Vector3(74*k,h+.051,-y)
                await walk(k*43.,y,h)
                await walk(k*43.,227.,h)
                await walk(k*43.,y,h)
                await walk(k*74.,y,h)
            for floor_y in [1.52,5.52,9.52,13.52]:
                var origin:=Vector3(53.4*k,floor_y,-214.75)
                var r=PhysicsRayQueryParameters3D.create(origin,origin-Vector3.RIGHT*3.4*k,1,[p.get_rid()])
                if space.intersect_ray(r).is_empty()!=(floor_y<8.):errors+=1
            if h<1.:
                p.position=Vector3(69*k,.115,-182.5)
                await walk(k*69.,185.35,h)
                await walk(k*53.6,185.35,h)
                await walk(k*53.6,182.5,h)
                await walk(k*33.,182.5,h)
                # Both ground-floor faces are closed across the entire former tunnel.
                for dy in [-2.75,-1.5,0.,1.5,2.75]:
                    for level in [.55,1.65,3.42]:
                        var face:=Vector3(k*33.,level,-182.5+dy)
                        var hit=space.intersect_ray(PhysicsRayQueryParameters3D.create(face,face-Vector3.RIGHT*k*4.,1,[p.get_rid()]))
                        if hit.is_empty() or absf(absf(hit.position.x)-30.5)>.31:
                            print("FAIL forum base ",face)
                            errors+=1
            else:
                # Along the plaza there is no deck projecting towards the old school entrance.
                for axis in [37.,41.,44.,47.7]:
                    var outside:=Vector3(axis*k,5.8,-182.5)
                    if not space.intersect_ray(PhysicsRayQueryParameters3D.create(outside,outside+Vector3.DOWN*3.,1,[p.get_rid()])).is_empty():errors+=1
                var edge:=Vector3(k*35.,4.67,-182.5)
                if space.intersect_ray(PhysicsRayQueryParameters3D.create(edge,edge+Vector3.RIGHT*k*3.,1,[p.get_rid()])).is_empty():errors+=1
                for lane in [-.83,0.,.83]:
                    p.position=Vector3(k*33.,4.12,-182.5)
                    await walk(k*33.,214.75+lane,h)
                    await walk(k*69.,214.75+lane,h)
                    await walk(k*33.,214.75+lane,h)
                    await walk(k*33.,182.5,h)
            p.position=Vector3(69*k,h+.051,-110.97)
            await walk(69*k,161.97,h)
            await walk(69*k,110.97,h)
    print("8 glass exits, north portals 2 levels, 3 lanes, garden links errors=",errors)
    quit(errors)
