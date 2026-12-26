extends "NorthPass.gd"

var checks:=0
var space
func verify(ok:bool,label:String):
    checks+=1
    if not ok:
        errors+=1
        print("FAIL ",label)

func ray(a:Vector3,b:Vector3)->Dictionary:
    return space.intersect_ray(PhysicsRayQueryParameters3D.create(a,b,1,[p.get_rid()]))

func run():
    var game=load("res://Tour.tscn").instantiate()
    p=game.get_node("Visitor")
    p.set_meta("click_to_play",true)
    root.add_child(game)
    p.set_physics_process(false)
    await physics_frame
    await physics_frame
    space=p.get_world_3d().direct_space_state
    var hall=p.campus.get_node("FirstFloor")
    verify(hall.mirrors.size()==4,"one mirror per central hall")
    for name in ["A","B","C","D"]:
        var middle=hall.get_node("Center"+name)
        var k:float=-1. if name in ["A","C"] else 1.
        var cy:float=78.5 if name in ["A","B"] else 182.5
        var skin=middle.get_node("PlazaReflection")
        var sheet=skin.mesh.surface_get_arrays(0)
        verify(skin.material_override.cull_mode==BaseMaterial3D.CULL_BACK and skin.material_override.albedo_texture!=null,"exterior reflection only")
        verify(sheet[Mesh.ARRAY_VERTEX].size()==24,"four exterior lights")
        for i in range(0,24,3):
            var points=sheet[Mesh.ARRAY_VERTEX]
            var face:Vector3=(points[i+1]-points[i]).cross(points[i+2]-points[i])
            verify(face.x*k>0. and sheet[Mesh.ARRAY_NORMAL][i].x*k<-.99,"outward winding")
        var mirror=middle.get_node("Stand/SilveredGlass")
        var eye:=Vector3(k*51.4,1.6,-cy)
        verify(mirror.to_local(eye).z>12. and absf(mirror.to_local(eye).x)<.02,"axial mirror "+name)
        var first=ray(eye,Vector3(k*68.6,1.6,-cy))
        verify(not first.is_empty() and absf(absf(first.position.x)-66.95)<.15,"unobstructed sightline "+name+str(first.get("position")))
        var overhead=ray(Vector3(58.5*k,1.5,-cy),Vector3(58.5*k,10,-cy))
        verify(not overhead.is_empty() and overhead.position.y>7.68,"atrium "+name+str(overhead.get("position")))
        for offset in [-4.3,-2.3,0.,2.3,4.3]:
            for x in [53.2,55.15,58.5,61.84,63.37]:
                var a:=Vector3(x*k,3.32,-cy+offset)
                verify(ray(a,a+Vector3.UP*4.26).is_empty(),"no slab or guard in void "+name+str(a))
            var b:=Vector3(52.75*k,4.65,-cy+offset)
            var rail=ray(b,Vector3(65.*k,4.65,b.z))
            verify(not rail.is_empty() and absf(absf(rail.position.x)-64.)<.11,"single rail "+name+str(b))
            verify(ray(b+Vector3.UP*1.1,Vector3(65.*k,5.75,b.z)).is_empty(),"clear sightline "+name)
            for h in [4.6,5.6,6.6,7.6]:
                var at:=Vector3(k*53.,h,-cy+offset)
                verify(not ray(at,at-Vector3.RIGHT*k*3.).is_empty(),"closed plaza facade "+name)
        for a in [-1.,1.]:
            var door=middle.get_node("CourtLeft" if k*a<0 else "CourtRight")
            verify(is_equal_approx(absf(door.position.x),73.24) and is_equal_approx(door.position.z,a*7.24),"court end "+name)
            var edge:=Vector3(k*73.24,1.46,-cy+a*6.72)
            var dest:Vector3=edge+Vector3.BACK*a*1.16
            verify(ray(edge,dest).is_empty(),"glass passage "+name)
            for off in [-1.72,1.72]:
                var dx:Vector3=Vector3.RIGHT*off
                verify(not ray(edge+dx,dest+dx).is_empty(),"fixed glass side "+name)
            var side_light:=Vector3(k*72.,2.,-cy+a*5.50)
            verify(not ray(side_light,side_light+Vector3.RIGHT*k*4.2).is_empty(),"glazed return "+name)
            for off in [0.,1.12,2.48,3.34]:
                var start:=Vector3(k*71.,1.2,-cy+a*off)
                verify(ray(start,start+Vector3.RIGHT*k*5.8).is_empty(),"open centre "+name)
            for h in [4.07,8.07,12.07]:
                var v:=Vector3(k*71.,h+.7,-cy+a*2.48)
                var rail_hit=ray(v,v+Vector3.RIGHT*k*5.2)
                verify(not rail_hit.is_empty() and absf(absf(rail_hit.position.x)-75.5025)<.03,"same parapet setback "+name)
                for offset in [.16,2.46,4.32]:
                    var point:Vector3=v+Vector3.RIGHT*k*offset
                    var deck=ray(point,point-Vector3.UP*1.)
                    verify(not deck.is_empty() and absf(deck.position.y-h)<.03,"gallery slab "+name)
                var endwall:=Vector3(k*73.24,h+.7,-cy+a*6.6)
                verify(not ray(endwall,endwall+Vector3.BACK*a*1.1).is_empty(),"upper end guard "+name)
            p.position=Vector3(k*73.24,.115,-cy+a*4.8)
            await walk(k*73.24,cy-a*8.7,.07)
            await walk(k*73.24,cy-a*4.8,.07)
            # Main door to both sides around the mirror, along the rear passage and out.
            p.position=Vector3(48.*k,.115,-cy)
            await walk(k*58.,cy,.07)
            await walk(k*58.,cy+a*2.48,.07)
            await walk(k*69.,cy+a*2.48,.07)
            await walk(k*77.5,cy+a*2.48,.07)
            await walk(k*69.,cy+a*2.48,.07)
            await walk(k*69.,cy+a*18.8,.07)
            await walk(k*69.,cy,.07)
            await walk(k*68.52,cy,.07)
            await walk(k*69.,cy,.07)
            p.position=Vector3(69.*k,4.11,-cy)
            await walk(k*64.64,cy,4.07)
            await walk(k*64.64,cy+a*4.48,4.07)
            await walk(k*69.,cy+a*4.48,4.07)
        print("Hall ",name," cumulative errors=",errors)
    print("CenterHall checks=",checks," errors=",errors)
    quit(errors)
