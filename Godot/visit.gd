extends CharacterBody3D

@onready var eye: Camera3D = $Eye
@onready var campus = $"../Campus"
@onready var avatar = $Yellow
var touch
var third_person := true
var orbit_distance := 3.38
var follow_length := 3.38
var probe := PhysicsShapeQueryParameters3D.new()
var fly := false
var hud: Label
var marker: Label
var display_time:=0.
var near_door: Node3D
const SOUTH_GATE:=Vector3(-5.15,.13,16.3)
var keys=preload("res://controls.gd").new()
var activities=preload("res://activities.gd").new()
var photo_mode=preload("res://photo_mode.gd").new()
var panels=preload("res://menus.gd").new()
const SOCIAL={"wave":2.28,"cheer":2.4,"bow":1.88,"dance":4.6}

# Emit once per target at the end of a jab. Gameplay can subscribe for damage.
signal punch_hit(target:Node3D, direction:Vector3)
var punch_query:=PhysicsShapeQueryParameters3D.new()
var action := ""
var elapsed := 0.0
var fist := -1.0
var queued := false
var last_space := -1000
var jet := false
const CRUISE_SPEED := 15.0
const BOOST_SPEED := 32.0
const FOLD_DESCENT := 5.4
var throttle := 0.0
var dash_time := 0.0
var boost := 0.0
var lens_delta := 0.0
const SPIRAL_DURATION := 2.30
const SPIRAL_SPEED := 52.0
const SPIRAL_RADIUS := 1.85
var spiral_offset := Vector3.ZERO
var spiral := 0.0
var spiraling := false
var floating_pose := false
var rise_glow:=preload("res://rise_glow.gd").new()
const HOVER_DURATION := 1.65
const HOVER_RISE := 1.6 / 3.0 # One third of Sunbean's standing height.
var pose_blend := 0.0
var orbit_blend := 0.0
var saved_pitch := 0.0

func reset_pose_view() -> void:
    rise_glow.stop()
    if orbit_blend>0:
        eye.rotation=Vector3(saved_pitch,0,0)
    orbit_blend=0.0
    floating_pose=false
    pose_blend=0.0

func start_spiral() -> void:
    if not jet or fly or spiraling or action!="":
        return
    spiral=0.0
    floating_pose=false
    spiraling=true
    play_fx("swing",-12.0,.72)

func spiral_power() -> float:
    return smoothstep(.02,.20,spiral)*(1.0-smoothstep(.52,.97,spiral))

# Normalised time. Match angular velocity at both joins so the second
# revolution flows directly into a third that takes twice as long.
func spiral_turns(t:float) -> float:
    if t < .16:
        var entry:=clampf((t-.04)/.12,0.0,1.0)
        return (.06/.21)*entry*entry
    if t < .52:
        return (t-.10)/.21
    var remaining:=clampf((.94-t)/.42,0.0,1.0)
    return 3.0-remaining*remaining

func spiral_target() -> Vector3:
    var radius:=SPIRAL_RADIUS*smoothstep(0.0,.12,spiral)*(1.0-smoothstep(.84,1.0,spiral))
    var angle:=TAU*spiral_turns(spiral)
    return (global_basis.x*cos(angle)+Vector3.UP*sin(angle))*radius

func end_spiral() -> void:
    spiral_offset=Vector3.ZERO
    spiral=0.0
    spiraling=false

func clear_boost() -> void:
    reset_pose_view()
    end_spiral()
    dash_time=0.0
    throttle=0.0
    boost=0.0
    lens_delta=0.0

var low := false
var ctrl_latch := false
var roll_direction:=Vector3.ZERO
var effects := {}
var foot := 0
var weather:=preload("res://weather.gd").new()
var shoes=preload("res://shoe_audio.gd").new()
const LOAD_TIME=.075
var jump_load:=0.0
var fall_time:=0.0
var last_contact:=""
var wet_bank:Array[AudioStream]=[]
var last_step:=""
var ascent_started:=false
var swimming:=false
var immersion:=0.
var swim_age:=0.
var dive_depth:=0.
var surfacing:=false
var acoustics=preload("res://room_audio.gd").new()
var notice:=""
var spray:=CPUParticles3D.new()

func setup_spray() -> void:
    var drop:=SphereMesh.new()
    drop.radial_segments=6
    drop.rings=3
    drop.radius=.008
    drop.height=.024
    var mat:=StandardMaterial3D.new()
    mat.albedo_color=Color(.64,.81,.86,.66)
    mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
    mat.roughness=.135
    drop.material=mat
    spray.mesh=drop
    spray.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    spray.emitting=false
    spray.one_shot=true
    spray.lifetime=.51
    spray.explosiveness=.94
    spray.amount=46
    spray.direction=Vector3.UP
    spray.spread=48.
    spray.gravity=Vector3.DOWN*9.81
    spray.scale_amount_min=.42
    spray.scale_amount_max=1.21
    spray.emission_shape=CPUParticles3D.EMISSION_SHAPE_SPHERE_SURFACE
    spray.emission_sphere_radius=.42
    add_child(spray)
    spray.top_level=true

