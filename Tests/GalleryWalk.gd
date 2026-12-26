extends SceneTree

var player: CharacterBody3D
var errors := 0
func _initialize():
    run.call_deferred()

func leg(x:float, y:float, h:float, label:String):
    var target := Vector3(x,h,-y)
    var direction := (target-player.position)*Vector3(1,0,1)
    var speed := 5.1
    for i in ceili(direction.length()*60/speed)+24:
        if (target-player.position).dot(direction.normalized()) < .04:
            break
        await physics_frame
        player.velocity=direction.normalized()*speed+Vector3.DOWN*1.1
        player.move_and_slide()
    if player.position.distance_to(target)>.21:
        print("FAIL ",label," at ",player.position," expected ",target)
        errors+=1
        return

func run():
    var fixture=load(get_script().resource_path.get_base_dir().path_join("VisitorFixture.gd"))
    var game=fixture.create(fixture)
    root.add_child(game)
    player=game.get_node("Visitor")
    player.set_physics_process(false)
    await physics_frame
    await physics_frame
    for side in [-1,1]:
        for cy in [52,105,156,209]:
            for floor_index in 4:
                var inside:=Vector3(106*side,1.65+floor_index*4,-cy-6)
                var ray:=PhysicsRayQueryParameters3D.create(inside,inside+Vector3.FORWARD*4)
                var hit:=player.get_world_3d().direct_space_state.intersect_ray(ray)
                if hit.is_empty() or absf(hit.position.z+cy+8)>.3:
                    print("FAIL central window ",inside)
                    errors+=1
                var across:=Vector3(143.5*side,1.65+floor_index*4,-cy-6)
                var wall:=player.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(across,across+Vector3.BACK*4))
                if wall.is_empty() or absf(wall.position.z+cy+4)>.2:
                    print("FAIL washroom wall ",across)
                    errors+=1
            var face:float=side if cy in [52,156] else -side
            var first:float=cy-1.23*face
            var second:float=cy+1.25*face
            var entry:float=62.5*side-face*5.13
            var landing:float=62.5*side+face*2.65
            var bypass:float=cy+face*3.29
            # Leave clearance for the pier at 6.23 on the return leg.
            var corner:float=61.*side if face==side else entry
            player.position=Vector3(entry,.113,-first)
            for level in 3:
                var h:=.07+level*4
                await leg(landing,first,h+2,"half")
                await leg(landing,second,h+2,"turn")
                await leg(entry,second,h+4,"up")
                await leg(entry,bypass,h+4,"landing")
                await leg(corner,bypass,h+4,"around stair")
                await leg(corner,cy+face*5.23,h+4,"corridor")
                await leg(69*side,cy+face*5.23,h+4,"portal end")
                await leg(69*side,cy+5.97,h+4,"cross lobby")
                await leg(91.35*side,cy+5.97,h+4,"inner")
                await leg(91.35*side,cy+9.96,h+4,"portal")
                await leg(115.15*side,cy+9.96,h+4,"outdoor")
                await leg(115.15*side,cy+5.97,h+4,"reentry")
                await leg(141*side,cy+5.97,h+4,"toilet end")
                await leg(69*side,cy+5.97,h+4,"back")
                await leg(69*side,cy+face*5.23,h+4,"back across lobby")
                await leg(corner,cy+face*5.23,h+4,"corridor back")
                await leg(corner,bypass,h+4,"landing back")
                await leg(entry,bypass,h+4,"around stair back")
                await leg(entry,first,h+4,"return to stair")
            for level in range(2,-1,-1):
                var h:=.07+level*4
                await leg(entry,second,h+4,"descent")
                await leg(landing,second,h+2,"down to turn")
                await leg(landing,first,h+2,"down across turn")
                await leg(entry,first,h,"down to floor")
            var end_x:float=143.5*side
            var door:float=139.42*side
            var turn:float=147.42*side
            var up_y:float=cy+9.655 # first flight on the corridor side
            var down_y:float=cy+12.383 # return flight against exterior wall
            for level in 4:
                var nose:=Vector3(139.24*side,level*4+1.63,-cy-11.03)
                var tip:=player.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(nose,nose+Vector3.RIGHT*side*3,1,[player.get_rid()]))
                if not tip.is_empty():
                    print("FAIL divider still present ",nose)
                    errors+=1
            player.position=Vector3(door,.113,-cy-6)
            for level in 3:
                var h:=.07+level*4
                # Check open space above both the sloping handrail and its collider.
                var probe:=Vector3(146.1*side,h+3.42,-up_y)
                var divider:=player.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(probe,probe+Vector3.FORWARD*2.6))
                if not divider.is_empty():
                    print("FAIL blocked stair gap ",probe)
                    errors+=1
                await leg(door,up_y,h,"side entry")
                await leg(turn,up_y,h+2,"end first flight")
                await leg(turn,down_y,h+2,"end turn")
                await leg(door,down_y,h+4,"end second flight")
                await leg(door,cy+6,h+4,"end return")
            for level in range(2,-1,-1):
                var h:=.07+level*4
                await leg(door,down_y,h+4,"down entry")
                await leg(turn,down_y,h+2,"down first")
                await leg(turn,up_y,h+2,"down turn")
                await leg(door,up_y,h,"down second")
                await leg(door,cy+6,h,"exit to corridor")
            for sign_x in [-1,1]:
                var door_x:float=end_x+3.54*sign_x
                await leg(door_x,cy+6,.07,"WC approach")
                await leg(door_x,cy+2.1,.07,"WC enter")
                await leg(door_x,cy+6,.07,"WC exit")
            print("Gallery ",side," ",cy," cumulative errors ",errors)
    player.go(8)
    await leg(-139.42,61.655,4.07,"8 inner lane")
    await leg(-147.42,61.655,6.07,"8 inner ascent")
    player.go(33)
    await leg(-81.25,62,.07,"K gallery end")
    await leg(-81.25,69,.07,"K courtyard via end")
    print("DONE errors=",errors)
    quit(errors)


