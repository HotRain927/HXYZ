extends SceneTree
var p
var map
var errors := 0
const BRANCH:=214.75
const SIDE_DOOR:=182.5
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
    p.go(18)
    await walk(Vector3.ZERO,12)
    await go_to(0,173.65,"main_foyer")
    for k in [-1,1]:
        await go_to(k*33,173.65,"front_corner")
        await go_to(k*33,BRANCH,"corner_exit")
        await go_to(k*69,BRANCH,"school"+str(k))
        await go_to(k*69,203,"north_lobby")
        await go_to(k*69,162,"south_lobby")
        await go_to(k*69,BRANCH,"back")
        # The bridge covers both edges of the avenue, leaving the old path uncovered.
        for y in [219,225,251,275]:
            for offset in [-2.1,0,2.1,-5.5]:
                var spot:=Vector3((43+offset)*k,6.8,-y)
                var hit=p.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(spot,spot+Vector3.DOWN*6))
                ck("bridge_axis_"+str(spot),hit.is_empty() if offset==-5.5 else not hit.is_empty() and absf(hit.position.y-4.07)<.05)
        await go_to(k*43,BRANCH,"fork")
        await go_to(k*43,303.5,"dining")
        await go_to(k*43,BRANCH,"return")
        await go_to(k*33,BRANCH,"corner_return")
        await go_to(k*33,173.65,"back_on_front")
        await go_to(0,173.65,"main")
    for k in [-1,1]:
        p.global_position=Vector3(k*43,0.16,-158)
        await walk(Vector3.FORWARD,1290)
        ck("underpass",p.global_position.z< -220 and p.is_on_floor())
    p.global_position=Vector3(7.3,0.12,-156)
    await walk(Vector3.FORWARD,354)
    ck("front_steps",abs(p.global_position.y-4.07)<0.16)
    await go_to(0,173.65,"porch")
    await go_to(0,SIDE_DOOR,"main_from_plaza")
    p.go(22)
    await walk(Vector3.ZERO,12)
    ck("east_front",p.is_on_floor() and abs(p.global_position.y-4.07)<0.02)
    await go_to(33.25,BRANCH,"P_side_deck")
    await go_to(69,BRANCH,"P_bridge")
    for k in [-1,1]:
        await go_to(-k*43,BRANCH,"fork_A")
        await go_to(-k*43,293,"canteen_A")
        await go_to(-k*43,BRANCH,"back_to_bridge")
        await go_to(-k*33.25,BRANCH,"side_A")
        await go_to(-k*33.25,174.15,"front_corner_A")
        await go_to(0,174.15,"main_entrance")
        await go_to(k*33.25,174.15,"front_corner_B")
        await go_to(k*33.25,BRANCH,"side_B")
        await go_to(k*43,BRANCH,"fork_B")
        await go_to(k*69,BRANCH,"into_school")
        for xy in [Vector2(45,175),Vector2(45,182.5),Vector2(43,201),Vector2(31,184),Vector2(35,184),Vector2(33,201),Vector2(45,BRANCH)]:
            var ray=PhysicsRayQueryParameters3D.create(Vector3(xy.x*k,6,-xy.y),Vector3(xy.x*k,0,-xy.y))
            var h=p.get_world_3d().direct_space_state.intersect_ray(ray)
            var wanted=0.07 if xy.y<211.75 and xy.x>36. else 4.07
            ck("deck_check_"+str(xy),not h.is_empty() and abs(h.position.y-wanted)<0.15)
    await go_to(33.25,BRANCH,"east_fork")
    await go_to(33.25,SIDE_DOOR,"east_door")
    await go_to(0,SIDE_DOOR,"main_hall")
    await go_to(-33.25,SIDE_DOOR,"west_door")
    await go_to(-33.25,BRANCH,"west_fork")
    await go_to(-69,BRANCH,"west_school")
    await go_to(69,BRANCH,"side_door_east")
    for x in [-24, -12, 0, 12, 24]:
        p.global_position=Vector3(x,0.14,-330)
        await walk(Vector3.FORWARD,145)
        ck("front_wall_"+str(x),p.is_on_floor() and abs(p.global_position.z+334.2)<0.14)
        p.global_position=Vector3(x,0.14,-354)
        await walk(Vector3.BACK,145)
        ck("back_wall_"+str(x),p.is_on_floor() and abs(p.global_position.z+349.8)<0.14)
    for k in [-1,1]:
        p.global_position=Vector3(k*75,4.12,-110.97)
        await walk(Vector3.ZERO,8)
        await go_to(k*69,110.97,"court_south")
        await go_to(k*69,161.97,"court_north")
        await go_to(k*75,161.97,"court_exit")
        await go_to(k*69,161.97,"court_return")
        await go_to(k*69,110.97,"court_back")
        var space=p.get_world_3d().direct_space_state
        for y in [114,117.35,118.15,122,130.5,138,147]:
            for offset in [-1.42,0,1.42]:
                var origin=Vector3(k*(69+offset),6,-y)
                var deck=space.intersect_ray(PhysicsRayQueryParameters3D.create(origin,origin+Vector3.DOWN*4))
                ck("above_exit",not deck.is_empty() and absf(deck.position.y-4.07)<.04)
            var old=Vector3(k*58,6,-y)
            var floor_hit=space.intersect_ray(PhysicsRayQueryParameters3D.create(old,old+Vector3.DOWN*2.12))
            # The new north return ends at 117.75. Only the x=69 bridge continues.
            if y < 117.75:
                ck("north_return_floor",not floor_hit.is_empty() and absf(floor_hit.position.y-4.07)<.04)
            else:
                ck("former_span",floor_hit.is_empty())
        for y in [117.75,148.1]:
            var old=Vector3(k*57,5.7,-y+1)
            ck("restored_wall",not space.intersect_ray(PhysicsRayQueryParameters3D.create(old,old+Vector3.FORWARD*2)).is_empty())
        p.global_position=Vector3(k*69,.115,-110.97)
        await walk(Vector3.ZERO,10)
        await walk(Vector3.FORWARD,900)
        ck("exit_below",p.global_position.z< -155.8 and p.is_on_floor() and absf(p.global_position.y-.07)<.08)
        await walk(Vector3.BACK,900)
        ck("exit_return",absf(p.global_position.z+110.97)<.17 and p.is_on_floor())
    print("DONE errors=",errors)
    quit(errors)
func go_to(x,y,label):
    # The transverse span now reaches the north stair and the restaurant fork
    # on one line. Access to the forum interior is via the facade walkway.
    var a:Vector3=p.global_position
    if absf(a.z+BRANCH)<.2 and is_equal_approx(float(y),BRANCH):
        if a.x*x<0.:
            if absf(a.x)>1.:
                var k:=signf(a.x)
                await straight(k*33.25,BRANCH,label+"_return")
                await straight(k*33.25,SIDE_DOOR,label+"_door")
            if absf(x)>1.:
                var k:=signf(x)
                await straight(k*33.25,SIDE_DOOR,label+"_door")
                await straight(k*33.25,BRANCH,label+"_return")
    await straight(x,y,label)
func straight(x,y,label):
    var dest=Vector3(x,4.07,-y)
    var v=dest-p.global_position
    v.y=0
    var n=roundi(v.length()*20)
    await walk(v.normalized(),n)
    print(label," ",p.global_position)
    ck(label,p.global_position.distance_to(dest)<.19 and p.is_on_floor())