func splash(entry:bool) -> void:
    spray.global_position=global_position
    if entry:
        spray.emission_shape=CPUParticles3D.EMISSION_SHAPE_SPHERE_SURFACE
    else:
        # The two wrists, projected onto the surface at the catch.
        var contacts:=PackedVector3Array()
        for hand in ["Hand.L","Hand.R"]:
            var point:Vector3=avatar.rig.to_global(avatar.rig.get_bone_global_pose(avatar.joint[hand]).origin)
            contacts.append((point-global_position)*Vector3(1,0,1))
        spray.emission_points=contacts
        spray.emission_shape=CPUParticles3D.EMISSION_SHAPE_POINTS
    spray.initial_velocity_min=1.14 if entry else .72
    spray.initial_velocity_max=3.0 if entry else 1.66
    spray.restart()

func set_swimming(active:bool) -> void:
    if active==swimming:return
    swimming=active
    swim_age=0.
    if active:
        surfacing=false
        cancel_action()
        shoes.stop()
        crouch_shape(false)
        fall_time=0.
        velocity.y=0.
        effects.water0.stream=wet_bank[2]
        play_fx("water0",-2.,.82)
        splash(true)
    $Hull.shape.height=.72 if active else 1.72
    $Hull.position.y=$Hull.shape.height*.5+.005

func update_dive(dt:float,down:bool) -> void:
    if not down:surfacing=false
    var available:=maxf(0.,weather.basins.depth(global_position)-1.29) if swimming else 0.
    var target:=minf(1.94,available) if down and not surfacing else 0.
    dive_depth=move_toward(dive_depth,target,dt*(1.45 if target>dive_depth else (4.8 if surfacing or jet else 1.85)))
    if swimming:dive_depth=minf(dive_depth,available)

func update_swim(dt:float) -> void:
    if not swimming and immersion<=0.:return
    swim_age+=dt
    immersion=move_toward(immersion,1. if swimming else 0.,dt*(3.25 if swimming else 4.7))
    var travel:=get_real_velocity()
    var h:=Vector2(travel.x,travel.z)
    var pace:=clampf(h.length()/2.95,0.,1.)
    var wake:=Vector4(global_position.x,global_position.z,immersion*(1.-smoothstep(.05,.87,dive_depth)),pace)
    weather.water.set_shader_parameter("swimmer",wake)
    weather.water.set_shader_parameter("direction",h.normalized())
    weather.water.set_shader_parameter("entry_age",swim_age if swimming else 10.)
    weather.foliage[0].set_shader_parameter("swimmer",wake)
func stroke_sound(velocity_flat:Vector3):
    if not swimming or dive_depth>=.36 or not avatar.stroke_event:return
    var pace:=clampf(velocity_flat.length()/2.95,0.,1.)
    if pace<=.08:return
    splash(false)
    foot+=1
    effects.water0.stream=wet_bank[foot%4]
    play_fx("water0",-13.+5.*pace,randf_range(.79,1.08))

func clear_swim() -> void:
    set_swimming(false)
    dive_depth=0.
    surfacing=false
    immersion=0.
    weather.water.set_shader_parameter("swimmer",Vector4.ZERO)
    weather.foliage[0].set_shader_parameter("swimmer",Vector4.ZERO)
    effects.water0.stop()

func setup_foley() -> void:
    shoes.setup(self,weather.SURFACES+["snow"])
    for i in 4:wet_bank.append(load("res://sfx/water"+str(i)+".wav"))

func ankle_at(side:float)->Vector3:
    var sole:Vector3=avatar.rig.get_bone_global_pose(avatar.joint["Foot.L" if side>0 else "Foot.R"]).origin
    var at:Vector3=avatar.rig.to_global(sole)
    at.y=global_position.y
    return at

func footfall(run:bool,side:=0.,event:="",force:=1.) -> void:
    var at:=ankle_at(side) if side!=0. else global_position
    last_step=weather.surface_at(at)
    if weather.seasons.snow>.16 and is_on_floor() and not (jet or fly or swimming):
        var forward:=Vector3(sin(avatar.facing),0,cos(avatar.facing))
        if side!=0.:
            if weather.tracks.stamp(weather,at,forward,side,force):last_step="snow"
        elif event=="land" or event=="push":
            for foot_side in [-1.,1.]:
                if weather.tracks.stamp(weather,ankle_at(foot_side),forward,foot_side,force):last_step="snow"
    last_contact=event if event!="" else ("run" if run else "walk")
    var gain:float=-14.0 if low else (-4.0 if run else -7.0)
    if event=="push":gain=-8.
    if event=="land":gain=-3.
    gain+=linear_to_db(clampf(force,.22,1.19))
    shoes.play(at,last_step,last_contact,gain,side)
    if weather.saturation>.04 and weather.exposed(at) and last_step not in ["grass","water","snow"]:
        effects.water0.stream=wet_bank[foot%4]
        play_fx("water0",gain-5.+linear_to_db(minf(1.,weather.saturation*1.6)),randf_range(.9,1.14))
    foot+=1
