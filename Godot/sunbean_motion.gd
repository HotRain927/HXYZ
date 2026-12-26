extends Node3D

# The imported character faces +Z. Work in its model axes, then rotate each
# bend into the local axes of that joint, leaving the skin's rest pose intact.
@onready var rig: Skeleton3D = $Sunbean/Skeleton3D
var joint := {}
var rest := {}
var phase := .72
var contact_side:=0.
var preload_knees:=0.
var impact_age:=1.
var impact_strength:=0.
var gait_speed:=0.
var lead:=1.
var clock := 0.0
var stroke:=0.
var stride := 0.0
var airborne := 0.0
var facing := 0.0

# Shape keys affect only the eye caps and the original smile line.
var face:MeshInstance3D
var lids:=-1
var grin:=-1
var blink_time:=-2.4
var blink_rng:=RandomNumberGenerator.new()
var expression:=0.
var stroke_event:=false
var swim_speed:=0.
var recovery:=0.
var mouth: Node3D
var jaw: Node3D
var duck := 0.0
var flight := 0.0
var foot_event := false
var wings := preload("res://feather_wings.gd").new()
var casters: Array[GeometryInstance3D]=[]
var shadow_only:=false

func show_body(show_mesh:bool):
    if shadow_only==(not show_mesh):return
    shadow_only=not show_mesh
    for part in casters:
        part.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY if shadow_only else GeometryInstance3D.SHADOW_CASTING_SETTING_ON

func _ready() -> void:
    blink_rng.randomize()
    wings.name = 'IvoryWings'
    rig.add_child(wings)
    mouth=Node3D.new()
    rig.add_child(mouth)
    jaw=Node3D.new()
    mouth.add_child(jaw)
    jaw.position=Vector3(0,1.392,0.194)
    lip(Vector3.ZERO,Vector3(0.086,0.061,0.023),Color("3a1220"))
    lip(Vector3(0,0.029,0.014),Vector3(0.066,0.012,0.01),Color("fff6d9"))
    lip(Vector3(0,-0.031,0.012),Vector3(0.05,0.021,0.013),Color("ef6167"))
    mouth.visible=false
    for part in find_children("*","MeshInstance3D",true,false):
        if part.mesh is ArrayMesh and part.mesh.get_blend_shape_count()>0:
            face=part
            lids=face.find_blend_shape_by_name("Blink")
            grin=face.find_blend_shape_by_name("Grin")
        part.layers=2
        part.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON
        casters.append(part)
    for i in rig.get_bone_count():
        joint[rig.get_bone_name(i)] = i
        rest[i] = rig.get_bone_global_rest(i).basis.get_rotation_quaternion()

func animate_face(dt:float,joy:float,relax:float,squint:float):
    if not face or lids<0 or grin<0:return
    blink_time+=dt
    if blink_time>.188:
        blink_time=-blink_rng.randf_range(2.65,5.15)
    var blink:=smoothstep(0.,.057,blink_time)*(1.-smoothstep(.085,.188,blink_time))
    var close:=maxf(relax,maxf(.74*joy,.27*squint))
    expression=lerpf(expression,close,1.-exp(-dt*14.))
    face.set_blend_shape_value(lids,lerpf(expression,1.,blink))
    var smile:=maxf(.5*relax,joy)
    face.set_blend_shape_value(grin,lerpf(face.get_blend_shape_value(grin),smile,1.-exp(-dt*10.)))

func lip(at:Vector3, dims:Vector3, tint:Color) -> void:
    var layer:=MeshInstance3D.new()
    var m:=SphereMesh.new()
    m.radius=1.0
    m.height=2.0
    m.radial_segments=24
    m.rings=12
    layer.mesh=m
    var mat:=StandardMaterial3D.new()
    mat.albedo_color=tint
    layer.material_override=mat
    jaw.add_child(layer)
    layer.position=at
    layer.scale=dims

func pose(bone: String, pitch: float, yaw := 0.0, roll := 0.0) -> void:
    var i: int = joint[bone]
    var ref: Quaternion = rest[i]
    var delta := Quaternion.from_euler(Vector3(pitch,yaw,roll))
    var change := ref.inverse()*delta*ref
    rig.set_bone_pose_rotation(i, (rig.get_bone_rest(i).basis.get_rotation_quaternion()*change).normalized())

