extends SceneTree

var errors:=0
var checks:=0
var player
func _initialize():
    run.call_deferred()

func wall(label,at,axis):
    var space=player.get_world_3d().direct_space_state
    for sign_dir in [-1,1]:
        var delta=axis*sign_dir*.42
        var ray=PhysicsRayQueryParameters3D.create(at-delta,at+delta,1,[player.get_rid()])
        var hit=space.intersect_ray(ray)
        checks+=1
        if hit.is_empty() or hit.position.distance_to(at)>.31:
            print("FAIL ",label," ",at," ",hit.get("position"))
            errors+=1

func run():
    var game=load("res://Tour.tscn").instantiate()
    root.add_child(game)
    player=game.get_node("Visitor")
    player.set_physics_process(false)
    await physics_frame
    await physics_frame
    for k in [-1,1]:
        for cy in [52,105,156,209]:
            var edge=-1 if cy in [52,156] else 1
            for level in 4:
                for sign_x in [-1,1]:
                    for stall in range(1,6):
                        wall("partition",Vector3(k*143.5+sign_x*4.13,level*4+1.1,-cy+.48+stall*1.15),Vector3.FORWARD)
                if level>0 and not (level==1 and cy in [105,156]):
                    wall("upper window",Vector3(k*69,level*4+2.05,-cy-(12.75 if cy==209 else edge*7.869)),Vector3.FORWARD)
        for cy in [78.5,182.5]:
            for offset in [-7,0,7]:
                for level in 4:
                    if level<=1 and offset==0:
                        var a:=Vector3(k*64.31,level*4+2.13,-cy)
                        var ray:=PhysicsRayQueryParameters3D.create(a-Vector3.RIGHT*.42,a+Vector3.RIGHT*.42,1,[player.get_rid()])
                        checks+=1
                        if not player.get_world_3d().direct_space_state.intersect_ray(ray).is_empty():errors+=1
                        continue
                    wall("court glazing",Vector3(k*64.31,level*4+2.13,-cy-offset),Vector3.RIGHT)
        for z in [-323,-295]:
            wall("atrium",Vector3(k*26.46,1.51,z),Vector3.RIGHT)
        # The old wall is gone. A boosted capsule must stop at the back of the mirror.
        player.jet=true
        player.rotation.y=0
        player.global_position=Vector3(k*70,1.1,-78.5)
        player.throttle=1.
        player.velocity=Vector3.ZERO
        for i in 24:
            await physics_frame
            player.drive(1./60.,Vector3.LEFT*k,true)
        var dist=absf(player.position.x)
        print("flight stop ",player.position)
        # Mirror face at 66.95 m plus stand thickness and avatar capsule.
        if absf(dist-67.30)>.075:errors+=1
    print("wall rays=",checks," errors=",errors)
    quit(errors)