var clear_query := PhysicsShapeQueryParameters3D.new()

func sound_setup() -> void:
    for id in ["swing","belly_laugh","takeoff","tumble","water0","rise_chime"]:
        var a := AudioStreamPlayer.new()
        # Bind the same recordings on desktop and Android when packaged.
        var clip:String=id
        if id=="rise_chime" and ResourceLoader.exists("res://sfx/Aces.wav"):
            clip="Aces"
        elif id=="belly_laugh" and not ResourceLoader.exists("res://sfx/belly_laugh.wav"):
            clip="tumble"
        a.stream=load("res://sfx/"+clip+".wav")
        a.name=id
        add_child(a)
        effects[id]=a
    var glove:=SphereShape3D.new()
    glove.radius=0.31
    punch_query.shape=glove
    punch_query.collide_with_areas=true
    punch_query.exclude=[get_rid()]
    clear_query.shape=$Hull.shape.duplicate()
    clear_query.exclude=[get_rid()]
    $Hull.shape=$Hull.shape.duplicate()

func play_fx(id:String, db:float, pitch:=1.0) -> void:
    var channel:AudioStreamPlayer=effects[id]
    channel.pitch_scale=pitch
    channel.volume_db=db
    channel.play()

func cancel_action() -> void:
    jump_load=0.
    avatar.preload_knees=0.
    effects["belly_laugh"].stop()
    action=""
    queued=false
    elapsed=0.0

func start_action(id:String) -> void:
    if fly or swimming or action=="roll" or spiraling:
        return
    if id=="punch" and action=="punch":
        queued=true
        return
    if id=="laugh" and action=="laugh":
        cancel_action()
        return
    if id=="roll" and (jet or not is_on_floor()):
        return
    cancel_action()
    action=id
    if id=="punch":
        avatar.facing=rotation.y+PI
        fist=-fist
        play_fx("swing",-7.5,randf_range(0.94,1.08))
    if id=="laugh":
        avatar.facing=rotation.y
        play_fx("belly_laugh",-5.5)
    if id=="roll":
        roll_direction=Vector3(velocity.x,0,velocity.z).normalized()
        avatar.facing=atan2(roll_direction.x,roll_direction.z)
        ctrl_latch=true
        play_fx("tumble",-6.0)

func space_pressed() -> void:
    if fly or action=="roll":
        return
    var now:=Time.get_ticks_msec()
    if touch==null and now-last_space<=350 and not low:
        toggle_wings()
    else:
        single_jump(now)

func toggle_wings():
    if not (fly or low or action=="roll"):
        jet=not jet
        last_space=-1000
        cancel_action()
        eye.fov-=lens_delta
        clear_boost()
        if jet:
            third_person=true
            eye.fov=63.0
            velocity.y=11.8 if immersion>.0 or swimming else 5.4
            play_fx("takeoff",-7.0)
        else:
            # Drop on the second tap, even during the automatic ascent.
            # The wings fold visually while the capsule is already falling.
            velocity=Vector3.DOWN*maxf(FOLD_DESCENT,-velocity.y)

func single_jump(now:int):
    last_space=now
    if swimming and dive_depth>.05:
        surfacing=true
    elif swimming:
        set_swimming(false)
        velocity.y=5.68
    elif is_on_floor() and not jet and not low:
        cancel_action()
        jump_load=LOAD_TIME

func crouch_shape(down:bool) -> void:
    if low==down:
        return
    if not down:
        clear_query.transform=Transform3D(Basis.IDENTITY,global_position+Vector3.UP*0.884)
        if not get_world_3d().direct_space_state.intersect_shape(clear_query,1).is_empty():
            return
    low=down
    $Hull.shape.height=1.30 if low else 1.72
    $Hull.position.y=$Hull.shape.height*0.5+0.005

