extends SceneTree

const DT=1./60.
var errors:=0
var p
var cam:Camera3D
var out=OS.get_cmdline_user_args()
func verify(label,ok):
    print(label," ",ok)
    if not ok:errors+=1

func _initialize():
    run.call_deferred()

func advance(n,dir=Vector3.ZERO,fast=false):
    for i in n:
        await physics_frame
        p.drive(DT,dir,fast)
        p.update_view(DT)

func shot(label,offset,focus,fov):
    if out.is_empty():return
    cam.position=p.position+offset
    cam.look_at(p.position+focus)
    cam.fov=fov
    for i in 6:await process_frame
    await RenderingServer.frame_post_draw
    verify(label,root.get_texture().get_image().save_png(out[0]+"/"+label+".png")==OK)

func run():
    var buses=AudioServer.bus_count
    var fixture=load(get_script().resource_path.get_base_dir().path_join("VisitorFixture.gd"))
    var game=fixture.create(fixture)
    root.add_child(game)
    p=game.get_node("Visitor")
    p.set_physics_process(false)
    p.set_process_unhandled_input(false)
    p.get_node("HUD").visible=false
    p.weather.set_physics_process(false)
    p.weather.update_weather(20.)
    p.third_person=true
    cam=Camera3D.new()
    root.add_child(cam)
    cam.current=true
    var a=p.avatar
    var room=p.acoustics
    verify("bus",AudioServer.bus_count==buses+1 and p.shoes.channels[0].bus==room.bus and p.effects.belly_laugh.bus==room.bus and p.effects.rise_chime.bus!=room.bus)
    p.go(4)
    await advance(55)
    print("Classroom wet ",room.mix_level)
    verify("Indoor",room.mix_level>.09)
    p.go(2)
    p.rotation.y=0.
    a.reset_face(PI)
    await advance(1)
    verify("Door fade",room.mix_level>.05)
    await advance(50)
    verify("Outdoor",room.mix_level<.01)
    verify("Surface keys",a.face!=null and a.lids>=0 and a.grin>=0)
    if not a.face:
        quit(1)
        return
    a.blink_time=-1.
    await shot("Open",Vector3(.12,1.45,-1.1),Vector3(0,1.36,0),40.)
    a.blink_time=0.
    await advance(4)
    verify("Blink",a.face.get_blend_shape_value(a.lids)>.97)
    await shot("Blink",Vector3(.12,1.45,-1.1),Vector3(0,1.36,0),40.)
    await advance(12)
    verify("Reopen",a.face.get_blend_shape_value(a.lids)<.03)
    p.emote("cheer")
    await advance(30)
    verify("Smile",a.face.get_blend_shape_value(a.grin)>.6)
    await shot("Cheer",Vector3(.48,1.39,2.49),Vector3(0,.94,0),49.)
    p.cancel_action()
    await advance(35,Vector3.FORWARD)
    p.space_pressed()
    await advance(4)
    var hit:=false
    for i in 65:
        await advance(1)
        if a.impact_age<.05:hit=true
        if hit and a.impact_age>.085:break
    verify("Absorb",hit and p.is_on_floor() and a.position.y<-.045)
    await shot("Land",Vector3(2.,1.22,-2.07),Vector3(0,.85,0),43.)
    await advance(30)
    verify("Recover",absf(a.position.y)<.025 and a.recovery==0.)
    p.last_space=-1000
    p.space_pressed()
    p.space_pressed()
    await advance(42,Vector3.FORWARD,true)
    verify("Takeoff",p.jet and a.wings.spread>.99 and a.wings.ivory.get_shader_parameter("flex")>0.)
    await shot("Flight",Vector3(1.63,1.27,-3.6),Vector3(0,1.16,0),44.)
    # Keep the same actor, putting it above the open pool for a continuous descent.
    p.position=Vector3(-466,2.2,-218)
    p.velocity=Vector3.ZERO
    p.last_space=-1000
    p.space_pressed()
    p.space_pressed()
    await advance(58)
    verify("Fold to water",p.swimming and not p.jet and not a.wings.visible)
    a.stroke=0.
    var count:=0
    var highest:=-INF
    var deepest:=INF
    for i in 172:
        var prior=p.foot
        await advance(1,Vector3.FORWARD,true)
        if a.stroke_event:count+=1
        if (p.foot!=prior)!=a.stroke_event or a.foot_event:errors+=1
        if i>99:
            var hand=a.rig.to_global(a.rig.get_bone_global_pose(a.joint["Hand.L"]).origin)
            highest=maxf(highest,hand.y)
            deepest=minf(deepest,hand.y)
        if i in [82,94,106,118]:
            await shot("Swim"+str(i),Vector3(2.4,.87,-1.48),Vector3(0,.19,0),36.)
    print("Wrist range ",deepest," to ",highest)
    verify("Hands near surface during glide",highest<.16 and highest>-.12 and deepest<-.09)
    verify("Bilateral splash",p.spray.emission_points.size()==2)
    verify("Synchronized pulls "+str(count),count>=3 and count<=4 and p.swimming)
    game.queue_free()
    await process_frame
    await process_frame
    verify("Release bus",AudioServer.bus_count==buses)
    print("DONE errors=",errors)
    quit(errors)
