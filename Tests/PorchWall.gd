extends SceneTree
func _initialize():
    run.call_deferred()
func run():
    var main=load("res://Tour.tscn").instantiate()
    root.add_child(main)
    await physics_frame
    await physics_frame
    var space=main.get_node("Visitor").get_world_3d().direct_space_state
    var errors=0
    var checks=0
    for k in [-1,1]:
        for cy in [52,105,156,209]:
            for level in 4:
                for mid in [88.65,101.75,114.85]:
                    for dx in [-3.6,-1.8,0,1.8,3.6]:
                        for h in [.34,.96,1.68]:
                            var a=Vector3(k*(mid+dx),level*4.+h,-cy-11.8)
                            var result=space.intersect_ray(PhysicsRayQueryParameters3D.create(a,a+Vector3.FORWARD*1.7))
                            checks+=1
                            if result.is_empty()!=(h>1.3):
                                print("FAIL parapet ",a)
                                errors+=1
                for pier in [83.07,95.2,108.30,120.43]:
                    var start=Vector3(k*pier,level*4.+1.68,-cy-11.8)
                    checks+=1
                    if space.intersect_ray(PhysicsRayQueryParameters3D.create(start,start+Vector3.FORWARD*1.7)).is_empty():
                        print("FAIL pier ",start)
                        errors+=1
    print("Parapet and pier checks=",checks," errors=",errors)
    quit(errors)
