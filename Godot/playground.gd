extends Node3D

var player
var hoops: Array[Vector3]=[]
var basket:=Vector3.ZERO
var charging:=false
var charge:=0.
var ball:=MeshInstance3D.new()
var flying:=false
var origin:=Vector3.ZERO
var launch:=Vector3.ZERO
var shot_time:=0.
var hit:=false
var checked:=false
var made:=0
var attempts:=0
var result:=""
var result_time:=0.
var meter:=ColorRect.new()
var cursor:=ColorRect.new()
var focus_angle:=0.
var previous_pitch:=0.
var throw_age:=10.
var speaker:=AudioStreamPlayer3D.new()
var audio:={}
var bounces:=0
var shot_view:=0.

func setup(p):
    player=p
    for key in ["net","rim","bounce"]:
        audio[key]=load("res://sfx/court_"+key+".wav")
    speaker.unit_size=5.0
    speaker.max_distance=28.
    add_child(speaker)
    for west in [true,false]:
        for x in ([-187.,-205.4,-223.8,-242.2] if west else [190.,210.,230.,250.]):
            for y in ([74.,109.,152.,187.,222.] if west else [35.,70.,105.]):
                for end in [-1,1]:hoops.append(Vector3(x,3.11,-y-end*12.23))
    var shell:=SphereMesh.new()
    shell.radius=.12
    shell.height=.24
    shell.radial_segments=32
    shell.rings=18
    var rubber:=ShaderMaterial.new()
    rubber.shader=preload("res://basketball.gdshader")
    shell.material=rubber
    ball.mesh=shell
    add_child(ball)
    ball.hide()
    meter.color=Color("132737")
    meter.size=Vector2(252,16)
    player.get_node("HUD").add_child(meter)
    var good:=ColorRect.new()
    good.color=Color("69d8ad")
    good.size=Vector2(40,12)
    good.position=Vector2(106,2)
    meter.add_child(good)
    cursor.size=Vector2(4,24)
    cursor.position.y=-4
    meter.add_child(cursor)
    meter.hide()

func find_line(here:Vector3)->bool:
    if flying or here.y>.28 or absf(here.x)<182. or absf(here.x)>255.:return false
    for i in hoops.size():
        var hoop:=hoops[i]
        var span:=Vector2(hoop.x-here.x,hoop.z-here.z)
        if absf(span.x)>2.35 or not (absf(span.y)>=2.85 and absf(span.y)<6.2):continue
        # The post is behind the board. Only shoot from the court side.
        if (i%2==0)!=(span.y>0.):continue
        basket=hoop
        return true
    return false

func start():
    if charging or flying:return
    charge=0.
    elapsed_charge=0.
    charging=true
    result_time=0.
    player.velocity=Vector3.ZERO
    player.last_space=-1000
    previous_pitch=player.eye.rotation.x
    focus_angle=atan2(player.position.x-basket.x,player.position.z-basket.z)
    bounces=0
    shot_view=0.
    ball.show()
    meter.show()
    hold(0.)

var elapsed_charge:=0.
func hold(dt:float):
    elapsed_charge+=dt
    charge=1.-absf(1.-fmod(elapsed_charge/1.22,2.))
    player.rotation.y=lerp_angle(player.rotation.y,focus_angle,1.-exp(-dt*13.))
    player.eye.rotation.x=lerpf(player.eye.rotation.x,.082,1.-exp(-dt*9.))
    player.avatar.facing=player.rotation.y+PI
    player.update_view(dt)
    player.avatar.shoot(1.,0.)
    ball.global_position=player.global_position+Vector3.UP*1.405-player.global_basis.z*.43
    meter.position=player.get_viewport().get_visible_rect().size*Vector2(.5,.5)+Vector2(-126,72)
    cursor.position.x=charge*248.
    shot_view=1.-exp(-elapsed_charge*11.)
    aim_camera()

func aim_camera():
    if not player.third_person or shot_view<=.001:return
    # Look past the shooting shoulder. The line and rim stay in view.
    player.eye.position=player.eye.position.lerp(Vector3(1.22,1.60,3.26),shot_view)

func sound_at(where:Vector3,clip:String,gain:float):
    speaker.position=where
    speaker.stream=audio[clip]
    speaker.pitch_scale=randf_range(.97,1.03)
    speaker.volume_db=gain
    speaker.play()

func cancel():
    if charging:
        player.eye.rotation.x=previous_pitch
        shot_view=0.
        charging=false
        meter.hide()
        ball.hide()

func release():
    if not charging:return
    charging=false
    meter.hide()
    flying=true
    checked=false
    attempts+=1
    origin=ball.global_position
    var aim:=basket-origin
    var delta:=Vector2(aim.x,aim.z).length()
    var error:=(charge-.5)*1.20
    var duration:=.93+delta*.067
    var horizontal:=Vector3(aim.x,0,aim.z).normalized()
    launch=horizontal*((delta+error)/duration)+Vector3.UP*((aim.y+4.905*duration*duration)/duration)
    shot_time=0.
    throw_age=0.
    hit=false

func step(dt:float):
    result_time-=dt
    if charging:
        hold(dt)
        return
    if not flying:return
    if shot_view>0.:
        if player.jet or player.fly or player.velocity.length_squared()>1.5 or throw_age>1.36:
            var was:=shot_view
            shot_view=move_toward(shot_view,0.,dt*3.8)
            if not player.jet and not player.fly:
                player.eye.rotation.x+=(previous_pitch-.082)*(was-shot_view)
    shot_time+=dt
    throw_age+=dt
    var last:=ball.global_position
    var pos:=origin+launch*shot_time+Vector3.DOWN*4.905*shot_time*shot_time
    ball.rotate_x(5.5*dt)
    if not checked and last.y>=basket.y and pos.y<basket.y:
        checked=true
        var cross:=last.lerp(pos,(last.y-basket.y)/(last.y-pos.y))
        hit=cross.distance_to(basket)<.10
        if hit:
            made+=1
            sound_at(basket,"net",-5.)
        else:sound_at(basket,"rim",-10.)
        result=("命中！" if hit else "力量不足" if charge<.5 else "力量偏大")+"    %d / %d"%[made,attempts]
        result_time=1.62
        if not hit:
            origin=cross
            launch=Vector3(-launch.x*.44,2.,-launch.z*.44)
            shot_time=0.
            pos=cross
    if pos.y<.215:
        pos.y=.215
        if bounces<3:sound_at(pos,"bounce",-7.-bounces*4.)
        bounces+=1
        origin=pos
        launch=Vector3(launch.x*.52,absf(launch.y-9.81*shot_time)*.53,launch.z*.52)
        shot_time=0.
    ball.global_position=pos
    if throw_age>3.35:
        flying=false
        ball.hide()