func drive(dt:float,wish:Vector3,sprint:bool) -> void:
    set_swimming(not jet and velocity.y<=.05 and global_position.y<=.16 and weather.swimmable(global_position))
    if action=="punch" and elapsed<0.145 and elapsed+dt>=0.145:
        var forward:=Vector3(sin(avatar.facing),0,cos(avatar.facing))
        var glove_center:=global_position+Vector3.UP*(0.78 if low else 1.15)+forward*0.75+forward.cross(Vector3.UP)*fist*0.09
        punch_query.transform=Transform3D(Basis.IDENTITY,glove_center)
        var seen:={}
        for hit in get_world_3d().direct_space_state.intersect_shape(punch_query,16):
            if not seen.has(hit.collider):
                seen[hit.collider]=true
                punch_hit.emit(hit.collider,forward)
    elapsed+=dt
    if action=="punch" and elapsed>=0.39:
        var again:=queued
        cancel_action()
        if again:
            start_action("punch")
    if action=="laugh" and elapsed>=3.24 or action=="roll" and elapsed>=0.68:
        cancel_action()
    if action in SOCIAL and (elapsed>=SOCIAL[action] or not wish.is_zero_approx()):cancel_action()
    var ctrl:=keys.down(KEY_CTRL)
    if swimming and ctrl:ctrl_latch=true
    if not ctrl:
        ctrl_latch=false
    var ducking:=ctrl and not swimming and not ctrl_latch and not jet and action!="laugh"
    crouch_shape(ducking or action=="roll")
    var idle_flight:=jet and wish.is_zero_approx() and held(KEY_W)==0 and held(KEY_SPACE)==0 and held(KEY_Q)==0 and not ctrl and action==""
    if not idle_flight:
        floating_pose=false
    var motion:=global_basis*wish
    var speed:=4.95 if sprint else 1.68
    if low:
        speed=1.13
    if spiraling:
        spiral=minf(1.0,spiral+dt/SPIRAL_DURATION)
        # Ramp into the current heading. A tap carries the entire manoeuvre.
        var forward:Vector3=-global_basis.z
        var entry:=smoothstep(0.0,.16,spiral)
        var release:=smoothstep(.82,1.0,spiral)
        motion=motion.lerp(forward,entry*(1.0-release))
    if not jet or motion.length_squared()<.01 or action!="":
        dash_time=0.0
    var thrust:=jet and (sprint or dash_time>0 or spiraling) and motion.length_squared()>.01 and action==""
    dash_time=maxf(0,dash_time-dt)
    throttle=move_toward(throttle,1.0 if thrust else 0.0,dt*(4.3 if thrust else 5.2))
    if action=="roll":
        motion=roll_direction
        speed=4.45+2.4*sin(PI*elapsed/0.68)
    elif action=="laugh" or action in SOCIAL:
        speed=0.0
    elif action=="punch":
        speed*=0.34
    elif jet:
        speed=lerpf(CRUISE_SPEED,BOOST_SPEED,smoothstep(0.0,1.0,throttle))
        speed=lerpf(speed,SPIRAL_SPEED,spiral_power())
    if swimming:speed=2.95 if sprint else 1.52
    var desired:=Vector2(motion.x,motion.z)*speed
    if not jet and action=="":
        var brake:=wish.is_zero_approx()
        var accel:=18.0 if sprint else 13.5
        if brake:accel=21.
        if not is_on_floor():accel=3.2 if brake else 6.8
        if swimming:accel=4.1 if brake else 5.7
        desired=Vector2(velocity.x,velocity.z).move_toward(desired,dt*accel)
    velocity.x=desired.x
    velocity.z=desired.y
    if jump_load>0.:
        if low or jet or not is_on_floor():
            jump_load=0.
            avatar.preload_knees=0.
        else:
            jump_load=maxf(0.,jump_load-dt)
            avatar.preload_knees=smoothstep(0.,LOAD_TIME,LOAD_TIME-jump_load)
            if jump_load==0.:
                velocity.y=4.28
                # Keep normal jump height on land and along a bridge. A jump
                # aimed over the water must also clear the taller canal rail.
                if global_position.y<.24 and not motion.is_zero_approx() and weather.swimmable(global_position+motion.normalized()*1.2):
                    velocity.y=5.84
                footfall(false,0.,"push")
    if jet:
        var climb:=held(KEY_SPACE)-float(ctrl or keys.down(KEY_Q))
        if global_position.y>580.0:
            climb=minf(0.0,climb)
        velocity.y=move_toward(velocity.y,climb*(BOOST_SPEED if sprint else CRUISE_SPEED)*0.81,dt*(58.0 if climb!=0 else 95.0))
    else:
        velocity.y=maxf(velocity.y-12.8*dt,-57.0)
    var downward:=-velocity.y
    if floating_pose and dt>0:
        # Use the same eased progress for the capsule and camera orbit.
        var previous:=smoothstep(0.0,1.0,orbit_blend)
        orbit_blend=minf(1.0,orbit_blend+dt/HOVER_DURATION)
        var lift:=HOVER_RISE*(smoothstep(0.0,1.0,orbit_blend)-previous)
        velocity.y=minf(maxf(0,580.0-global_position.y),lift)/dt
    # Sweep the entire capsule along the helix. Keep the orbital component
    # out of climb control and facing, including when steering during a turn.
    if spiraling:
        var travel:=velocity
        var offset:=spiral_target()
        velocity+=(offset-spiral_offset)/dt
        var blocked:=move_and_slide()
        velocity=travel
        spiral_offset=offset
        if blocked:
            for i in get_slide_collision_count():
                var normal:=get_slide_collision(i).get_normal()
                if velocity.dot(normal)<0.0:
                    velocity=velocity.slide(normal)
        if blocked or spiral>=1.0:
            floating_pose=not blocked and idle_flight
            if floating_pose:
                saved_pitch=eye.rotation.x
                third_person=true
            end_spiral()
    else:
        move_and_slide()
    # At the seam of the deck and the rail, contact recovery may push the
    # capsule below the common water collision plane.
    if global_position.y<.052 and weather.basins.sample_water(global_position).b>.5:
        global_position.y=.065
    if not jet and velocity.y<=.05 and global_position.y<=.16 and weather.swimmable(global_position):
        set_swimming(true)
    update_dive(dt,ctrl or keys.down(KEY_Q))
    if jet or swimming:
        fall_time=0.
    elif not is_on_floor():
        fall_time+=dt
    else:
        if fall_time>.085 and downward>1.5:
            var impact:=clampf((downward-1.)/3.2,.26,1.18)
            avatar.land(impact)
            footfall(false,0.,"land",impact)
        fall_time=0.
    var actual:=velocity if spiraling else get_real_velocity()
    var target:=smoothstep(CRUISE_SPEED,BOOST_SPEED,Vector2(actual.x,actual.z).length()) if jet else 0.0
    boost=lerpf(boost,target,1.0-exp(-dt*15.0))
    if boost<.001 and target==0:
        boost=0
    if global_position.y < -4.0:
        spawn_gate()

