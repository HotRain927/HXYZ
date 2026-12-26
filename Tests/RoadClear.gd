extends "Routes.gd"
# Walk the full clear strip instead of probing only the centre. Side ranges are
# bounded by the fixed building returns and do not include wall or tree beds.
var checks=0
var weather
func expect(ok,tag):
    checks+=1
    if not ok:
        errors+=1
        print("FAIL ",tag)
func line(tag:String,a:Vector2,b:Vector2,margin:float,verify_floor=true):
    for off in [-margin,0.,margin]:
        var n=Vector2(-(b-a).y,(b-a).x).normalized()*off
        var v=a+n
        var w=b+n
        if verify_floor:
            var steps=ceili(a.distance_to(b)*6)
            for j in steps+1:
                var q=v.lerp(w,float(j)/steps)
                var kind=weather.surface_at(Vector3(q.x,.07,-q.y))
                expect(kind not in ["water","grass"],tag+" "+str(q)+" "+kind)
        await course(tag+" shift "+str(off),[[v.x,v.y],[w.x,w.y]])
func run():
    var game=load("res://Tour.tscn").instantiate()
    p=game.get_node("Visitor")
    p.set_meta("click_to_play",true)
    root.add_child(game)
    p.set_physics_process(false)
    weather=p.get("weather")
    await physics_frame
    await physics_frame
    var model=game.get_node("Campus/Model")
    var trees=0
    for obj in model.get_children():
        if not str(obj.name).begins_with("Plant_"):continue
        var x=obj.position.x
        var y=-obj.position.z
        if x>=-81 and x<=-54:expect(abs(y-229.)>2.39,"bridge trunk")
        if x>=-141 and x<=-127:expect(abs(y-266.)>1.80,"trunk on fork")
        if x>=-138 and x<=-48:expect(abs(y-277.)>2.62,"dining trunk")
        if abs(y-273.38)<.01 and x in [-54.,-70.,-89.,-106.,-134.]:trees+=1
    expect(trees==5,"five dining trees")
    for spot in [Vector2(-58.5,236.5),Vector2(-134,270.25),Vector2(-121,234.5),Vector2(-61,270),Vector2(-133,248)]:
        var q=Vector3(spot.x,1.,-spot.y)
        var ray=PhysicsRayQueryParameters3D.create(q-Vector3.RIGHT*.48,q+Vector3.RIGHT*.48,1,[p.get_rid()])
        expect(not p.get_world_3d().direct_space_state.intersect_ray(ray).is_empty(),"willow collision "+str(spot))
    await line("Bridge",Vector2(-79,229),Vector2(-56,229),1.35)
    await line("Fork",Vector2(-141,266),Vector2(-127,266),1.1)
    await line("South west bench",Vector2(-132,12),Vector2(-113,16),.86)
    await line("South east bench",Vector2(-113,16),Vector2(-89,12),.86)
    await line("SE approach",Vector2(-71,12),Vector2(-52,19),.77)
    await line("Gym walk",Vector2(-344,9.35),Vector2(-269,9.35),.63)
    await line("Gym drive",Vector2(-345,6.1),Vector2(-267,6.1),1.62)
    await line("Canteen",Vector2(-137,277),Vector2(-47,277),2.05)
    await line("West shore",Vector2(-141,226),Vector2(-141,277),1.69)
    await line("West gate",Vector2(-532,307),Vector2(-502,307),4.14)
    await line("Pavilion walk",Vector2(160.68,238),Vector2(160.68,273),.84)
    await line("Residence walk",Vector2(174.21,238),Vector2(174.21,273),.84)
    for side in [-1,1]:
        await line("Rear",Vector2(43*side,234.18),Vector2(17*side,234.18),1.03)
    for y in [250,271]:
        await line("Pavilion junction",Vector2(149,y),Vector2(175.12,y),1.)
    await course("Gym tapered approach",[[-352,10.25],[-346,9.36],[-267,9.36],[-254,12.]])
    await course("North west fork",[[-141,266],[-127,266],[-127,277],[-95,277],[-95,269]])
    print("RoadClear legs=",total," checks=",checks," errors=",errors)
    quit(errors)