func reset_face(angle: float) -> void:
    facing=angle
    rotation=Vector3(0,angle-get_parent().rotation.y,0)
    airborne=0.0
    stride=0.0
    phase=.72
    gait_speed=0.
    preload_knees=0.
    impact_age=1.
    impact_strength=0.
    recovery=0.
    blink_time=-blink_rng.randf_range(1.4,3.6)
    expression=0.
    if face and grin>=0 and lids>=0:
        face.set_blend_shape_value(grin,0.)
        face.set_blend_shape_value(lids,0.)
    stroke=0.
    swim_speed=0.
    stroke_event=false
    foot_event=false
    rotation.x=0.0
    mouth.visible=false
    duck=0.0
    flight=0.0
    position=Vector3.ZERO
    wings.reset()
    rig.reset_bone_poses()


func aim_limb(bone: String, turn: Quaternion, weight: float) -> void:
    var idx: int = joint[bone]
    var ref: Quaternion = rest[idx]
    var q := rig.get_bone_rest(idx).basis.get_rotation_quaternion()*ref.inverse()*turn*ref
    rig.set_bone_pose_rotation(idx,rig.get_bone_pose_rotation(idx).slerp(q.normalized(),weight).normalized())

# Aim both segments in chest coordinates. Forearm compensates for shoulder swing.
func arms(side:float, elbow:Vector3, hand:Vector3, weight:float, shoulder:=Quaternion.IDENTITY) -> void:
    var suffix := ".L" if side>0 else ".R"
    var a := Quaternion(Vector3(0.116*side,-0.249,0.034).normalized(),elbow.normalized())
    var b := Quaternion(Vector3(0.007*side,-0.228,0.106).normalized(),hand.normalized())
    aim_limb("UpperArm"+suffix,shoulder.inverse()*a,weight)
    aim_limb("Forearm"+suffix,a.inverse()*b,weight)

# Vertical clearance sampled from the skinned mesh every 1/24 of a roll.
const ROLL_LIFT = [0.0,0.017,0.043,0.057,0.070,0.084,0.094,0.061,0.215,0.358,0.401,0.315,0.150,-0.031,-0.132,-0.163,-0.165,-0.172,-0.141,-0.041,0.025,0.045,0.032,0.011,0.0]
func roll_lift(u:float)->float:
    var x:=u*24.0
    var j:=mini(23,int(x))
    return cubic_interpolate(ROLL_LIFT[j],ROLL_LIFT[j+1],ROLL_LIFT[maxi(j-1,0)],ROLL_LIFT[mini(j+2,24)],x-j)

func land(strength:float):
    impact_age=0.
    impact_strength=strength
    phase=.04 if lead>0. else .54

# Forward and vertical lengths from the Sunbean skeleton in its rest pose.
# Solve in the sagittal plane, retaining the original sideways leg spacing.
const UPPER=.24596
const LOWER=.19334
func plant(suffix:String,cycle:float,support:float,length_m:float,run:float,weight:float,drop:float,blend:float):
    var swing_time=clampf((cycle-support)/(1.-support),0.,1.)
    var span=length_m*support
    var travel=span*(.5-minf(cycle/support,1.))
    var heel=lerpf(.17,.045,run)
    var toe=lerpf(.53,.92,run)
    var pitch=-heel*(1.-smoothstep(0.,support*.22,cycle))+toe*smoothstep(.68*support,support,cycle)
    var lift=0.
    if cycle>support:
        var u=swing_time
        var arc=sin(PI*u)
        # Back swing, knee recovery and retraction just before touchdown.
        travel=-.5*span+span*smoothstep(.04,.94,u)-.044*sin(TAU*u)
        pitch=lerpf(toe,-heel,smoothstep(.13,.85,u))
        lift=arc*arc*lerpf(.082,.205,run)
    pitch*=weight
    var roll_height=maxf(0.,.19*sin(pitch)-.099*(1.-cos(pitch)))
    var height=.106+roll_height+lift*weight
    var hip=rig.get_bone_global_pose(joint["Thigh"+suffix]).origin
    var z=-.054+weight*travel-hip.z
    var down=hip.y-drop-height
    var bend=acos(clampf((down*down+z*z-UPPER*UPPER-LOWER*LOWER)/(2.*UPPER*LOWER),-.995,.999))
    var thigh=-atan2(z,down)-atan2(LOWER*sin(bend),UPPER+LOWER*cos(bend))-.0831
    var knee=bend-.0937
    var hips=rig.get_bone_global_pose(joint["Hips"]).basis.get_rotation_quaternion()
    aim_limb("Thigh"+suffix,hips.inverse()*Quaternion(Vector3.RIGHT,thigh),blend)
    aim_limb("Shin"+suffix,Quaternion(Vector3.RIGHT,knee),blend)
    aim_limb("Foot"+suffix,Quaternion(Vector3.RIGHT,pitch-thigh-knee),blend)
    aim_limb("Toes"+suffix,Quaternion(Vector3.RIGHT,-pitch*.68),blend)

