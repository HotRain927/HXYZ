extends SceneTree
var out:=OS.get_cmdline_user_args()
var errors:=0
var p
func check_streaming():
    var grass=p.weather.lawn
    var path:=[Vector3(4,1.68,-66),Vector3(-43,1.68,-66),Vector3(-43,1.68,-229),
        Vector3(-81,1.68,-229),Vector3(-81,1.68,-236),Vector3(-106,1.68,-236),
        Vector3(-78,106,-244)]
    # Cells may enter/leave the pool only outside the shader's fade range.
    for level in [0,1,3,2]:
        p.weather.quality(level)
        var last:=[{},{}]
        var peak:=[0,0]
        var changes:=0
        for leg in range(1,path.size()):
            var steps:=ceili(path[leg-1].distance_to(path[leg])*2.)
            for j in range(steps+1):
                var at:Vector3=path[leg-1].lerp(path[leg],float(j)/steps)
                grass.follow(at)
                for k in 2:
                    var size:float=grass.SIZE[k]
                    var visible:={}
                    for tile in grass.pools[k]:
                        if tile.visible:visible[tile.position]=true
                    peak[k]=maxi(peak[k],visible.size())
                    if j>0:
                        var union:Dictionary=last[k].merged(visible)
                        for v in union:
                            if last[k].has(v)==visible.has(v):continue
                            changes+=1
                            var nearest:=at.clamp(v,v+Vector3(size,1.,size))
                            if nearest.distance_to(at)<grass.RADII[level][k]-.51:errors+=1
                    last[k]=visible
        if changes==0 or peak.min()==0 or not last[0].is_empty() or not last[1].is_empty():errors+=1
        print("Stream level ",level," changes=",changes," maximum cells=",peak," errors=",errors)
func _initialize():
    run.call_deferred()

func frame_at(pos:Vector3,target:Vector3,label:String):
    p.global_position=pos-Vector3.UP*1.61
    p.eye.global_position=pos
    p.eye.look_at(target)
    p.campus.set_player_room(p.global_position,p.fly)
    if out.is_empty():return
    for i in 14:await process_frame
    var start:=Time.get_ticks_usec()
    for i in 20:await process_frame
    print("PERF ",label," ms=",snappedf((Time.get_ticks_usec()-start)/20000.,.01)," calls=",Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)," prim=",Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))
    await RenderingServer.frame_post_draw
    if root.get_texture().get_image().save_png(out[0]+"/"+label+".png")!=OK:errors+=1

func run():
    var fixture=load(get_script().resource_path.get_base_dir().path_join("VisitorFixture.gd"))
    var game=fixture.create(fixture)
    root.add_child(game)
    p=game.get_node("Visitor")
    p.set_physics_process(false)
    p.set_process_unhandled_input(false)
    Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
    p.get_node("HUD").visible=false
    p.third_person=false
    p.go(2)
    p.weather.quality(2)
    p.eye.fov=64
    p.avatar.visible=false
    p.contact.visible=false
    await physics_frame
    await frame_at(Vector3(4,1.68,-66),Vector3(-10,-2,-89),"Plaza")
    await frame_at(Vector3(-45.45,1.68,-91),Vector3(-49.8,.48,-95),"Lawn")
    await frame_at(Vector3(-46.35,1.25,-91),Vector3(-48.1,.12,-92),"Blades")
    await frame_at(Vector3(-55.6,1.68,-56.45),Vector3(-59.2,1.05,-57.8),"Corner")
    await frame_at(Vector3(-43,1.68,-131),Vector3(-52,2.25,-150),"Avenue")
    await frame_at(Vector3(-43,1.68,-218),Vector3(-50,1.9,-227),"Bank")
    await frame_at(Vector3(-106,1.77,-236),Vector3(-81,1,-237),"Bridge")
    p.fly=true
    await frame_at(Vector3(-78,31,-244),Vector3(-53,0,-163),"Crowns")
    await frame_at(Vector3(-78,106,-244),Vector3(-30,0,-134),"Aerial")
    check_streaming()
    p.fly=false
    p.weather.select(4)
    p.weather.update_weather(16.)
    await frame_at(Vector3(-45.45,1.68,-91),Vector3(-49.8,.48,-95),"Rain")
    print("DONE errors=",errors)
    quit(errors)
