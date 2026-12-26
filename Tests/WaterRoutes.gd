extends SceneTree
var p
var errors:=0
func _initialize():
    run.call_deferred()
func ck(label,ok):
    print(label," ",p.global_position," ",ok)
    if not ok:errors+=1
func start(x,z):
    p.go(40)
    p.last_space=-1000
    p.position=Vector3(x,.125,z)
    p.rotation.y=0.
    await ticks(25)
func ticks(n,dir:=Vector3.ZERO):
    for i in n:
        await physics_frame
        p.drive(1./60.,dir,true)
        p.update_view(1./60.)
func jump(dir):
    p.last_space=-1000
    p.space_pressed()
    await ticks(35,dir)
    await ticks(36)
func run():
    var fixture=load(get_script().resource_path.get_base_dir().path_join("VisitorFixture.gd"))
    var game=fixture.create(fixture)
    root.add_child(game)
    p=game.get_node("Visitor")
    p.set_physics_process(false)
    p.set_process_unhandled_input(false)
    await physics_frame
    await start(-467.,-239.75)
    await ticks(91,Vector3.BACK)
    ck("west water entry",p.swimming)
    await ticks(164,Vector3.FORWARD)
    ck("west shore exit",not p.swimming and p.position.z< -238.5)
    await start(-463.,-198.)
    await ticks(136,Vector3.BACK)
    ck("west pavilion post",not p.swimming and p.position.z< -194.4 and p.position.z> -196.)
    for route in [[-97.,-241.,-238.17],[-48.75,-174.,-170.5]]:
        await start(route[0],route[1])
        ck("swim",p.swimming)
        await ticks(106,Vector3.BACK)
        ck("rail blocks",p.swimming and p.position.z<route[2]-.25 and p.position.z>route[2]-.65)
        await jump(Vector3.BACK)
        ck("onto deck",not p.swimming and p.position.z>route[2] and p.is_on_floor())
        await ticks(67,Vector3.FORWARD)
        ck("stay on deck",not p.swimming and p.position.z>route[2] and p.position.y>.05)
        await jump(Vector3.FORWARD)
        ck("back in water",p.swimming and p.position.z<route[2])
    print("DONE errors=",errors)
    quit(errors)
