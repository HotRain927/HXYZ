extends SceneTree
func _initialize():
    run.call_deferred()
func run():
    var fixture=load(get_script().resource_path.get_base_dir().path_join("VisitorFixture.gd"))
    var main=fixture.create(fixture)
    root.add_child(main)
    var p=main.get_node("Visitor")
    await physics_frame
    await physics_frame
    var key=InputEventKey.new()
    key.keycode=KEY_Y
    key.shift_pressed=true
    key.pressed=true
    p.go(39)
    for i in 16:await physics_frame
    var errors=0
    if p.last!=39 or not p.is_on_floor():errors+=1
    print("Landing ",p.last," ",p.global_position)
    var space=p.get_world_3d().direct_space_state
    for cy in [52,156]:
        for k in [-1,1]:
            for dx in [133.42,134.5,135.75,137.0,138.25,138.65,139.07,139.27,139.52,139.89]:
                var a=Vector3(k*dx,1.42,-cy-6)
                if not space.intersect_ray(PhysicsRayQueryParameters3D.create(a,a+Vector3.FORWARD*3,1,[p.get_rid()])).is_empty():
                    print("FAIL blocked stair mouth ",a)
                    errors+=1
            # The corridor return now starts at x=140.1. The former
            # outermost passage probe must hit its tiled side.
            var probe=Vector3(140.35*k,1.42,-cy-6)
            var edge=space.intersect_ray(PhysicsRayQueryParameters3D.create(probe,probe+Vector3.FORWARD*3,1,[p.get_rid()]))
            if edge.is_empty() or absf(edge.position.z+cy+7.90)>.10:
                print("FAIL missing return ",probe)
                errors+=1
            for previous_x in [140.6,141.24,141.98]:
                var old_face=Vector3(k*previous_x,1.65,-cy-12.4)
                var closed=space.intersect_ray(PhysicsRayQueryParameters3D.create(old_face,old_face+Vector3.FORWARD*3,1,[p.get_rid()]))
                if closed.is_empty() or absf(closed.position.z+cy+13.96)>.15:
                    print("FAIL old doorway ",old_face)
                    errors+=1
            for offset in [-.83,0,.83]:
                var old=Vector3(k*135.5,1.6,-cy-11.45-offset)
                if space.intersect_ray(PhysicsRayQueryParameters3D.create(old,old+Vector3.LEFT*4*k,1,[p.get_rid()])).is_empty():
                    print("FAIL former side door ",old)
                    errors+=1
                for h in [.27,1.7,2.65,3.22,5.3]:
                    var a=Vector3(k*(136.25+offset),h,-cy-12)
                    var hit=space.intersect_ray(PhysicsRayQueryParameters3D.create(a,a+Vector3.FORWARD*4,1,[p.get_rid()]))
                    if hit.is_empty()!=(h<2.9):
                        print("FAIL front door ",a)
                        errors+=1
            for dx in [134,140,142.45,143.5,144.55,147]:
                var origin=Vector3(dx*k,1.65,-cy-23.2)
                var hit=space.intersect_ray(PhysicsRayQueryParameters3D.create(origin,origin+Vector3.FORWARD*3))
                if hit.is_empty() or absf(hit.position.z+cy+24.735)>.05:
                    print("FAIL closed court wall ",origin)
                    errors+=1
            for u in [126,127,128,130,132]:
                var base=Vector3(k*u,.45,-cy-8.8)
                if not space.intersect_ray(PhysicsRayQueryParameters3D.create(base,base+Vector3.FORWARD*11)).is_empty():
                    print("FAIL gap ",base)
                    errors+=1
    print("meeting door errors=",errors)
    quit(errors)
