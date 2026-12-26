extends SceneTree
var p
var weather
var out:=OS.get_cmdline_user_args()
var errors:=0
func ck(label,ok):
    print(label," ",ok)
    if not ok:errors+=1
func _initialize():
    run.call_deferred()
func key(code,pressed):
    var e:=InputEventKey.new()
    e.keycode=code
    e.physical_keycode=code
    e.pressed=pressed
    Input.parse_input_event(e)
    Input.flush_buffered_events()

func shot(label):
    if out.is_empty():return
    for i in 12:await process_frame
    var start:=Time.get_ticks_usec()
    for i in 10:await process_frame
    print(label," ms ",snappedf((Time.get_ticks_usec()-start)/10000.,.01))
    await RenderingServer.frame_post_draw
    ck(label,root.get_texture().get_image().save_png(out[0]+"/"+label+".png")==OK)
func place(pos,target):
    p.position=pos-Vector3.UP*1.61
    p.eye.global_position=pos
    p.eye.look_at(target)
    weather.drops.global_position=pos
func ticks(n,dir:=Vector3.ZERO):
    for i in n:
        await physics_frame
        p.drive(1./60.,dir,true)
        p.update_view(1./60.)
    weather.update_weather(.05)
func run():
    var fixture=load(get_script().resource_path.get_base_dir().path_join("VisitorFixture.gd"))
    var game=fixture.create(fixture)
    root.add_child(game)
    p=game.get_node("Visitor")
    p.set_physics_process(false)
    p.set_process_unhandled_input(false)
    p.get_node("HUD").visible=false
    weather=p.weather
    weather.set_physics_process(false)
    weather.quality(2)
    p.go(2)
    p.avatar.visible=false
    p.contact.visible=false
    p.eye.fov=68.
    await physics_frame
    var cycle=weather.cycle
    ck("street light count",cycle.lamps.size()==123)
    # DayCycle also attaches lights to both dining walkways and three entrances.
    var near_paths:=0
    # Match every local light to a different pendant on the actual bridge.
    # Both walks run from the south edge of the stair landing to the dining hall.
    var pendants:Array[Vector2]=[]
    for wing in ["Walk_East","Walk_West"]:
        var node=game.get_node("Campus/Model/"+wing)
        var found:=0
        for surface in node.mesh.get_surface_count():
            var vertices:PackedVector3Array=node.mesh.surface_get_arrays(surface)[Mesh.ARRAY_VERTEX]
            for vertex in vertices:
                var v:Vector3=node.global_transform*vertex
                if absf(v.y-3.432)>.004 or absf(absf(v.x)-43.)>.071 or v.z> -211.75:continue
                # One positive X/Z corner per top face, allowing split normals.
                var centre:=Vector2(v.x-.0645,v.z-.0645)
                if absf(absf(centre.x)-43.)>.004:continue
                var bay:=roundi((-centre.y-211.75)/5.9375-.5)
                if bay<0 or bay>=12 or absf(centre.y+211.75+(bay+.5)*5.9375)>.008:continue
                if not pendants.has(centre):
                    pendants.append(centre)
                    found+=1
        ck(wing+" twelve pendant fixtures",found==12)
    var covered:=0
    var entrance:=0
    for lamp in cycle.low_lights:
        if is_equal_approx(lamp.position.y,.81) or is_equal_approx(lamp.position.y,1.14):
            near_paths+=1
        elif is_equal_approx(absf(lamp.position.x),43.) and is_equal_approx(lamp.position.y,2.693):
            covered+=1
            var location:=Vector2(lamp.position.x,lamp.position.z)
            for i in pendants.size():
                if pendants[i].distance_to(location)<.01:
                    pendants.remove_at(i)
                    break
        elif lamp.position in [Vector3(-329.5,2.9,-330.1),Vector3(-329.5,4.8,-327.2),Vector3(-534.5,5.4,-307)]:
            entrance+=1
    print("Path / covered / entrance / lenses ",[near_paths,covered,entrance,cycle.lanterns.size()])
    ck("bridge and pathway lenses",near_paths==63 and cycle.lanterns.size()==2)
    ck("covered walkways and entrances",covered==24 and pendants.is_empty() and entrance==3 and cycle.low_lights.size()==90)
    for id in [1,0,2,3]:
        cycle.select(id)
        var old=cycle.blend
        weather.update_weather(.28)
        ck("blend "+str(id),cycle.blend.distance_to(old)<.20)
        weather.update_weather(3.)
        ck("period "+str(id),cycle.blend.is_equal_approx(cycle.STOPS[id]) and cycle.visible==(id!=1))
        place(Vector3(-26,1.71,-47),Vector3(-30,4,-89))
        await shot(["Dawn","Day","Dusk","Night"][id])
        if id!=1:
            place(Vector3(0,10,-66),Vector3(-68 if id==0 else 68,15,-82))
            await shot("Horizon"+str(id))
    weather.select(4)
    weather.update_weather(30.)
    ck("night rainfall",weather.strength==1. and cycle.power>.99 and weather.saturation>.68)
    place(Vector3(-26,1.71,-47),Vector3(-30,2,-89))
    await shot("NightRain")
    place(Vector3(-106,1.74,-236),Vector3(-94,1.5,-239))
    await shot("BridgeRain")
    weather.select(0)
    cycle.select(1)
    weather.update_weather(99.)
    ck("return to day",is_equal_approx(weather.sun.light_energy,1.62) and not cycle.visible)
    place(Vector3(-106,1.74,-236),Vector3(-101,-1,-245))
    await shot("Pond")
    place(Vector3(-46.23,1.67,-177),Vector3(-49.7,-.50,-180))
    await shot("Canal")
    p.eye.rotation=Vector3.ZERO
    for id in [40,41,42]:
        p.go(id)
        p.third_person=true
        await ticks(23)
        await shot("Surface"+str(id))
        var code:=KEY_CTRL if id==41 else KEY_Q
        key(code,true)
        await ticks(87)
        print(id," depth ",p.dive_depth," eye ",p.eye.global_position)
        ck("under surface",p.swimming and p.dive_depth>1. and p.eye.global_position.y<-.2 and weather.underwater>.9)
        await shot("Dive"+str(id))
        p.third_person=false
        var start=p.position
        await ticks(27,Vector3.FORWARD)
        ck("submerged travel",p.eye.global_position.y<-.1 and p.position.distance_to(start)>.5)
        await shot("Sub"+str(id))
        key(code,false)
        await ticks(68)
        ck("resurface",is_zero_approx(p.dive_depth) and p.swimming and is_zero_approx(weather.underwater))
    p.go(40)
    p.position=Vector3(-467.,.13,-238.1)
    key(KEY_Q,true)
    await ticks(40)
    ck("shallow bank",p.swimming and p.dive_depth<.05)
    await ticks(115,Vector3.BACK)
    ck("deep transition",p.dive_depth>1.6)
    p.last_space=-1000
    p.space_pressed()
    await ticks(35)
    ck("space surfaces",p.swimming and p.dive_depth==0.)
    key(KEY_Q,false)
    await ticks(5)
    key(KEY_CTRL,true)
    await ticks(89)
    key(KEY_CTRL,false)
    p.last_space=-1000
    p.space_pressed()
    p.space_pressed()
    await ticks(33)
    ck("take off underwater",p.jet and not p.swimming and p.dive_depth==0. and weather.underwater==0.)
    print("DONE errors=",errors)
    quit(errors)
