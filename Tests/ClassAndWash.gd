extends SceneTree
const Layout=preload("res://study_layout.gd")
var p:CharacterBody3D
var space:PhysicsDirectSpaceState3D
var bad=0
var checks=0
func _initialize():run.call_deferred()
func ck(ok,tag):
    checks+=1
    if not ok:
        bad+=1
        if bad<18:print("FAIL ",tag," at ",p.global_position)
func ray(from:Vector3,to:Vector3):
    return space.intersect_ray(PhysicsRayQueryParameters3D.create(from,to,1,[p.get_rid()]))
func walk(to:Vector3,label):
    var delta=(to-p.position)*Vector3(1,0,1)
    for i in ceili(delta.length()*15)+12:
        if (to-p.position).dot(delta.normalized())<.036:break
        await physics_frame
        p.velocity=delta.normalized()*4.2+Vector3.DOWN*1.25
        p.move_and_slide()
    ck(p.position.distance_to(to)<.15,label+" expected "+str(to))
func run():
    var game=load("res://Tour.tscn").instantiate()
    var visitor=game.get_node("Visitor")
    visitor.set_meta("click_to_play",true)
    root.add_child(game)
    p=visitor
    p.set_physics_process(false)
    p.weather.set_physics_process(false)
    await physics_frame
    await physics_frame
    var model=p.campus.get_node("Model")
    space=p.get_world_3d().direct_space_state
    var labels=[]
    var rooms=0
    for node in model.get_children():
        var id=String(node.name)
        if id.begins_with("男 卫") or id.begins_with("女 卫"):labels.append(node)
    ck(labels.size()==64,"signs "+str(labels.size()))
    for node in model.get_children():
        var id=String(node.name)
        if not id.begins_with("WC_"):continue
        rooms+=1
        var base:Vector3=node.global_position
        var k=signf(base.x)
        var water=model.get_node("WaterRoom_"+id.trim_prefix("WC_"))
        var kit=node.get_node("WashFixtures")
        ck(kit.mesh.resource_path.ends_with("E.res" if k>0 else "W.res"),id+" handedness")
        for gender in [-1,1]:
            var x=k*gender*2.46
            var entry=base+Vector3(x,0,0)
            var dist=entry.distance_to(water.global_position)
            ck((dist<6. if gender==-1 else dist>10.),id+" water room")
            var matches=0
            for label in labels:
                if label.global_position.distance_to(entry+Vector3(0,2.69,-4.205))<.035 and String(label.name).begins_with("男" if gender==1 else "女"):matches+=1
            ck(matches==1,id+" sign "+str(gender))
            var hit=ray(entry+Vector3(0,1.42,6.82),entry+Vector3(0,1.42,-8.5))
            ck(not hit.is_empty() and absf(hit.position.z-entry.z+7.581)<.025,id+" phone outside door "+str(gender))
            var near=entry+Vector3(-k*1.70,1.1,1.055)
            var far=entry+Vector3(k*1.70,1.1,1.055)
            for pos in [near,far]:
                var floor_hit=ray(pos,pos-Vector3.UP*1.4)
                var expect=0. if (pos==near and gender==1) else .222
                ck(not floor_hit.is_empty() and absf(floor_hit.position.y-base.y-expect)<.02,id+" platform")
            if gender==1:
                var channel=entry+Vector3(-k*2.21,1.1,1.055)
                var h=ray(channel,channel-Vector3.UP*1.3)
                ck(not h.is_empty() and absf(h.position.y-base.y-.23)<.015,id+" trough")
    ck(rooms==32,"total")
    print("Washroom inventory ",rooms," signs ",labels.size()," checks ",checks," failures ",bad)
    for key in ["WC_A_S1","WC_D_N4"]:
        var host=model.get_node(key)
        var k=signf(host.position.x)
        for gender in [-1,1]:
            var door=host.global_position+Vector3(k*gender*2.46,0,0)
            p.position=door+Vector3(0,.047,-6)
            await walk(door+Vector3(0,0,6.98),key+" window")
            await walk(door+Vector3(0,0,3.355),key+" aisle")
            await walk(door+Vector3(k*1.69,.222,3.355),key+" platform")
            await walk(door+Vector3(0,0,3.355),key+" step down")
            await walk(door+Vector3(0,0,-6.82),key+" phone")
    print("Walk errors ",bad)
    for key in ["Room_A_S101","Room_D_N405"]:
        var room=model.get_node(key)
        for j in Layout.config.columns.size():
            if j%3==1:continue
            var offset=1 if j%3==0 else -1
            for i in int(Layout.config.rows):
                var seat=Layout.seat(i,j)
                var loc=Vector3(seat.x,.031,seat.z+offset*.795)
                p.position=room.to_global(loc)
                p.rotation.y=room.rotation.y+(0. if offset==1 else PI)
                await physics_frame
                p.velocity=Vector3.DOWN*3.
                p.move_and_slide()
                p.activities.scan()
                ck(p.activities.target=="seat" and p.activities.point.distance_to(seat)<.01,key+" seat "+str([i,j,p.activities.target]))
                ck(p.activities.middle_seat.distance_to(Layout.seat(i,j-j%3+1))<.01,key+" middle "+str([i,j]))
        for z in [6.96,3.4925,.5075,-2.89]:
            p.position=room.to_global(Vector3(-3.87,.04,z))
            await walk(room.to_global(Vector3(4.83,0,z)),key+" aisle "+str(z))
    print("ClassAndWash checks=",checks," errors=",bad)
    quit(1 if bad else 0)