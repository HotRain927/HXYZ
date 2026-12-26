extends "NorthPass.gd"
var checks:=0
func barrier(at:Vector3,d:Vector3):
    checks+=1
    var ray=PhysicsRayQueryParameters3D.create(at-d,at+d,1,[p.get_rid()])
    var hit=p.get_world_3d().direct_space_state.intersect_ray(ray)
    if hit.is_empty() or hit.position.distance_to(at)>.18:
        print("FAIL wall ",at," got ",hit.get("position"))
        errors+=1
func run():
    var game=load("res://Tour.tscn").instantiate()
    root.add_child(game)
    p=game.get_node("Visitor")
    p.set_physics_process(false)
    var campus=game.get_node("Campus")
    await physics_frame
    await physics_frame
    var trips:=0
    for k in [-1.,1.]:
        for cy in [52.,105.,156.,209.]:
            var south=cy in [52.,156.]
            var face:float=k if south else -k
            for f in 4:
                var h=.07+4.*f
                for flank in [-1.,1.]:
                    for u in [58.85,62.5,66.19]:
                        for dy in [.85,2.8]:
                            barrier(Vector3(k*u,h+dy,-cy-flank*2.5),Vector3.BACK*.33*flank)
                barrier(Vector3(k*62.5+face*4.05,h+1.64,-cy),Vector3.LEFT*.35*face)
                for u in [52.77,56.3,58.12]:
                    barrier(Vector3(k*u,h+1.64,-cy-face*4.09),Vector3.BACK*.49)
                if not south:
                    for u in [58.6,59.17,59.65]:
                        barrier(Vector3(k*u,h+1.64,-cy-face*4.09),Vector3.BACK*.49)
                    continue
                var x=59.17*k
                var start=Vector3(x,h+.04,-cy-face*5.41)
                var door=campus.closest_door(start)
                if not door or not str(door.name).begins_with("Door_Landing"):
                    print("FAIL locate ",start)
                    errors+=1
                    continue
                p.position=start
                barrier(Vector3(x,h+1.15,-cy-face*4.09),Vector3.BACK*.46)
                campus.toggle(door)
                for i in 27:await physics_frame
                await walk(x,cy+face*3.15,h)
                await walk(x,cy+face*5.41,h)
                campus.toggle(door)
                for i in 27:await physics_frame
                barrier(Vector3(x,h+1.15,-cy-face*4.09),Vector3.BACK*.46)
                trips+=1
    print("Landing wall checks=",checks," door trips=",trips," errors=",errors)
    quit(errors)
