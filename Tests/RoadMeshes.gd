extends SceneTree
var errors:=0
var checks:=0
func _initialize():run.call_deferred()
func check(ok:bool,label:String):
    checks+=1
    if not ok:
        errors+=1
        print("FAIL ",label)

func run():
    var game=load("res://Tour.tscn").instantiate()
    var p=game.get_node("Visitor")
    p.set_meta("click_to_play",true)
    root.add_child(game)
    p.set_physics_process(false)
    await physics_frame
    var model=p.campus.get_node("Model")
    var supports:=0
    var pavers:=0
    var fork_caps:=[0,0]
    for label in ["ForumRear","CrossWalks","WestGarden","GardenEdges"]:
        var node:MeshInstance3D=model.get_node(label)
        for i in node.mesh.get_surface_count():
            var mat=node.mesh.surface_get_material(i).resource_name
            var a=node.mesh.surface_get_arrays(i)
            var v:PackedVector3Array=node.global_transform*a[Mesh.ARRAY_VERTEX]
            var ids:PackedInt32Array=a[Mesh.ARRAY_INDEX]
            if label=="ForumRear" and mat=="635443":
                var safe:=true
                for j in ids:
                    safe=safe and v[j].z< -242.45
                    supports+=1
                check(safe,"support poles off paving")
            if label=="GardenEdges":
                var clear:=true
                for j in ids:
                    var q=v[j]
                    if absf(q.x)>50. and absf(q.x)<150. and absf(q.z+35.5)<1.:clear=false
                check(clear,"hedge over sidewalk")
            if label=="CrossWalks" and mat=="Terracotta":
                var edge:=true
                for j in ids:
                    var q=v[j]
                    if absf(absf(q.x)-69.)<2. and q.z> -49.:
                        pavers+=1
                        edge=edge and q.z<= -34.49
                check(edge,"gate road clear")
            if label=="WestGarden" and mat=="Terracotta":
                for j in range(0,ids.size(),3):
                    var a0=v[ids[j]]
                    var a1=v[ids[j+1]]
                    var a2=v[ids[j+2]]
                    if minf(a0.y,minf(a1.y,a2.y))<.057:continue
                    var mid:Vector3=(a0+a1+a2)/3.
                    if mid.distance_to(Vector3(-433,.058,-294))<2.:fork_caps[0]+=1
                    if mid.distance_to(Vector3(-412,.058,-130))<2.5:fork_caps[1]+=1
    check(fork_caps==[18,18],"one 20-sided cap per fork "+str(fork_caps))
    check(supports>0 and pavers>0,"geometry present "+str([supports,pavers]))
    for side in [-1.,1.]:
        for y in [30.,31.,32.,33.,34.]:
            check(p.weather.surface_at(Vector3(side*69.,.07,-y))=="asphalt","school asphalt")
        check(p.weather.surface_at(Vector3(side*69.,.07,-38.))=="brick","school approach")
    print("RoadMeshes caps=",fork_caps," supports=",supports," pavers=",pavers," checks=",checks," errors=",errors)
    quit(errors)
