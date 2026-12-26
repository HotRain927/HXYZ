extends SceneTree
var p
var errors=0
var total=0
func _initialize():
    run.call_deferred()
func walk_to(xy):
    var end=Vector3(xy[0],0.07,-xy[1])
    var delta=end-p.global_position
    delta.y=0
    var v=delta.normalized()*4.5
    for frame in roundi(delta.length()/.075):
        await physics_frame
        p.velocity=Vector3(v.x,-1.1,v.z)
        p.move_and_slide()
        if not p.is_on_floor() or abs(p.global_position.y-.07)>.095:
            print("GROUND ",p.global_position)
            return false
    if p.global_position.distance_to(end)>.18:
        print("BLOCK ",p.global_position," going to ",end)
        return false
    total+=1
    return true
func course(tag,points):
    for backwards in [false,true]:
        if backwards:points.reverse()
        p.global_position=Vector3(points[0][0],.095,-points[0][1])
        for i in 8:
            await physics_frame
            p.velocity=Vector3.DOWN
            p.move_and_slide()
        for target in points.slice(1):
            if not await walk_to(target):
                print("FAIL ",tag," reverse=",backwards)
                errors+=1
                break
func run():
    var game=load("res://Tour.tscn").instantiate()
    root.add_child(game)
    p=game.get_node("Visitor")
    p.set_physics_process(false)
    await physics_frame
    await physics_frame
    for side in [-1,1]:
        for cy in [52,156]:
            var entry=136.25*side
            await course("meeting",[[114*side,cy+6],[entry,cy+6],[entry,cy+16.3],[146.8*side,cy+16.3],[146.8*side,cy+23.2]])
            await course("meeting_interior",[[146.8*side,cy+23.2],[134.9*side,cy+23.2],[134.9*side,cy+16.3],[entry,cy+16.3],[entry,cy+6]])
            await course("gallery_gap",[[127*side,cy+26.5],[127*side,cy+11],[132*side,cy+11]])
            # Exercise both lanes through the open front and along the original path behind the mirror.
            for offset in [-2.48,2.48]:
                var door_y:float=cy+26.5+offset
                await course("inner_to_court",[[80*side,cy+6],[91.35*side,cy+6],[91.35*side,cy+10],[81.25*side,cy+10],[81.25*side,door_y],[68*side,door_y],[68*side,cy+6]])
            await course("north_exit",[[91.35*side,cy+59],[91.35*side,cy+63],[81.25*side,cy+63],[81.25*side,cy+69]])
    for k in [-1,1]:
        await course("ground_to_canteen",[[43*k,193],[43*k,222],[43*k,252],[43*k,280]])
    await course("bridge",[[-141,260],[-110,260],[-110,236],[-81,236],[-81,229],[-43,229],[-43,130.5]])
    await course("plaza_to_pond",[[4,66],[-43,66],[-43,130.5],[-43,229],[-81,229],[-81,236],[-106,236]])
    await course("bank",[[-141,277],[-141,226],[-132,226],[-132,225],[-69,225],[-51,225],[-48,224.1],[-43,224.1],[-43,234],[-17,234],[-17,277],[17,277],[17,234],[43,234]])
    for side in [-1,1]:
        for door in [78,114]:
            await course("dining_entry",[[side*door,277],[side*door,285],[side*door,304]])
        for cy in [52,105,156,209]:
            await course("drinking_room",[[side*135.75,cy+10],[side*135.75,cy+6],[side*135.75,cy-5]])
    await course("dining",[[-141,277],[141,277]])
    await course("trees",[[43,238.375],[167,238.375],[167,260.875],[50,260.875],[50,264],[43,264],[43,220]])
    for x in [78,114]: await course("grove",[[x,224],[x,277]])
    await course("cross",[[-247,130.5],[266,130.5]])
    await course("gym",[[-385,69],[-271,69],[-251,47],[-167,47]])
    await course("west_park",[[-412,130],[-385,130]])
    for y in [156,169,182.5,209]: await course("shore",[[-51.2,y],[-43,y]])
    await course("west_dorm",[[-385,364],[-167,364]])
    await course("east_dorm",[[167,278],[234,278],[234,267],[268,267],[268,278],[388,278]])
    await course("court_front",[[167,232],[278,232],[383,232]])
    await course("east_turn",[[167,232],[278,232],[278,278],[383,278]])
    await course("west_turn",[[-520,307],[-402,307],[-397,296],[-385,291],[-373,296],[-369,307],[-274,307],[-226,278],[-167,278]])
    await course("west_stand",[[-385,290],[-385,47]])
    await course("west_kiosk",[[-492,190],[-467,190]])
    # The northern east door leads to the hall, then right to the stair. GymWalk also tests both portals.
    await course("gym_entry",[[-250,8],[-250,26],[-260.25,26],[-264,31],[-264,45.15],[-279.4,45.15],[-279.4,48.45]])
    await course("promenade",[[-167,26],[-250,26],[-260.25,26],[-264,31],[-264,24.11],[-279.4,24.11]])
    await course("gym_side",[[-250,26],[-250,47]])
    for k in [-1,1]:
        for y in [86.58,190.58]:
            for offset in [-1.65,0,1.65]:
                await course("middle_bay",[[k*136,y+offset],[k*177,y+offset]])
        await course("south_corner",[[k*147,8],[k*151,8],[k*162,13],[k*167,24],[k*167,31]])
    var arc=[[-95,277],[-95,268]]
    for i in range(31):
        var t=i/30.0
        var s=1.0-t
        arc.append([-93*s*s*s-204*s*s*t-174*s*t*t-48.5*t*t*t,268*s*s*s+810*s*s*t+798*s*t*t+251.5*t*t*t])
    arc.append([-43,251.5])
    await course("arcade",arc)
    await course("dorm_north",[[234,278],[234,289],[268,289],[268,278]])
    await course("atrium",[[0,274],[0,301],[0,332]])
    await course("dining_lateral",[[-25,301],[25,301]])
    print("DONE legs=",total," errors=",errors)
    quit(errors)