var contact:=Decal.new()

func setup_contact():
    var radial=GradientTexture2D.new()
    radial.fill=GradientTexture2D.FILL_RADIAL
    radial.fill_from=Vector2(.5,.5)
    radial.fill_to=Vector2(1.,.5)
    radial.gradient=Gradient.new()
    radial.gradient.offsets=PackedFloat32Array([0.,.39,1.])
    radial.gradient.colors=PackedColorArray([Color(.018,.014,.012,.42),Color(.03,.025,.02,.25),Color(0,0,0,0)])
    contact.texture_albedo=radial
    contact.cull_mask=1
    contact.size=Vector3(1.12,.95,.86)
    contact.normal_fade=.8
    contact.position.y=-.045
    add_child(contact)

func _ready() -> void:
    if not has_meta("staged_start"):
        prepare_player()

# Boot calls this after the entire Visitor subtree has entered the tree.
# Non-mobile callers keep their synchronous _ready path.
func prepare_player(progress:=Callable(), prepared:Resource=null):
    setup_contact()
    setup_spray()
    add_child(rise_glow)
    rise_glow.setup(avatar)
    sound_setup()
    add_child(weather)
    if progress.is_valid():await progress.call("读取地形和水域",81)
    await weather.setup(campus,self,progress,prepared)
    if progress.is_valid():await progress.call("准备脚步和环境声",88)
    setup_foley()
    acoustics.setup(self,shoes.channels,effects)
    var f := SystemFont.new()
    f.font_names = PackedStringArray(["Microsoft YaHei UI","Microsoft YaHei","SimHei","Noto Sans CJK SC"])
    for i in range(2):
        var l := Label.new()
        $HUD.add_child(l)
        var bg := StyleBoxFlat.new()
        bg.bg_color = Color(0.038,0.083,0.124,0.86)
        bg.set_corner_radius_all(7)
        bg.content_margin_left = 17
        bg.content_margin_right = 17
        bg.content_margin_top = 10
        bg.content_margin_bottom = 10
        l.add_theme_stylebox_override("normal",bg)
        l.add_theme_font_override("font",f)
        l.add_theme_font_size_override("font_size",17 if i==0 else 21)
        l.position = Vector2(24,get_viewport().get_visible_rect().size.y-110.0 if i==0 else 24)
        if i==0:
            l.set_anchors_preset(Control.PRESET_BOTTOM_LEFT, false)
            hud = l
        else:
            marker = l
    # Scripted scene checks must never grab the user's desktop cursor.
    if not OS.has_feature("android") and DisplayServer.get_name()!="headless" and get_tree().get_script()==null:
        set_meta("click_to_play",true)
    var camera_ball := SphereShape3D.new()
    camera_ball.radius=0.152
    probe.shape=camera_ball
    probe.exclude=[get_rid()]
    if progress.is_valid():await progress.call("应用画质设置",89)
    keys.setup(self)
    if progress.is_valid():await progress.call("准备触控和菜单",90)
    var layer:=CanvasLayer.new()
    layer.layer=12
    add_child(layer)
    layer.add_child(panels)
    panels.setup(self,keys)
    add_child(activities)
    activities.setup(self)
    $HUD.add_child(photo_mode)
    photo_mode.setup(self,f)
    if OS.has_feature("android") or "--touch-preview" in OS.get_cmdline_user_args():
        if has_meta("click_to_play"):remove_meta("click_to_play")
        touch=preload("res://touch_controls.gd").new()
        var pad_layer=CanvasLayer.new()
        pad_layer.layer=10
        add_child(pad_layer)
        pad_layer.add_child(touch)
        marker.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
        marker.grow_horizontal=Control.GROW_DIRECTION_BOTH
        marker.position.y=28
        touch.setup(self,f)
        hud.hide()
    spawn_gate()

