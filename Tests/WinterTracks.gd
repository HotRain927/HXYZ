extends SceneTree
var p
var w
var errors:=0
var checks:=0
const DT=1./60.

func check(ok:bool,label:String):
    checks+=1
    if not ok:
        print("FAIL ",label)
        errors+=1

func _initialize():
    run.call_deferred()

func step(dir:Vector3,sprint:bool):
    await physics_frame
    p.drive(DT,dir,sprint)
    p.update_view(DT)
    w.update_weather(DT)

func run():
    var fixture=load(get_script().resource_path.get_base_dir().path_join("VisitorFixture.gd"))
    var game=fixture.create(fixture)
    game.get_node("Visitor").set_meta("click_to_play",true)
    root.add_child(game)
    p=game.get_node("Visitor")
    p.set_physics_process(false)
    w=p.weather
    w.set_physics_process(false)
    var t=w.tracks
    p.go(2)
    p.rotation.y=0
    p.avatar.reset_face(PI)
    p.position=Vector3(4,.11,-63)
    for i in 18:await step(Vector3.ZERO,false)
    check(p.is_on_floor() and t.marks.is_empty(),"dry plaza")
    w.select(0)
    w.seasons.select(3)
    for i in 82:w.update_weather(.05)
    check(w.seasons.snow>.5 and not w.drops.visible and t.active==0,"clear winter")
    var last_side:=0.
    for sprint in [false,true]:
        var count:=0
        for i in 92:
            var before:int=p.foot
            var old:int=t.active
            await step(Vector3.FORWARD,sprint)
            if p.foot==before:continue
            count+=1
            check(t.active==old+1 and p.last_step=="snow","impact "+str(p.position))
            check("snow_" in p.shoes.last_clip.resource_path,"snow audio")
            if t.active<=old:continue
            var mark:Decal=t.marks[old]
            var side:float=p.avatar.contact_side
            check(side!=last_side and mark.texture_albedo==t.PAD[0 if side>0. else 1],"mirrored left/right")
            check(mark.texture_normal!=null and mark.visible and mark.global_basis.z.z>.95,"forward slope")
            check(mark.global_position.distance_to(p.ankle_at(side))<.18,"projected ankle")
            last_side=side
        print("sprint=",sprint," footprints=",count," floor=",p.position)
        check(count>=3,"stride count")
    for i in 40:await step(Vector3.ZERO,false)
    var still:int=t.active
    for i in 15:await step(Vector3.ZERO,false)
    check(t.active==still,"idle")
    p.last_space=-1000
    p.space_pressed()
    var landed:=false
    for i in 70:
        var prev:int=t.active
        var foot:int=p.foot
        await step(Vector3.ZERO,false)
        if p.foot!=foot and p.last_contact=="land":
            check(t.active==prev+2,"landing pair")
            landed=true
        elif not p.is_on_floor() and foot==p.foot:
            check(t.active==prev,"airborne")
    check(landed,"land event")
    for at in [p.positions[4][0],Vector3(-43,.1,-223),Vector3(-97.,.1,-241.)]:
        check(not t.stamp(w,at,Vector3.FORWARD,1.,1.),"shelter or pond "+str(at))
    check(t.active>0,"test has live marks")
    if t.active>0:
        var mark:Decal=t.marks[0]
        for level in 4:
            w.quality(level)
            var far:float=[12.,18.,24.,32.][level]
            check(mark.distance_fade_enabled and is_equal_approx(mark.distance_fade_begin+mark.distance_fade_length,far),"distance fade")
            p.eye.global_position=mark.global_position+Vector3.RIGHT*(far+.1)
            w.update_weather(.06)
            check(not mark.visible,"cull")
            p.eye.global_position=mark.global_position+Vector3.UP*2.
            w.update_weather(.06)
            check(mark.visible,"return")
        var opacity:=mark.modulate.a
        w.select(4)
        w.update_weather(5.)
        check(mark.modulate.a<opacity and mark.visible,"new snow filling")
        w.update_weather(8.)
        check(not mark.visible and t.active==0,"buried by storm")
    w.select(0)
    w.update_weather(3.)
    for i in 121:
        t.stamp(w,p.global_position,Vector3.RIGHT,1.,1.)
    check(t.marks.size()==96 and t.active==96,"bounded pool")
    w.seasons.select(0)
    w.update_weather(4.)
    check(w.seasons.snow==0. and t.active==0,"thaw")
    for mark in t.marks:check(not mark.visible,"no stale mark")
    p.shoes.stop()
    for channel in p.effects.values():channel.stop()
    await create_timer(.3).timeout
    game.queue_free()
    await process_frame
    await process_frame
    print("WinterTracks checks=",checks," errors=",errors)
    quit(errors)

