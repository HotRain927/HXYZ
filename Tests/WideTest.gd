extends SceneTree
func _initialize():
    run.call_deferred()
func run():
    var main=load("res://Tour.tscn").instantiate()
    root.add_child(main)
    var p=main.get_node("Visitor")
    p.set_physics_process(false)
    await physics_frame
    await physics_frame
    var errors=0
    for k in [-1,1]:
        for cy in [52,105,156,209]:
            var test_x:float=134.07
            for f in range(4):
                p.global_position=Vector3(k*139.42,f*4+.10,-cy-7)
                for i in range(80):
                    await physics_frame
                    p.velocity=Vector3(0,-1.1,-3)
                    p.move_and_slide()
                for i in range(107):
                    await physics_frame
                    p.velocity=Vector3(-k*3,-1.1,0)
                    p.move_and_slide()
                if abs(p.global_position.y-f*4-.07)>.1 or abs(p.global_position.z+cy+11)>.15 or abs(abs(p.global_position.x)-test_x)>.05:
                    print("FAIL ",p.global_position)
                    errors+=1
    print("32 landings errors=",errors)
    quit(errors)
