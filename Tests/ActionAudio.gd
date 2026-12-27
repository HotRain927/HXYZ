extends SceneTree
# Exercise the actual motion and audio players, including the touch shortcut.
const DT=1./60.
var errors:=0
func check(ok:bool,label:String):
    if not ok:
        push_error(label)
        errors+=1

func _initialize():
    run.call_deferred()

func run():
    var game=load("res://Tour.tscn").instantiate()
    var p=game.get_node("Visitor")
    p.set_meta("click_to_play",true)
    root.add_child(game)
    p.set_physics_process(false)
    p.set_process_input(false)
    p.set_process_unhandled_input(false)
    await physics_frame
    var laugh=p.effects.belly_laugh
    var lift=p.effects.rise_chime
    for pair in [[laugh,"belly_laugh"],[lift,"Aces"]]:
        var path="res://sfx/"+pair[1]+".wav"
        var channel=pair[0]
        check(ResourceLoader.exists(path) and channel.stream==load(path),path)
        print(pair[1]," ",channel.stream.resource_path," seconds=",channel.stream.get_length()," rate=",channel.stream.mix_rate," sha256=",digest(channel.stream.data))
    check(laugh.bus==p.acoustics.bus and lift.bus==&"Master","audio buses")
    p.emote("laugh")
    check(laugh.playing and not p.effects.tumble.playing and not lift.playing,"laugh only")
    check(is_equal_approx(laugh.pitch_scale,1.) and is_equal_approx(laugh.volume_db,-5.5),"laugh mix")
    p.cancel_action()
    check(not laugh.playing,"stop laugh")
    p.jet=true
    p.position=Vector3(0,58,-62)
    p.rotation.y=0.
    if p.touch:p.touch.send(KEY_T)
    else:p.start_spiral()
    check(p.spiraling,"start spiral")
    var start:=-1
    for i in 175:
        await physics_frame
        p.drive(DT,Vector3.ZERO,false)
        p.update_view(DT)
        if lift.playing and start<0:
            start=i
            check(p.floating_pose and not p.spiraling and p.get_real_velocity().y>0,"start on ascent")
    check(start>=137 and start<145 and lift.playing,"hover timing")
    check(is_equal_approx(lift.pitch_scale,1.) and is_equal_approx(lift.volume_db,-6.),"hover mix")
    await physics_frame
    p.drive(DT,Vector3.FORWARD,false)
    p.update_view(DT)
    check(not lift.playing and not p.floating_pose,"stop on movement")
    print("ActionAudio touch=",p.touch!=null," start=",start," errors=",errors)
    game.queue_free()
    await process_frame
    quit(errors)

func digest(bytes:PackedByteArray):
    var ctx=HashingContext.new()
    ctx.start(HashingContext.HASH_SHA256)
    ctx.update(bytes)
    return ctx.finish().hex_encode()