func _exit_tree() -> void:
    shoes.stop()
    acoustics.close()
    for channel in effects.values():
        channel.stop()

func spawn_gate():
    clear_swim()
    cancel_action()
    clear_boost()
    fall_time=0.
    shoes.stop()
    jet=false
    fly=false
    last_space=-1000
    global_position=SOUTH_GATE
    rotation.y=-.012
    eye.rotation=Vector3(-.054,0,0)
    third_person=true
    velocity=Vector3.ZERO
    eye.fov=63.
    avatar.reset_face(rotation.y+PI)
    avatar.visible=true
    avatar.show_body(true)
    follow_length=orbit_distance
    eye.position=Vector3.UP*1.34+eye.basis.z*orbit_distance
    contact.visible=true
    notice="南门口    点击画面开始" if has_meta("click_to_play") else "南门口"
    marker.text=notice
    display_time=2.2
    near_door=null

func emote(id:String):
    if fly or swimming or spiraling or action=="roll" or (jet and id in SOCIAL):
        notice="请先回到地面再做这个动作"
        display_time=2.1
        return
    if not third_person:
        third_person=true
        eye.fov=63.
        lens_delta=0.
    start_action(id)
    if id in SOCIAL:
        avatar.facing=rotation.y
        velocity.x=0.
        velocity.z=0.

func _unhandled_input(e: InputEvent) -> void:
    if has_meta("click_to_play"):
        if e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT and get_window().has_focus() and DisplayServer.get_name()!="headless":
            remove_meta("click_to_play")
            Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
            display_time=0.
        return
    if panels.visible:return
    if photo_mode.active or photo_mode.pending:
        photo_mode.consume(e)
        return
    if activities.consume(e):return
    if photo_mode.consume(e):return
    if e is InputEventMouseMotion and (touch!=null or Input.mouse_mode==Input.MOUSE_MODE_CAPTURED):
        var gain:float=.000023*keys.options.sensitivity
        rotate_y(-e.relative.x*gain)
        if orbit_blend>0:
            saved_pitch=clampf(saved_pitch-e.relative.y*gain,-1.55,1.55)
        else:
            eye.rotation.x=clampf(eye.rotation.x-e.relative.y*gain,-1.55,1.55)
    if e is InputEventMouseButton and e.pressed:
        if touch==null and Input.mouse_mode!=Input.MOUSE_MODE_CAPTURED and DisplayServer.get_name()!="headless":
            Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
            return
        if e.button_index==MOUSE_BUTTON_WHEEL_UP:orbit_distance=maxf(2.21,orbit_distance-.3)
        if e.button_index==MOUSE_BUTTON_WHEEL_DOWN:orbit_distance=minf(5.75,orbit_distance+.3)
    if (e is InputEventKey or e is InputEventMouseButton) and e.pressed and not e.is_echo():
        var shifted:bool=keys.down(KEY_SHIFT) or (e.shift_pressed and keys.bindings[KEY_SHIFT]==KEY_SHIFT)
        match keys.action(e):
            KEY_ESCAPE:panels.present(0)
            KEY_M:panels.present(3)
            KEY_SEMICOLON:panels.present(2)
            -3:panels.present(1,true)
            -1:start_action("punch")
            -2:start_action("laugh")
            KEY_BACKSLASH:
                keys.set_option("quality",2 if weather.balanced else 0)
                notice="流畅画质" if weather.balanced else "精细画质"
                display_time=2.
            KEY_K:
                if not shifted:
                    weather.toggle()
                    notice=weather.seasons.NAMES[weather.seasons.selected]+" · "+panels.sky_label(weather.preset)
                    if not weather.raining:notice+="    积雪逐渐消融" if weather.seasons.selected==3 else "    地面逐渐干燥"
                    display_time=2.2
            KEY_T:
                if shifted:start_spiral()
            KEY_V:
                if not fly:
                    reset_pose_view()
                    third_person=not third_person
                    display_time=0
                    lens_delta=0.0
                    eye.fov=63.0 if third_person else 72.0
            KEY_SHIFT:
                if jet and not fly:
                    dash_time=.34
            KEY_CTRL:
                if not fly and not jet and not ctrl_latch and sprinting() and Vector2(velocity.x,velocity.z).length()>3.1:
                    start_action("roll")
            KEY_TAB:
                clear_swim()
                cancel_action()
                fall_time=0.
                clear_boost()
                avatar.wings.reset()
                jet=false
                last_space=-1000
                eye.fov = 72.0
                fly = not fly
                if not fly and third_person:
                    eye.fov=63.0
                velocity = Vector3.ZERO
            KEY_H:
                $HUD.visible = not $HUD.visible
            KEY_E:
                if not fly:
                    campus.toggle(near_door)
            KEY_SPACE:
                space_pressed()

