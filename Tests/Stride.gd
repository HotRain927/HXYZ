extends SceneTree
const DT=1./60.
var errors=0
var p
var cam:Camera3D
var output=OS.get_cmdline_user_args()
var ticks=0
func check(name,ok):
    print(name," ",ok)
    if not ok:errors+=1
func _initialize():
    run.call_deferred()

func advance(wish,run):
    await physics_frame
    var old=p.foot
    p.drive(DT,wish,run)
    p.update_view(DT)
    ticks+=1
    if p.foot!=old:
        print("SOUND ",ticks," ",p.last_contact," ",p.last_step," ",p.avatar.contact_side," ",p.shoes.last_clip.resource_path)
        return p.last_contact
    return ""

func shot(label):
    if output.is_empty():return
    cam.position=p.global_position+Vector3(3.,1.,.3)
    cam.look_at(p.global_position+Vector3.UP*.91)
    await RenderingServer.frame_post_draw
    root.get_texture().get_image().save_png(output[0]+"/"+label+".png")

func run():
    var fixture=load(get_script().resource_path.get_base_dir().path_join("VisitorFixture.gd"))
    var game=fixture.create(fixture)
    root.add_child(game)
    p=game.get_node("Visitor")
    p.set_physics_process(false)
    p.get_node("HUD").visible=false
    p.third_person=true
    p.go(2)
    p.rotation.y=0
    p.avatar.reset_face(PI)
    p.position=Vector3(4,.11,-63)
    cam=Camera3D.new()
    root.add_child(cam)
    cam.fov=44
    cam.current=true
    for i in 16:await advance(Vector3.ZERO,false)
    check("floor",p.is_on_floor())
    for sprint in [false,true]:
        var events=0
        var prev=0.
        var clip
        var slide=0.
        var marker
        var worst=0.
        var name="Run" if sprint else "Walk"
        for frame in 123:
            var event=await advance(Vector3.FORWARD,sprint)
            var av=p.avatar
            if event!="":
                if av.contact_side==prev or clip==p.shoes.last_clip:errors+=1
                clip=p.shoes.last_clip
                prev=av.contact_side
                events+=1
            var ankle=av.rig.get_bone_global_pose(av.joint["Foot.L"]).origin
            var world=av.rig.to_global(ankle)
            var phase=av.phase
            if frame>30 and phase>.04 and phase<(.166 if sprint else .35):
                if marker!=null:slide=maxf(slide,absf(world.z-marker.z))
                marker=world
                worst=maxf(worst,absf(world.y-p.global_position.y-.106))
            else:marker=null
            if frame>=52 and frame<80 and frame%4==0:await shot(name+str(frame))
        print("GAIT ",name," steps=",events," max_slip_m=",slide," ankle_error_m=",worst)
        check(name,events>=(7 if sprint else 4) and events<=(10 if sprint else 6))
        check("stance",slide<.04 and worst<.04)
    for i in 30:await advance(Vector3.ZERO,false)
    var before=p.foot
    for i in 35:await advance(Vector3.ZERO,false)
    check("still",before==p.foot)
    for moving in [false,true]:
        p.last_space=-1000
        var origin=p.position.y
        var apex=0.
        if moving:
            for i in 26:await advance(Vector3.FORWARD,true)
        p.space_pressed()
        var sounds=[]
        for i in 67:
            var event=await advance(Vector3.FORWARD if moving else Vector3.ZERO,moving)
            if event!="":
                if not p.is_on_floor() and event!="push":errors+=1
                sounds.append(event)
            apex=maxf(apex,p.position.y-origin)
            if i in [3,9,19,30,39,45,49,57]:await shot(("Leap" if moving else "Jump")+str(i))
        print("JUMP ",apex," ",sounds)
        check("jump",sounds.count("push")==1 and sounds.count("land")==1 and apex>.57 and apex<.8 and p.is_on_floor())
    for bank in p.shoes.banks.values():
        for sample in bank:
            if not sample or sample.get_length()<.5:errors+=1
    check("surfaces",p.shoes.banks.size()==36 and p.shoes.banks.has("snow_land"))
    p.shoes.stop()
    for channel in p.effects.values():channel.stop()
    await create_timer(.3).timeout
    game.queue_free()
    await process_frame
    await process_frame
    print("DONE errors=",errors)
    quit(errors)
