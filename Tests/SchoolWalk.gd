extends SceneTree
# Check the actual visitor hull in both wings and on every floor.
var player:CharacterBody3D
var errors:=0
var entrances:=0
var stalls:=0
var host:MeshInstance3D
var sign_x:float

func _initialize():
    run.call_deferred()

func check(ok:bool,label:String):
    if not ok:
        if errors<10:print("FAIL ",label," ",host.name," ",player.position-host.position)
        errors+=1

func place(x:float,z:float):
    player.global_position=host.global_position+Vector3(x*sign_x,.038,z)
    for i in 5:
        await physics_frame
        player.velocity=Vector3.DOWN
        player.move_and_slide()

func walk(x:float,z:float,y:=0.):
    var end=host.global_position+Vector3(x*sign_x,y,z)
    var delta=(end-player.global_position)*Vector3(1,0,1)
    for i in ceili(delta.length()/.075)+16:
        if (end-player.global_position).dot(delta.normalized())<.035:break
        await physics_frame
        player.velocity=delta.normalized()*4.5+Vector3.DOWN*1.1
        player.move_and_slide()
    check(player.is_on_floor() and player.global_position.distance_to(end)<.13,"walk to "+str(Vector3(x,y,z)))

func run():
    var game=load("res://Tour.tscn").instantiate()
    root.add_child(game)
    player=game.get_node("Visitor")
    player.set_physics_process(false)
    await physics_frame
    await physics_frame
    var model=game.get_node("Campus/Model")
    var orientations={}
    var rooms=model.find_children("WC_*","MeshInstance3D",false,false)
    for room in rooms:
        host=room
        sign_x=signf(host.position.x)
        var kit=host.get_node("WashFixtures")
        check(host.material_override==kit.material_override and host.material_override.get_shader_parameter("floor_contact")==preload("res://Baked/WashFloor.res"),"contact")
        check(not host.has_node("Distant"),"obsolete distant toilet")
        if not orientations.has(sign_x):
            orientations[sign_x]=kit.mesh
            # Reflect the receiver location, normals and AO coordinates consistently.
            var a=kit.mesh.surface_get_arrays(0)
            var ok=false
            for i in a[Mesh.ARRAY_VERTEX].size():
                var v=a[Mesh.ARRAY_VERTEX][i]
                var uv=a[Mesh.ARRAY_TEX_UV2][i]
                if uv.x==12. and uv.y==-sign_x and absf(v.x*sign_x-2.6)<.028 and absf(v.z+7.569)<.03:
                    ok=true
                    break
            check(ok,"receiver orientation")
            for side in [-1.,1.]:
                for dir in [-1.,1.]:
                    if side>0 and dir<0:continue
                    for n in 6:
                        var z=1.055+1.15*n
                        var axis=side*2.46
                        await place(axis,z)
                        await walk(axis+dir*1.62,z,.222)
                        await walk(axis,z)
                        stalls+=1
        check(kit.mesh==orientations[sign_x],"fixture reuse")
        for x in [-2.46,2.46]:
            await place(x,-6.)
            await walk(x,6.98)
            await walk(x,-6.)
            entrances+=1
    if entrances!=64 or stalls!=36:errors+=1
    print("School round trips=",entrances," raised stalls=",stalls," errors=",errors)
    quit(errors)
