extends "NorthPass.gd"

# Test visual geometry as well as physics. A detached ceiling has no collider.
var samples:=0
var weather_node:Node
func check(value:bool,why:String):
    if value:return
    errors+=1
    print("FAIL ",why)

func check_surface(a:Vector3,b:Vector3):
    var n:=ceili(a.distance_to(b)*4.)
    for i in n+1:
        var pos:=a.lerp(b,float(i)/n)
        samples+=1
        var kind:String=weather_node.surface_at(pos)
        if kind in ["grass","water"]:
            check(false,"paving gap "+str(pos)+" "+kind)
            break

func route(side:float,points:Array):
    var prev:=Vector3(points[0][0]*side,.07,-points[0][1])
    p.position=prev+Vector3.UP*.052
    for next in points.slice(1):
        var dest:=Vector3(next[0]*side,.07,-next[1])
        check_surface(prev,dest)
        await walk(dest.x,-dest.z,.07)
        prev=dest

func inspect(model:Node):
    for label in ["Walk_East","Walk_West","DiningFit_East","DiningFit_West","PromenadeDetail"]:
        var node:=model.get_node_or_null(label) as MeshInstance3D
        check(node!=null,label)
        if not node:continue
        if label.begins_with("Walk_"):
            var bounds:AABB=node.global_transform*node.get_aabb()
            check(maxf(absf(bounds.position.x),absf(bounds.end.x))<52.2,label+" trim beyond bridge")
        var orphaned:=0
        var xform:=node.global_transform
        for i in node.mesh.get_surface_count():
            var verts:PackedVector3Array=node.mesh.surface_get_arrays(i)[Mesh.ARRAY_VERTEX]
            for v in verts:
                var q:Vector3=xform*v
                if absf(q.x)>39.7 and absf(q.x)<46.35 and q.z< -192.1 and q.z> -211.68 and q.y>3.0 and q.y<6.6:
                    orphaned+=1
        check(orphaned==0,label+" old bridge vertices "+str(orphaned))

func run():
    var game=load("res://Tour.tscn").instantiate()
    p=game.get_node("Visitor")
    p.set_meta("click_to_play",true)
    root.add_child(game)
    p.set_physics_process(false)
    weather_node=p.get("weather")
    await physics_frame
    await physics_frame
    inspect(game.get_node("Campus/Model"))
    for side in [-1.,1.]:
        for y in range(194,282):
            var q:=Vector3(side*43.,1.45,-y)
            if y<=210 or y>=213:
                check(weather_node.exposed(q)==(y<=210),"shelter "+str(q))
        for x in [40.29,43.,45.71]:
            await route(side,[[x,201],[x,210]])
        await route(side,[[37.5,214.75],[43,214.75],[48,214.75],[43,214.75],[43,277]])
        for y in [58.,111.,162.]:
            await route(side,[[150,y],[166,y],[150,y]])
        await route(side,[[150,215],[155.6,215],[155.6,212.45],[166,212.45],[155.6,212.45],[155.6,215],[150,215]])
        for x in [37.5,43.,78.,114.]:
            await route(side,[[x,277],[x,288],[x,277]])
        await route(side,[[37.5,277],[140,277]])
    # The four footbridge rails should stop at the canal banks.
    await route(-1.,[[45.71,149],[45.71,211.4],[43,211.4],[43,215]])
    await route(-1.,[[43,225],[80,225]])
    await route(-1.,[[33,238],[43,238]])
    # The two paths now turn north at the pavilion walk, then cross the road
    # at the marked stripes. Carry surface sampling beyond both tree rows.
    for turn in [[240.,250.],[264.,271.]]:
        var y:float=turn[0]
        var crossing:float=turn[1]
        await route(1.,[[43,y],[149,y],[149,crossing],[175.25,crossing]])
        for offset in [-.9,.9]:
            var z:float=-crossing-offset
            check_surface(Vector3(149,.07,z),Vector3(175.25,.07,z))
    await route(1.,[[149,227],[149,277]])
    await route(1.,[[175.25,271],[175.25,278],[192,278]])
    print("Roads: 2 skywalks, 8 end paths, 8 dining doors, garden crossings, ",samples," surface samples errors=",errors)
    quit(1 if errors else 0)
