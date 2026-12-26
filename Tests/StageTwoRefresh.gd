extends SceneTree
# Exercise real player movement, including the swim mask; a raycast alone
# cannot detect the old discrepancy between the canal decks and water atlas.
var p
var checks:=0
var errors:=0
func _initialize():run.call_deferred()
func verify(ok:bool,label:String):
    checks+=1
    if ok:return
    errors+=1
    if errors<14:print("FAIL ",label," ",p.position)
func cross_deck(y:float,sense:int):
    var begin:=-51.2 if sense>0 else -43.
    var end:=-43. if sense>0 else -51.2
    p.position=Vector3(begin,.113,-y)
    p.velocity=Vector3.ZERO
    p.rotation.y=0.
    for j in 10:
        await physics_frame
        p.drive(1./60.,Vector3.ZERO,false)
    var dry:=true
    # Walk the full 8.2 m at 1.68 m/s, including acceleration and settling time.
    for j in ceili(absf(end-begin)*60./1.68)+60:
        await physics_frame
        p.drive(1./60.,Vector3.RIGHT*sense,false)
        if p.swimming or p.position.y<0. or not p.is_on_floor():dry=false
        if sense*(p.position.x-end)>=-.063:break
    verify(dry,"wet deck "+str(y))
    verify(absf(p.position.x-end)<.16 and absf(p.position.z+y)<.15,"crossing "+str([y,sense]))
func run():
    var scene=load("res://Tour.tscn").instantiate()
    root.add_child(scene)
    p=scene.get_node("Visitor")
    p.set_physics_process(false)
    var w=p.weather
    w.set_physics_process(false)
    await physics_frame
    await physics_frame
    var model=p.campus.get_node("Model")
    var west=0
    var east=0
    for ob in model.get_children():
        if String(ob.name).begins_with("宣   传   栏"):
            if ob.position.distance_to(Vector3(-46.12,2.516,-164.5))<.01:west+=1
            if ob.position.distance_to(Vector3(46.12,2.516,-171.42))<.01:east+=1
    verify(west==1 and east==1,"bulletin lettering "+str([west,east]))
    var state=p.get_world_3d().direct_space_state
    var ray=PhysicsRayQueryParameters3D.create(Vector3(-45.,1.35,-164.5),Vector3(-46.48,1.35,-164.5))
    var hit=state.intersect_ray(ray)
    verify(not hit.is_empty() and absf(hit.position.x+46.165)<.015,"west notice board solid")
    for y in [156.,169.,182.5,209.]:
        for offset in [-.8,0.,.8]:
            var dry=true
            for i in 45:
                if w.swimmable(Vector3(-50.98+.1*i,.07,-y+offset)):dry=false
            verify(dry,"bridge width "+str([y,offset]))
        for side in [1,-1]:await cross_deck(y,side)
    for y in [164.,176.,195.]:
        verify(w.swimmable(Vector3(-48.75,.07,-y)),"water below bridge approach")
    print("Eight crossings including swim detection, errors=",errors)
    var materials={}
    for m in w.finishes:materials[m.resource_name]=m
    for label in w.paving_profiles:
        verify(materials.has(label),label+" present")
        if not materials.has(label):continue
        var mat=materials[label]
        var width=mat.get_shader_parameter("joint_uv")*2.*w.REPEAT_M[label]
        verify(is_equal_approx(width,w.paving_profiles[label].joint_m),label+" seam")
        verify(is_equal_approx(mat.get_shader_parameter("dry_roughness"),w.paving_profiles[label].roughness),label+" finish")
        verify(not mat.get_shader_parameter("stone") and mat.get_shader_parameter("baked"),label+" original relief")
    var terrain=w.LANDSCAPE.get_image()
    verify(terrain.get_size()==Vector2i(4096,2048) and not terrain.has_mipmaps(),"unfiltered map")
    var low:=1.
    var high:=0.
    for z in range(0,2048,23):
        for x in range(0,4096,19):
            var value=terrain.get_pixel(x,z)
            if value.r>0.:
                low=minf(low,value.a)
                high=maxf(high,value.a)
    verify(low>0. and low<.2 and high>.8,"density range "+str([low,high]))
    var lawn=w.lawn
    var retained=0
    var changed=0
    for level in 4:
        w.quality(level)
        for j in 124:
            var eye=Vector3(-46.34,1.68,-72.13-j*.71)
            var old=[lawn.live[0].duplicate(),lawn.live[1].duplicate()]
            lawn.follow(eye)
            for k in 2:
                var layer=lawn.live[k]
                var same=true
                for key in layer:
                    if old[k].has(key):
                        retained+=1
                        same=same and old[k][key]==layer[key]
                    else:changed+=1
                verify(same and layer.size()+lawn.idle[k].size()==lawn.pools[k].size(),"pool integrity")
        lawn.follow(Vector3(-78,106,-244))
        verify(lawn.live[0].is_empty() and lawn.live[1].is_empty(),"aerial unload")
    verify(retained>0 and changed>0,"streaming exercised")
    w.select(4)
    w.update_weather(16.)
    for m in lawn.materials:verify(is_equal_approx(m.get_shader_parameter("rain"),1.),"rain on grass")
    print("Cells retained=",retained," additions=",changed," alpha=",low,"..",high)
    print("StageTwoRefresh checks=",checks," errors=",errors)
    quit(1 if errors else 0)