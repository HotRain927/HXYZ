extends SceneTree
var p
var map
var errors := 0
func _initialize():
    run.call_deferred()
func ck(tag, state):
    print("CHECK ",tag," ",state)
    if not state: errors+=1
func walk(v: Vector3, n: int):
    for i in range(n):
        await physics_frame
        p.velocity=Vector3(v.x*3,-1.1,v.z*3)
        p.move_and_slide()
func run():
    var fixture=load(get_script().resource_path.get_base_dir().path_join("VisitorFixture.gd"))
    var main=fixture.create(fixture)
    root.add_child(main)
    p=main.get_node("Visitor")
    map=main.get_node("Campus")
    p.set_physics_process(false)
    await physics_frame
    await physics_frame
    ck("inventory",map.doors.size()==352 and map.room_count==160 and map.wc_count==32)
    ck("distance_and_batch",map.fitouts==160 and map.grove_count>0)
    for i in range(10,18):
        p.go(i)
        ck("view_"+str(i),p.last==i and p.fly and p.eye.fov<62.0)
    for i in range(23,37):
        p.go(i)
        ck("scene_"+str(i),p.last==i and p.fly==(i in [24,25,27,29,35]))
        if not p.fly:
            await walk(Vector3.ZERO,10)
            ck("walkable_"+str(i),p.is_on_floor() and abs(p.global_position.y-(4.07 if i in [23,31,32] else .07))<.16)
    for i in range(1,9):
        p.go(i)
        var start:Vector3=p.global_position
        if i==4:
            ck("classroom_clear",not p.test_move(p.global_transform,Vector3.ZERO,null,.001,true))
        await walk(Vector3.ZERO,10)
        if i==4:
            var drift:Vector3=p.global_position-start
            ck("classroom_no_push",Vector2(drift.x,drift.z).length()<.01)
        var landing_y:=4.07 if i==8 else 0.07
        ck("floor_"+str(i),p.is_on_floor() and abs(p.global_position.y-landing_y)<0.16)
    p.go(3)
    await walk(Vector3.BACK,41)
    ck("closed_blocks",p.global_position.z < -56.27 and p.global_position.z > -56.5)
    var d = map.closest_door(p.global_position+Vector3.UP)
    ck("near",d!=null)
    map.toggle(d)
    await walk(Vector3.ZERO,32)
    await walk(Vector3.BACK,36)
    ck("enter",p.global_position.z>-55.04)
    await walk(Vector3.FORWARD,62)
    ck("exit",p.global_position.z<-57.25)
    p.global_position=Vector3(-69,0.13,-42)
    await walk(Vector3.FORWARD,313)
    ck("lobby",p.global_position.z < -57.3)
    await walk(Vector3.LEFT,1420)
    ck("corridor_to_WC",p.global_position.x<-139.1)
    p.global_position=Vector3(-140.14,0.13,-58)
    await walk(Vector3.BACK,81)
    ck("toilet",p.global_position.z > -54.65)
    p.global_position=Vector3(-57.8,0.13,-53.23)
    await walk(Vector3.LEFT,149)
    ck("half_landing",abs(p.global_position.y-2.07)<0.21)
    print("landing ",p.global_position)
    await walk(Vector3.BACK,49)
    await walk(Vector3.RIGHT,155)
    ck("second_floor",abs(p.global_position.y-4.07)<0.21)
    print("top ",p.global_position)
    print("DONE errors=",errors)
    quit(errors)