func held(k: Key) -> float:
    if keys.down(k):return 1.
    match k:
        KEY_W:return maxf(0.,-keys.stick.y)
        KEY_S:return maxf(0.,keys.stick.y)
        KEY_A:return maxf(0.,-keys.stick.x)
        KEY_D:return maxf(0.,keys.stick.x)
    return 0.

func sprinting()->bool:
    return keys.down(KEY_SHIFT) or keys.stick.length()>.87

func _physics_process(dt: float) -> void:
    if panels.visible:return
    if has_meta("click_to_play") and DisplayServer.get_name()!="headless" and not activities.editor.visible:
        marker.visible=true
        marker.text="点击画面继续" if display_time<=0 else notice
        return
    if photo_mode.active:
        photo_mode.step(dt)
        return
    if activities.tick(dt):return
    var v := Vector3(held(KEY_D)-held(KEY_A),0.0,held(KEY_S)-held(KEY_W)).normalized()
    var sprint:=sprinting()
    if fly:
        var free := eye.global_basis*v + Vector3.UP*(held(KEY_SPACE)-held(KEY_Q))
        global_position += free.normalized()*(55.0 if sprint else 15.0)*dt
        global_position.y = clampf(global_position.y,0.15,760)
    else:
        drive(dt,v,sprint)
    update_view(dt)
    if activities.court.flying:activities.court.aim_camera()
    adjust_distance()
    display_time -= dt
    var refresh:=Engine.get_physics_frames()%6==0
    if refresh:campus.set_player_room(global_position,fly)
    if refresh or (touch==null and hud.text.is_empty()):
        near_door = campus.closest_door(global_position+Vector3.UP) if not fly else null
        if touch!=null:
            marker.text=notice
            marker.visible=display_time>0.
            return
        var mode:="步行"
        if low:mode="蹲行"
        elif sprint and v.length_squared()>0:mode="奔跑"
        if action!="":mode="动作"
        if jet:mode="飞行"
        if swimming:mode="潜泳" if dive_depth>.42 else "游泳"
        if fly:mode="自由镜头"
        var move_keys:PackedStringArray=[keys.title(KEY_W),keys.title(KEY_A),keys.title(KEY_S),keys.title(KEY_D)]
        var motion:String="".join(move_keys)
        if motion.length()>4:motion=" / ".join(move_keys)
        var detail:String=keys.title(KEY_SHIFT)+" 加速    "+keys.title(KEY_SPACE)+" 跳跃 / 双击展翅"
        if jet or fly:detail=keys.title(KEY_SPACE)+" 上升    "+keys.title(KEY_Q)+" 下降    "+(keys.title(KEY_TAB)+" 返回" if fly else keys.title(KEY_SHIFT)+"+"+keys.title(KEY_T)+" 螺旋冲刺")
        if swimming:detail=keys.title(KEY_CTRL)+" / "+keys.title(KEY_Q)+" 按住下潜    "+keys.title(KEY_SPACE)+" 上浮 / 跃出    "+keys.title(KEY_SHIFT)+" 加速"
        hud.text=mode+"    "+motion+" 移动    "+detail+"    "+keys.title(KEY_V)+" 视角\nEsc 设置    长按"+keys.title(-3)+" 动作    "+keys.title(KEY_SEMICOLON)+" 四季天气    "+keys.title(KEY_M)+" 传送    "+keys.title(KEY_H)+" 隐藏    "+keys.title(KEY_P)+" 摄影"
        if near_door:
            marker.text=keys.title(KEY_E)+("   关门" if near_door.get_meta("open") else "   开门")
        elif display_time>0:marker.text=notice
        marker.visible=near_door!=null or display_time>0
var last_height := -100.0
func adjust_distance() -> void:
    var height := global_position.y
    eye.near = clampf((height-31.0)*0.008,0.045,3.5) if fly else 0.045
    if absf(height-last_height)<2.0:
        return
    last_height = height
    if weather.phone:weather.phone.shadow_distance(height)
    else:campus.get_node("Sun").directional_shadow_max_distance = clampf(height*2.42,139.0,1150.0)


