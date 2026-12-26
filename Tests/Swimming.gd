extends SceneTree
var errors:=0
var p
var out=OS.get_cmdline_user_args()
func ck(label,ok):
    print(label," ",ok)
    if not ok:errors+=1
func _initialize():
    run.call_deferred()
func key(id):
    var k=InputEventKey.new()
    k.pressed=true
    k.keycode=id
    p._unhandled_input(k)
func ticks(n,dir=Vector3.ZERO,fast=false):
    for i in n:
        await physics_frame
        p.drive(1./60.,dir,fast)
        p.update_view(1./60.)
func shot(label):
    if out.is_empty():return
    for i in 9:await process_frame
    await RenderingServer.frame_post_draw
    ck(label,root.get_texture().get_image().save_png(out[0]+"/"+label+".png")==OK)
func run():
    var fixture=load(get_script().resource_path.get_base_dir().path_join("VisitorFixture.gd"))
    var game=fixture.create(fixture)
    root.add_child(game)
    p=game.get_node("Visitor")
    p.set_physics_process(false)
    p.set_process_unhandled_input(false)
    p.get_node("HUD").visible=false
    p.weather.set_physics_process(false)
    await physics_frame
    for loc in [Vector3(-106,.1,-236),Vector3(-467,.1,-190),Vector3(-48.75,.1,-156),Vector3(4,.1,-66)]:
        ck("dry "+str(loc),not p.weather.swimmable(loc))
    for id in [40,41,42]:
        p.go(id)
        if not out.is_empty():
            for i in 20:await process_frame
        await ticks(26)
        ck("floating "+str(id),p.swimming and p.immersion>.98 and p.last==id and not p.contact.visible)
        await shot("Float"+str(id))
        var start:Vector3=p.position
        await ticks(52,Vector3.FORWARD,true)
        ck("swim "+str(id),p.swimming and start.distance_to(p.position)>1.6 and p.velocity.length()<3.1 and not p.avatar.foot_event)
        await shot("Swim"+str(id))
        key(KEY_V)
        await ticks(2)
        ck("waterline",p.eye.global_position.y>.23 and p.eye.global_position.y<.75)
        await shot("Surface"+str(id))
        key(KEY_V)
    key(KEY_SPACE)
    await ticks(20)
    ck("clear rail",not p.swimming and p.position.y>1.04)
    await ticks(65)
    ck("re-enter",p.swimming)
    p.last_space=-1000
    key(KEY_SPACE)
    key(KEY_SPACE)
    await ticks(12)
    print("ascent ",p.jet," ",p.position)
    ck("flight",p.jet and not p.swimming and p.position.y>.35)
    p.go(40)
    p.position=Vector3(-467,.13,-239.75)
    await ticks(94,Vector3.BACK,true)
    ck("bank entry",p.swimming)
    await ticks(165,Vector3.FORWARD,true)
    print("bank ",p.position)
    ck("bank exit",not p.swimming and p.position.z< -238.5 and p.get_node("Hull").shape.height>1.7)
    p.go(5)
    await ticks(18)
    ck("bridge dry",not p.swimming)
    p.go(40)
    key(KEY_K)
    p.weather.update_weather(32.)
    await ticks(58,Vector3.FORWARD,true)
    p.weather.drops.global_position=p.eye.global_position
    await shot("WetSwim")
    ck("rain",p.swimming and p.weather.drops.visible)
    p.go(2)
    await ticks(14)
    ck("puddle dry feet",not p.swimming and p.immersion==0.)
    print("DONE errors=",errors)
    quit(errors)
