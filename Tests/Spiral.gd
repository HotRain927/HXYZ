extends SceneTree

var errors:=0
func check(label:String,ok:bool):
    print(label," ",ok)
    if not ok:errors+=1

func tap(p,key:Key,shift:=false,echo:=false):
    var k:=InputEventKey.new()
    k.keycode=key
    k.pressed=true
    k.shift_pressed=shift
    k.echo=echo
    p._unhandled_input(k)

func _initialize():
    run.call_deferred()

func run():
    var fixture=load(get_script().resource_path.get_base_dir().path_join("VisitorFixture.gd"))
    var game=fixture.create(fixture)
    root.add_child(game)
    var p=game.get_node("Visitor")
    p.set_physics_process(false)
    p.get_node("HUD").visible=false
    p.go(2)
    await physics_frame
    await physics_frame
    tap(p,KEY_T,true)
    check("no ground spin",not p.spiraling and p.last==2)
    tap(p,KEY_K,true)
    check("no Shift K teleport",p.last==2 and not p.jet)
    tap(p,KEY_F)
    check("no F teleport",p.last==2)
    p.go(2)
    tap(p,KEY_SPACE)
    tap(p,KEY_SPACE)
    p.global_position=Vector3(4,27,-72)
    p.rotation.y=0
    p.eye.rotation.x=-.15
    p.velocity=Vector3.ZERO
    tap(p,KEY_T)
    tap(p,KEY_K,true)
    check("plain T and Shift K ignored in flight",not p.spiraling and p.jet and p.last==2)
    var out:=OS.get_cmdline_user_args()
    var origin:=Vector3.ZERO
    var radius:=0.0
    var bank:=0.0
    var drift:=0.0
    var angle:=0.0
    var last:=0.0
    var peak:=0.0
    var tilt:=0.0
    var turns: Array[int]=[0]
    var body_angle:=0.0
    var body_last:=0.0
    var phase_error:=0.0
    var brake_rate:=INF
    var braking:=true
    for i in range(-55,162):
        await physics_frame
        if i==0:
            origin=p.global_position
            tap(p,KEY_T,true)
            check("started",p.spiraling)
        if i in [26,95,145]:tap(p,KEY_T,true,i==145)
        p.drive(1.0/60,Vector3.FORWARD,true)
        p.update_view(1.0/60)
        if i>=0:
            var delta:Vector3=p.global_position-origin
            var radial:=Vector2(delta.x,delta.y)
            radius=maxf(radius,radial.length())
            var a:=radial.angle() if radial.length()>.005 else last
            var delta_angle:=wrapf(a-last,-PI,PI)
            last=a
            bank=maxf(bank,absf(p.avatar.global_basis.x.y))
            drift=maxf(drift,absf(p.eye.global_position.x-origin.x))
            drift=maxf(drift,absf(p.eye.global_position.y-origin.y-1.07-p.eye.basis.z.y*p.follow_length))
            angle+=delta_angle
            var right:Vector3=p.avatar.global_basis.x
            var current:=atan2(-right.y,-right.x)
            body_angle+=wrapf(current-body_last,-PI,PI)
            body_last=current
            phase_error=maxf(phase_error,absf(body_angle-angle))
            if turns.size()<=3 and absf(angle)>=TAU*turns.size()-.0005:
                turns.append(i+1)
            if turns.size()==3:
                braking=braking and absf(delta_angle)<=brake_rate+.0005
                brake_rate=absf(delta_angle)
            peak=maxf(peak,-p.velocity.z)
            tilt=maxf(tilt,absf(p.eye.global_basis.x.y))
        if out.size() and i>=-18:
            await RenderingServer.frame_post_draw
            var file: String=out[0]+"/Spin%03d.png"%(i+18)
            if root.get_texture().get_image().save_png(file)!=OK:errors+=1
    check("triple turn "+str(rad_to_deg(angle)),absf(absf(angle)-3*TAU)<.01 and not p.spiraling)
    check("last turn slows "+str(turns),turns.size()==4 and braking and turns[3]-turns[2]>1.8*(turns[2]-turns[1]))
    check("capsule orbit radius "+str(radius),radius>1.8 and radius<1.9)
    check("body rolls with orbit "+str(rad_to_deg(body_angle)),bank>.99 and phase_error<.01 and absf(body_angle-3*TAU)<.01)
    check("camera steady "+str(drift),tilt<.001 and drift<.005)
    check("centred",Vector2(p.position.x-origin.x,p.position.y-origin.y).length()<.002)
    check("forward burst "+str(peak),origin.z-p.position.z>55 and is_equal_approx(peak,52.0))
    check("settled",is_equal_approx(-p.velocity.z,32.0) and absf(p.avatar.rotation.z)<.01)
    check("W skips pose",not p.floating_pose and p.orbit_blend==0 and not p.rise_glow.visible)
    origin=p.global_position
    tap(p,KEY_T,true)
    var synced:=true
    var wrists:=Vector2.ZERO
    var lower:=Vector2.ZERO
    for i in 315:
        await physics_frame
        p.drive(1.0/60,Vector3.ZERO,false)
        p.update_view(1.0/60)
        if p.floating_pose:
            var progress:=smoothstep(0.0,1.0,p.orbit_blend)
            synced=synced and absf(p.position.y-origin.y-progress*1.6/3.0)<.002
            var rig:Skeleton3D=p.avatar.rig
            var shoulder_y:=rig.get_bone_global_pose(p.avatar.joint["Chest"]).origin.y
            var hands:=Vector2(rig.get_bone_global_pose(p.avatar.joint["Hand.L"]).origin.y,rig.get_bone_global_pose(p.avatar.joint["Hand.R"]).origin.y)-Vector2.ONE*shoulder_y
            if i==188:
                check("lit on ascent",p.rise_glow.visible)
                check("ascent cue triggered",p.ascent_started and p.effects.rise_chime.playing)
                print("ascent clip ",p.effects.rise_chime.stream.resource_path," duration ",p.effects.rise_chime.stream.get_length())
            if p.orbit_blend<.5:
                wrists=hands
            elif p.orbit_blend>=1:
                lower=wrists-hands
    check("lift tracks camera",synced and p.orbit_blend==1)
    check("both hands settle "+str(lower),lower.x>.025 and lower.y>.025 and lower.x<.15 and lower.y<.15)
    check("rise and hover",p.floating_pose and absf(p.position.y-origin.y-1.6/3.0)<.01 and p.velocity.length()<.01)
    check("lit throughout hover",p.rise_glow.visible and p.rise_glow.glow.get_shader_parameter("strength")==1.0)
    check("front view with wings",p.eye.position.z<-2 and p.eye.rotation.x>0 and p.avatar.visible and p.avatar.wings.visible)
    if out.size():
        await RenderingServer.frame_post_draw
        root.get_texture().get_image().save_png(out[0]+"/Hover.png")
    for i in 50:
        await physics_frame
        p.drive(1.0/60,Vector3.FORWARD,false)
        p.update_view(1.0/60)
        if i==0:
            check("W stops audio",not p.ascent_started and not p.effects.rise_chime.playing)
            check("W immediately cuts light",not p.rise_glow.visible and p.rise_glow.mask.render_target_update_mode==SubViewport.UPDATE_DISABLED)
    check("resume",not p.floating_pose and p.velocity.z<0 and p.orbit_blend==0 and absf(p.eye.rotation.x+.15)<.001)
    # Folding mid-ascent must release the pose and begin falling on this tick.
    tap(p,KEY_T,true)
    for i in 165:
        await physics_frame
        p.drive(1./60.,Vector3.ZERO,false)
        p.update_view(1./60.)
    check("automatic ascent before fold",p.floating_pose and p.velocity.y>0)
    var height:float=p.position.y
    tap(p,KEY_SPACE)
    tap(p,KEY_SPACE)
    await physics_frame
    p.drive(1./60.,Vector3.ZERO,false)
    p.update_view(1./60.)
    check("immediate descent during ascent",not p.jet and not p.floating_pose and not p.ascent_started and p.position.y<height-.08)
    tap(p,KEY_SPACE)
    tap(p,KEY_SPACE)
    p.velocity=Vector3.ZERO
    p.rotation.y=PI/2
    origin=p.global_position
    tap(p,KEY_T,true)
    for i in 30:
        await physics_frame
        p.drive(1.0/60,Vector3.ZERO,false)
        p.update_view(1.0/60)
    check("release carries through",p.spiraling and -p.velocity.x>50 and absf(p.position.z-origin.z)>.5)
    var before:Vector3=p.global_position
    tap(p,KEY_SPACE)
    tap(p,KEY_SPACE)
    p.update_view(.016)
    check("no snap on cancel",before==p.global_position)
    check("cancel upright",not p.jet and not p.spiraling and absf(p.avatar.basis.x.y)<.01)
    tap(p,KEY_SPACE)
    tap(p,KEY_SPACE)
    p.global_position=Vector3(0,80,0)
    p.rotation.y=0
    p.velocity=Vector3.ZERO
    var wall:=StaticBody3D.new()
    var collider:=CollisionShape3D.new()
    var box:=BoxShape3D.new()
    box.size=Vector3(.2,10,50)
    collider.shape=box
    wall.add_child(collider)
    wall.position=Vector3(1.4,80,0)
    root.add_child(wall)
    tap(p,KEY_T,true)
    for i in 30:
        await physics_frame
        p.drive(1.0/60,Vector3.FORWARD,true)
        if not p.spiraling:break
    check("side wall stops helix",not p.spiraling and p.position.x>.5 and p.position.x<1.3)
    before=p.global_position
    await physics_frame
    p.drive(1.0/60,Vector3.FORWARD,true)
    check("continue from contact",absf(before.x-p.position.x)<.01 and p.position.z<before.z)
    wall.queue_free()
    tap(p,KEY_SPACE)
    tap(p,KEY_SPACE)
    before=p.global_position
    tap(p,KEY_K,true)
    check("no teleport",p.global_position==before)
    for channel in p.effects.values():channel.stop()
    await create_timer(.35).timeout
    game.queue_free()
    await process_frame
    await process_frame
    print("DONE errors=",errors)
    quit(errors)