func update_view(dt:float) -> void:
    if floating_pose and not ascent_started and orbit_blend>0 and get_real_velocity().y>0:
        play_fx("rise_chime",-6.,1.)
        ascent_started=true
    elif not floating_pose and ascent_started:
        effects.rise_chime.stop()
        ascent_started=false
    avatar.visible=not fly
    update_swim(dt)
    acoustics.advance(self,dt,immersion)
    contact.visible=not fly and immersion<.1
    if fly:
        eye.position=Vector3(0,1.61,0)
        return
    if jet or lens_delta>0.0:
        var widen:=boost*(9.0 if third_person else 5.0)+spiral_power()*(5.0 if third_person else 2.0)
        eye.fov=eye.fov-lens_delta+widen
        lens_delta=widen
    pose_blend=move_toward(pose_blend,1.0 if floating_pose else 0.0,dt/(.77 if floating_pose else .34))
    if floating_pose or orbit_blend>0:
        if not floating_pose:
            orbit_blend=move_toward(orbit_blend,0.0,dt/.76)
        var arc:=smoothstep(0,1,orbit_blend)
        eye.rotation=Vector3(lerpf(saved_pitch,.21,arc),PI*arc,0)
    var walk:=velocity if spiraling else get_real_velocity()
    walk.y=0.0
    var grounded:=is_on_floor() and not jet and not swimming
    var submerged:=smoothstep(.0,1.1,dive_depth)
    avatar.step(dt,walk,grounded,velocity.y,low and action!="roll",jet,action,elapsed,fist,boost,spiral,TAU*spiral_turns(spiral),smoothstep(0,1,pose_blend),smoothstep(.18,1.0,orbit_blend),immersion,submerged)
    if activities.court.throw_age<.48 and grounded and action=="":
        var age:float=activities.court.throw_age
        avatar.shoot(1.-smoothstep(.17,.48,age),smoothstep(0.,.125,age))
    avatar.position.y-=dive_depth
    stroke_sound(walk)
    if avatar.foot_event and dt>0.0:
        var run:=walk.length()>3.1
        footfall(run,avatar.contact_side,"",smoothstep(.1,1.5,walk.length())*.55+.45)
    var drop:float=avatar.duck*0.39+immersion*(1.17 if not third_person else .68)+dive_depth
    if not third_person:
        avatar.show_body(false)
        eye.position=Vector3(0,1.61-drop,0)
        return
    var pivot:=Vector3(0,1.26-drop-.19*boost,0)
    pivot.y-=.69*submerged
    var framing:=smoothstep(0,1,orbit_blend)
    # Let the character rise in the frame while the camera swings around.
    pivot.y-=HOVER_RISE*framing
    var back:=eye.basis.z
    probe.transform=Transform3D(Basis.IDENTITY,to_global(pivot))
    var preferred:float=orbit_distance+avatar.wings.spread*.48+boost*.34
    # Track the centre line, sweeping the actual diagonal from the avatar
    # to the camera so walls still shorten the boom during the manoeuvre.
    preferred=lerpf(preferred,maxf(2.65,3.5/eye.get_viewport().get_visible_rect().size.aspect()),framing)
    preferred+=1.35*spiral_offset.length()/SPIRAL_RADIUS
    var distance:=lerpf(follow_length,preferred,1.0-exp(-10.0*dt))
    var boom:=back*distance-global_basis.inverse()*spiral_offset
    if immersion>0.:
        if dive_depth>.01:
            boom.y=clampf(boom.y,-.33,maxf(.12,dive_depth*.48))
        else:boom.y=maxf(boom.y,.19-pivot.y)
    probe.motion=global_basis*boom
    var hit:=get_world_3d().direct_space_state.cast_motion(probe)
    var fraction:=maxf(0.0,hit[0]-.025/boom.length()) if hit[0]<1.0 else 1.0
    if dive_depth>.01:
        fraction=weather.basins.clip_boom(to_global(pivot),global_basis*boom)
    follow_length=distance*fraction
    var clear_view:=follow_length>lerpf(.68,1.64,submerged)
    avatar.show_body(clear_view)
    eye.position=pivot+boom*fraction if clear_view else Vector3(0,1.56-drop,0)
    if floating_pose and clear_view and orbit_blend>0:
        var source:Vector3=avatar.wings.to_global(Vector3(0,1.096,-.225))
        rise_glow.follow(eye,source,smoothstep(0.0,.64,orbit_blend))
    elif rise_glow.visible:
        rise_glow.stop()













func update_view_for_seat(amount:float,seat:Vector3):
    var base:=global_position.lerp(seat,amount)
    var pivot:=base+Vector3.UP*1.26
    if not third_person:
        avatar.show_body(false)
        eye.global_position=base+Vector3.UP*1.55
        return
    var boom:=eye.global_basis.z*minf(orbit_distance,2.25)+Vector3.UP*.26
    probe.transform=Transform3D(Basis.IDENTITY,pivot)
    probe.motion=boom
    var hit:=get_world_3d().direct_space_state.cast_motion(probe)
    var can_see:=hit[0]>.33
    avatar.show_body(can_see)
    eye.global_position=pivot+boom*maxf(0.,hit[0]-.016) if can_see else base+Vector3.UP*1.55