func step(dt:float,move:Vector3,grounded:bool,vertical:float,low:bool,flying:bool,act:String,t:float,hand_side:float,boost:=0.0,spiral:=0.0,bank_angle:=0.0,hover:=0.0,hand_sweep:=0.0,swim:=0.0,dive:=0.0) -> void:
    clock+=dt
    var speed:=move.length()
    swim_speed=lerpf(swim_speed,smoothstep(.08,2.95,speed)*swim,1.-exp(-9.*dt))
    var pace:=swim_speed
    var last_stroke:=stroke
    stroke=fposmod(stroke+dt*(3.4+pace*4.25),TAU) if swim>0. else 0.
    stroke_event=swim>.6 and last_stroke<1.48 and stroke>=1.48
    gait_speed=move_toward(gait_speed,speed,dt*19.)
    var run:=smoothstep(1.75,4.75,gait_speed)
    var duration:float={"wave":2.28,"cheer":2.4,"dance":4.6,"bow":1.88}.get(act,0.)
    var gesture:=smoothstep(0.,.29,t)*(1.-smoothstep(duration-.32,duration,t)) if duration>0. else 0.
    var beat:=sin(TAU*t*1.32)
    var dancing:=gesture if act=="dance" else 0.
    var bow:=gesture if act=="bow" else 0.
    var rolling:=act=="roll"
    var laugh:=act=="laugh"
    var punching:=act=="punch"
    if duration==0. and speed>0.08 and not rolling and not laugh and not punching:
        facing=lerp_angle(facing,atan2(move.x,move.z),1.0-exp(-16.0*dt))
    var u:=clampf(t/0.68,0,1) if rolling else 0.0
    var tuck:=smoothstep(0.0,0.24,u)*(1.0-smoothstep(0.69,1.0,u))
    var tilt:=TAU*smoothstep(0.072,0.925,u)
    var ha:=smoothstep(0.0,0.17,t)*(1.0-smoothstep(2.89,3.24,t)) if laugh else 0.0
    var pulse:=sin(t*TAU*5.0+0.54*sin(t*5.0))
    var bend:=smoothstep(1.12,1.73,t)*(1.0-smoothstep(2.21,2.74,t))
    var punch:=smoothstep(0.0,0.068,t)*(1.0-smoothstep(0.265,0.39,t)) if punching else 0.0
    var reach:=smoothstep(0.054,0.143,t)*(1.0-smoothstep(0.173,0.32,t))
    flight=move_toward(flight,1.0 if flying else 0.0,dt*5.0)
    airborne=move_toward(airborne,0.0 if grounded or flying else 1.0,dt*10.0)
    duck=move_toward(duck,1.0 if low else 0.0,dt*6.5)
    impact_age+=dt
    if not grounded:preload_knees=move_toward(preload_knees,0.,dt*12.)
    # Knees absorb the impact first. The shoulders follow, then settle
    # back into the gait while the foot targets stay on the floor.
    var weight:=clampf(impact_strength,0.,1.)
    var peak:=.054+.04*weight
    var finish:=.21+.14*weight
    var settle:=impact_strength*smoothstep(0.,peak,impact_age)*(1.-smoothstep(peak,finish,impact_age))
    recovery=weight*smoothstep(.105,.235,impact_age)*(1.-smoothstep(.235,.46,impact_age))
    if not grounded:
        settle=0.
        recovery=0.
    var joy:=maxf(ha,gesture*(.42 if act=="bow" else .88))
    animate_face(dt,joy,hover,maxf(settle,maxf(boost,dive)))
    var compression:=clampf(settle+preload_knees,0.,1.1)
    var active:=speed>.14 and grounded and not flying and not rolling and not laugh
    if active and stride==0. and impact_age>.3:phase=.72
    stride=move_toward(stride,clampf(speed/1.1,0,1) if active else 0.0,dt*8.)
    var length_m:=lerpf(1.25,2.52,run)-duck*.372
    var support:=lerpf(.535,.25,run)+duck*.061
    var previous:=phase
    if active:phase=fposmod(phase+dt*minf(speed,5.2)/length_m,1.)
    var crossed:=phase<previous or (previous<.5 and phase>=.5)
    foot_event=active and crossed and impact_age>.105 and preload_knees==0.
    if crossed:contact_side=1. if phase<.5 else -1.
    if grounded and impact_age>.24:lead=1. if phase>.50 else -1.
    var wt:=(0.0 if rolling else stride)*(1.0-airborne)*(1.0-flight)*(1.0-duck*0.52)
    var angle:=TAU*phase
    var swing:=cos(angle+.46*run)*wt
    var falling:=smoothstep(-1.6,3.85,-vertical)
    var gather:=airborne*(1.-.82*falling)*(1.-swim)
    var folded:=maxf(duck,tuck)+ha*bend*0.31
    var hip:=clampf(folded,0,1)
    var nod:=ha*(-0.31+0.79*bend+0.067*pulse)
    var roll_axis:=0.68
    # Rotate only the visual model about its centre. The capsule and camera stay upright.
    var lean:=boost*flight
    var coil:=smoothstep(.0,.16,spiral)*(1.0-smoothstep(.64,1.0,spiral))
    var yaw:float=facing-get_parent().rotation.y
    var pitch:=lerpf(tilt+.67*lean,1.21,coil)
    pitch=lerpf(pitch,.22+.897*pace+.041*sin(stroke),swim)
    pitch=lerpf(pitch,1.31+.073*sin(stroke),dive)
    basis=Basis(Vector3.UP,yaw)*Basis(Vector3.FORWARD,bank_angle)*Basis(Vector3.RIGHT,pitch)
    roll_axis+=.21*coil
    var gait_drop:=lerpf(.046+.040*cos(2.*angle-.24),.044+.061*cos(2.*angle-1.23),run)*wt
    var rise:=.004-gait_drop+.022*airborne-.23*hip+flight*lerpf(.039,.009,hover)*sin(clock*4.1)-compression*.125
    if rolling:
        rise+=roll_lift(u)
    rise-=swim*(1.015-.105*pace-.026*cos(stroke))
    position=Vector3.UP*(roll_axis+rise)-basis.y*roll_axis
    position.x+=.102*dancing*beat
    position.y+=.049*dancing*absf(beat)
    pose("Hips",-hip*0.095,-swing*0.103,sin(angle)*wt*.047)
    pose("Spine",wt*(.07+run*.19)+.012*sin(clock*2.4)+hip*.51+tuck*.31+nod*.63+flight*.32-.39*hover+.23*compression-.065*recovery+.08*gather+.59*bow,swing*.208-punch*hand_side*.29*reach,-.06*wt*sin(angle)+.18*dancing*beat)
    pose("Chest",nod*0.39+hip*0.17+0.014*sin(clock*2.43),-swing*0.055-punch*hand_side*0.17*reach,ha*0.047*sin(t*7.5))
    pose("Neck",-0.038*wt+ha*(-0.21+0.36*bend)-duck*0.3+tuck*0.28-0.2*flight-.53*lean-.26*coil+.09*hover-swim*(.18+.59*pace))
    pose("Head",-.13*compression+.046*recovery+.27*bow-.09*dancing-0.032*wt-0.012*sin(clock*2.43)+ha*(0.055*pulse-0.1)+0.29*tuck,-0.065*swing)
    for d: float in [1.0,-1.0]:
        var suffix := ".L" if d>0 else ".R"
        var s:=swing*d
        var knee:=gather*(.98-.15*d*lead)+hip*2.09+flight*(.48+.16*d)
        var thigh:=-s*.5-knee*.44-gather*(.17+.59*d*lead)-tuck*.39+flight*(.47+.14*d)-.14*lean
        knee=lerpf(knee,.15+.045*d,coil)
        thigh=lerpf(thigh,.16-.052*d,coil)
        knee=lerpf(knee,.13,hover)
        thigh=lerpf(thigh,-.08,hover)
        pose("Thigh"+suffix,thigh,0.0,(hip*.11-.34*hover-.29*coil)*d)
        pose("Shin"+suffix,knee,0,-.14*d*(hover+coil))
        pose("Foot"+suffix,-(thigh+knee)*0.91+0.14*airborne+0.78*flight-.25*hover, .23*d*(hover+coil))
        pose("Toes"+suffix,0.)
        # Release the bent supporting leg progressively through takeoff.
        var lock:=1. if grounded else 1.-smoothstep(0.,1.,airborne)
        if lock>0. and not rolling and flight<.01 and not flying:
            plant(suffix,fposmod(phase+(.5 if d<0 else 0.),1.),support,length_m,run,wt,-rise,lock)
        pose("UpperArm"+suffix,s*(.46+.32*run)+.031*sin(clock*2.43)-.34*hip+.56*compression-.19*recovery-.52*gather+.39*gather*d*lead,0,d*(.049*stride+.54*airborne+1.29*flight+hip*.26))
        pose("Forearm"+suffix,-.13*wt-run*.76*wt-.41*gather-.76*hip)
        pose("Hand"+suffix,0.052*s-.29*hover,-.64*d*hover)
        if hover>0:
            # Keep both arms open and let the wrists settle as the camera arrives.
            var elbow:=Vector3(.215*d,lerpf(-.122,-.185,hand_sweep),.022)
            var wrist:=Vector3(.223*d,lerpf(-.058,-.129,hand_sweep),.077)
            arms(d,elbow,wrist,hover)
        if lean>0:
            arms(d,Vector3(.22*d,-.13,-.17),Vector3(.09*d,-.15,-.21),lean)
        pose("Clavicle"+suffix,0)
        if coil>0:
            # Local +X is the character's left. Reach through the slow final turn.
            var reach_weight:=smoothstep(.0,.135,spiral)*(1.0-smoothstep(.76,.99,spiral))
            if d>0:
                var shoulder:=Quaternion.from_euler(Vector3(0,.55,.01))
                aim_limb("Clavicle.L",shoulder,reach_weight)
                arms(d,Vector3(.047,-.237,-.129),Vector3(-.118,-.208,-.067),reach_weight,shoulder)
                pose("Hand.L",-.22*reach_weight,0,-.18*reach_weight)
            else:
                var raised:=Quaternion(Vector3.BACK,-.71)
                aim_limb("Clavicle.R",raised,reach_weight)
                arms(d,Vector3(.036,.258,.046),Vector3(.193,.205,.028),reach_weight,raised)
        if tuck>0:
            arms(d,Vector3(0.026*d,-0.16,0.24),Vector3(-0.19*d,0.127,0.14),tuck)
        if ha>0:
            arms(d,Vector3(0.027*d,-0.157+0.022*pulse,0.22),Vector3(-0.174*d,-0.042+0.026*pulse,0.182),ha)
        var extension:=reach if d==hand_side else 0.0
        if punch>0:
            arms(d,Vector3(0.07*d,-0.181,0.155).lerp(Vector3(-0.023*d,0.015,0.28),extension),Vector3(-0.086*d,0.209,0.113).lerp(Vector3(-0.044*d,0.015,0.245),extension),punch)
        if gesture>0.:
            if act=="wave" and d<0:
                arms(d,Vector3(-.235,.12,.07),Vector3(.14*sin(t*11.),.235,.064),gesture)
                pose("Hand"+suffix,0.,0.,.4*sin(t*11.+.42)*gesture)
            elif act=="cheer":
                arms(d,Vector3(.16*d,.20+.055*beat,.04),Vector3(.05*d,.24,.08),gesture)
            elif act=="dance":
                arms(d,Vector3(.21*d,.16*beat*d,.12),Vector3(.11*d,.19*cos(t*8.)*d,.17),gesture)
                pose("Thigh"+suffix,-.36*maxf(0.,beat*d)*gesture)
                pose("Shin"+suffix,.48*maxf(0.,beat*d)*gesture)
            elif act=="bow":
                arms(d,Vector3(.056*d,-.255,.14),Vector3(-.084*d,-.14,.16),gesture)
        if swim>.0:
            # Breaststroke. Keep the hands in front of the chest during
            # recovery, draw up the heels on the pull and kick into the glide.
            var cycle:=stroke/TAU
            var catch:=smoothstep(.07,.35,cycle)
            var insweep:=smoothstep(.35,.62,cycle)
            var extend:=smoothstep(.59,.88,cycle)
            var broad:=catch-insweep
            var pull:=insweep-extend
            var scull:=sin(stroke)
            var elbow:=Vector3(d*(.14+.07*scull),-.18,.13+.05*cos(stroke))
            var palm:=Vector3(d*(.075+.11*scull),-.15,.17)
            var reach_arm:=Vector3(d*(.063+.19*broad+.048*pull),.24-.17*broad-.325*pull,.145-.06*broad+.06*pull)
            var reach_hand:=Vector3(d*(-.11+.22*broad-.075*pull),.226-.23*broad-.176*pull,.163+.044*broad-.074*pull)
            arms(d,elbow.lerp(reach_arm,pace),palm.lerp(reach_hand,pace),swim)
            var kick:=smoothstep(.21,.53,cycle)-smoothstep(.56,.79,cycle)
            var whip:=smoothstep(.47,.62,cycle)-smoothstep(.64,.86,cycle)
            var tread:=.5+.5*sin(stroke*d)
            aim_limb("Hand"+suffix,Quaternion.from_euler(Vector3(-.36*broad,d*(.49*broad-.21*pull),0)),swim)
            aim_limb("Thigh"+suffix,Quaternion.from_euler(Vector3(lerpf(-.43*tread,-.49*kick,pace),0,d*(.17+.25*whip))),swim)
            aim_limb("Shin"+suffix,Quaternion.from_euler(Vector3(lerpf(.29+.62*tread,.09+1.19*kick,pace),0,-.21*d*whip)),swim)
            aim_limb("Foot"+suffix,Quaternion.from_euler(Vector3(.37-.58*kick,.36*d*whip,0)),swim)
        pose("Fingers"+suffix,0.43*punch,0.0,-1.38*d*punch)
        pose("Thumb"+suffix,-0.55*punch)
    mouth.visible=ha>0.03
    if mouth.visible:
        var head:int=joint["Head"]
        mouth.transform=rig.get_bone_global_pose(head)*rig.get_bone_global_rest(head).affine_inverse()
        jaw.scale=Vector3(0.8+ha*0.2,ha*(0.81+0.23*pulse),1.0)
    if flying or wings.visible:
        var chest:int=joint["Chest"]
        wings.animate(dt,flying,speed,rig.get_bone_global_pose(chest)*rig.get_bone_global_rest(chest).affine_inverse(),spiral,hover)

# Layer the stool and shot poses on top of idle breathing and facial motion.
func sit(u:float):
    position.y+=.027*u-.092*sin(u*PI)
    aim_limb("Spine",Quaternion(Vector3.RIGHT,.055),u)
    for d:float in [-1.,1.]:
        var side:=".L" if d>0. else ".R"
        aim_limb("Thigh"+side,Quaternion.from_euler(Vector3(-1.51,0.,.16*d)),u)
        aim_limb("Shin"+side,Quaternion(Vector3.RIGHT,1.30),u)
        aim_limb("Foot"+side,Quaternion(Vector3.RIGHT,.21),u)
        arms(d,Vector3(.057*d,-.229,.086),Vector3(-.055*d,-.04,.26),u)

func shoot(u:float,extension:float):
    for d:float in [-1.,1.]:
        arms(d,Vector3(.015*d,lerpf(-.015,.227,extension),.243),
            Vector3(-.135*d,.22,.103+.066*extension),u)
        aim_limb("Hand"+(".L" if d>0. else ".R"),Quaternion(Vector3.RIGHT,extension*.73),u)
