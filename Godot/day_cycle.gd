extends Node3D
# Blend from the current state so changing the selection mid-fade is continuous.
const STOPS:=[Vector4(1,0,0,0),Vector4(0,1,0,0),Vector4(0,0,1,0),Vector4(0,0,0,1)]
const ANGLES:=[Vector2(-9,76),Vector2(-34,130),Vector2(-6,283),Vector2(-27,158)]
var season:=Vector4(0,1,0,0)
var selected:=1
var blend:=Vector4(0,1,0,0)
var previous:=blend
var age:=1.
var lamps:Array[SpotLight3D]=[]
var low_lights:Array[OmniLight3D]=[]
var hall_lights:Array[SpotLight3D]=[]
var classrooms:Array[OmniLight3D]=[]
var dining_lights:Array[SpotLight3D]=[]
var gym_lights:Array[SpotLight3D]=[]
var gym_steps:Array[SpotLight3D]=[]
var landing_lights:Array[OmniLight3D]=[]
var gym_fill:Array[OmniLight3D]=[]
var interior_level:=-1.
var lanterns:Array[StandardMaterial3D]=[]
var maps:Array[LightmapGI]=[]
var probes:Array[ReflectionProbe]=[]
var dining_soffits:Array[ShaderMaterial]=[]
var glow:=ShaderMaterial.new()
var power:=0.
var sun:DirectionalLight3D
var env:Environment
var haze:=Color.WHITE

func install(campus:Node3D):
    campus.add_child(self)
    classrooms=campus.room_lamps
    for hall in campus.get_node("Model").get_children():
        if hall.has_meta("dining_soffit"):
            dining_soffits.append(hall.get_meta("dining_soffit"))
    for lamp in campus.find_children("HallLamp*","SpotLight3D",true,false):
        hall_lights.append(lamp)
    # Short-range indirect fill below the two ceiling fittings in each bay.
    for k in [-1.,1.]:
        for cy in [52.,105.,156.,209.]:
            var face:float=k if cy in [52.,156.] else -k
            for f in 4:
                for turn in [false,true]:
                    if f==3 and turn:continue
                    var lamp:=OmniLight3D.new()
                    lamp.position=Vector3(k*62.5+(face*2.81 if turn else 0.),4.*f+(5.39 if turn else 3.43),-cy-(0. if turn else face*5.92))
                    lamp.light_bake_mode=Light3D.BAKE_DISABLED
                    lamp.light_color=Color("fff9ef")
                    lamp.omni_range=5.94
                    lamp.omni_attenuation=1.06
                    lamp.light_specular=.24
                    lamp.distance_fade_enabled=true
                    lamp.distance_fade_begin=14.
                    lamp.distance_fade_length=9.
                    campus.add_child(lamp)
                    landing_lights.append(lamp)
    # A block, ground floor. Keep these lights local to the rooms.
    for room in [Vector2(-329.5,335.5),Vector2(-325.5,335),Vector2(-338.66,335),Vector2(-338.66,345),Vector2(-332,345),Vector2(-325.34,345),Vector2(-332,340),Vector2(-337,340),Vector2(-326,340)]:
        var lamp:=OmniLight3D.new()
        lamp.position=Vector3(room.x,3.3,-room.y)
        lamp.omni_range=5.2
        lamp.omni_attenuation=.85
        lamp.light_color=Color("fffbef")
        lamp.distance_fade_enabled=true
        lamp.distance_fade_begin=14.
        lamp.distance_fade_length=10.
        campus.add_child(lamp)
        landing_lights.append(lamp)
    # Reflected light from the forum ceiling fixtures onto the display wall.
    for gallery_bay in [-22.,-15.,-8.,0.,8.,15.,22.]:
        var light:=OmniLight3D.new()
        light.position=Vector3(gallery_bay,7.38,-182.5)
        light.light_color=Color("fff5e6")
        light.light_bake_mode=Light3D.BAKE_DISABLED
        light.omni_range=5.7
        light.omni_attenuation=.85
        light.light_specular=.17
        light.distance_fade_enabled=true
        light.distance_fade_begin=13.
        light.distance_fade_length=10.
        campus.add_child(light)
        landing_lights.append(light)
    # Downlights over tables, with a shorter row illuminating the serving counters.
    for side in [-1,1]:
        for floor_index in 2:
            for bay in 12:
                for row in 3:
                    var lamp:=SpotLight3D.new()
                    lamp.light_color=Color("fffaf1")
                    lamp.light_bake_mode=Light3D.BAKE_DISABLED
                    lamp.position=Vector3(side*(31.5+8.7*bay),3.6+4.55*floor_index,-287.5-8.5*row)
                    lamp.rotation.x=-PI/2.
                    lamp.spot_range=7.8
                    lamp.spot_angle=72.
                    lamp.spot_attenuation=.63
                    lamp.light_specular=.23
                    lamp.distance_fade_enabled=true
                    lamp.distance_fade_begin=20.
                    lamp.distance_fade_length=14.
                    campus.add_child(lamp)
                    dining_lights.append(lamp)
    # Reflected light from the floor reaches the undersides of the trusses
    # and the last rows. Limit this contribution to indoor meshes.
    const ARENA_LAYER=9
    const COURT_LIFT=4.4
    for part in ["GymTruss","GymSeats","GymStage"]:
        campus.get_node("Model/"+part).set_layer_mask_value(ARENA_LAYER,true)
    # Short-range fills under the landings and along the rear aisle.
    # Lamps fade before they are visible from outside the sports grounds.
    for side in [-1.,1.]:
        # Diffuse return from pale walls inside the enclosed stair and washrooms.
        # Heights here are above ground, including the lower flight below the court.
        for at in [Vector3(29.9,2.55,11.6),Vector3(28.2,4.4,17.96),
                Vector3(28.2,8.72,17.96),Vector3(32.84,2.13,15.28),Vector3(32.84,6.53,15.28)]:
            var reflected:=OmniLight3D.new()
            reflected.position=Vector3(-308.5+at.x,at.y,-36.3-side*at.z)
            reflected.light_color=Color("f9f6f0")
            reflected.light_bake_mode=Light3D.BAKE_DISABLED
            reflected.omni_range=3.3 if at.x>32. else 5.55
            reflected.omni_attenuation=.68
            reflected.light_specular=.07
            reflected.distance_fade_enabled=true
            reflected.distance_fade_begin=11.
            reflected.distance_fade_length=6.
            campus.add_child(reflected)
            gym_fill.append(reflected)
        for spot in [Vector3(28.34,3.9,12.18),Vector3(27.03,6.26,18.83),
                Vector3(28.21,9.72,18.9),Vector3(28.21,9.72,12.),Vector3(32.,10.6,15.6),Vector3(-18,11.25,21.45),
                Vector3(0,11.25,21.45),Vector3(18,11.25,21.45)]:
            var lamp:=SpotLight3D.new()
            lamp.position=Vector3(-308.5+spot.x,spot.y+COURT_LIFT,-36.3-side*spot.z)
            lamp.rotation.x=-PI/2.
            lamp.light_color=Color("fff5e8")
            lamp.light_bake_mode=Light3D.BAKE_DISABLED
            lamp.spot_range=6.1 if spot.y<7. else 9.6
            lamp.spot_angle=63.
            lamp.spot_attenuation=.85
            lamp.light_specular=.18
            lamp.distance_fade_enabled=true
            lamp.distance_fade_begin=16.
            lamp.distance_fade_length=10.
            campus.add_child(lamp)
            gym_steps.append(lamp)
    # Entrance passage, east stair landing and the empty lower floor.
    var bays=[Vector3(0,2.45,12.33),Vector3(0,2.45,15.08),
            Vector3(0,2.45,17.83),Vector3(0,2.45,20.58),Vector3(0,2.45,23.33)]
    for side in [-1.,1.]:
        for height in [3.09-COURT_LIFT,3.09]:
            for v in [15.,18.52]:
                bays.append(Vector3(31.61,height,v*side))
        for xy in [Vector2(28.4,9.2), Vector2(24.9,9.2), Vector2(25.1,5.4),Vector2(22.43,6.52)]:
            bays.append(Vector3(xy.x,2.565,xy.y*side))
    for spot in bays:
        var low:=SpotLight3D.new()
        low.position=Vector3(-308.5+spot.x,spot.y+COURT_LIFT,-36.3-spot.z)
        low.rotation.x=-PI/2.
        low.light_color=Color("fff4e4")
        low.light_bake_mode=Light3D.BAKE_DISABLED
        low.spot_range=3.95
        low.spot_angle=68.
        low.spot_attenuation=.72
        low.light_specular=.08
        low.distance_fade_enabled=true
        low.distance_fade_begin=10.
        low.distance_fade_length=7.
        campus.add_child(low)
        gym_steps.append(low)
    for dx in [-24.,-12.,0.,12.,24.]:
        for dz in [-15.,0.,15.]:
            var pool:=SpotLight3D.new()
            pool.position=Vector3(dx-308.5,4.06,dz-36.3)
            pool.rotation.x=-PI/2.
            pool.light_color=Color("fff6e9")
            pool.light_bake_mode=Light3D.BAKE_DISABLED
            pool.spot_range=11.5
            pool.spot_angle=71.
            pool.light_specular=.1
            pool.distance_fade_enabled=true
            pool.distance_fade_begin=22.
            pool.distance_fade_length=12.
            campus.add_child(pool)
            gym_steps.append(pool)
    # Group the physical ceiling lamps into six pools of direct light.
    for dx in [-18,0,18]:
        for dz in [-6,6]:
            var light:=SpotLight3D.new()
            light.light_color=Color("fafbff")
            light.light_bake_mode=Light3D.BAKE_DISABLED
            light.position=Vector3(-308.5+dx,13.19+COURT_LIFT,-36.3+dz)
            light.rotation.x=-PI/2.
            light.spot_range=21.
            light.spot_angle=67.
            light.spot_angle_attenuation=.57
            light.spot_attenuation=.58
            light.light_specular=.39
            light.distance_fade_enabled=true
            light.distance_fade_begin=53.
            light.distance_fade_length=19.
            campus.add_child(light)
            gym_lights.append(light)
            var bounce:=OmniLight3D.new()
            bounce.light_color=Color("e3f6f5")
            bounce.light_bake_mode=Light3D.BAKE_DISABLED
            bounce.light_cull_mask=1<<(ARENA_LAYER-1)
            bounce.position=Vector3(-308.5+dx,10.1+COURT_LIFT,-36.3+dz*1.36)
            bounce.omni_range=16.3
            bounce.omni_attenuation=.65
            bounce.light_specular=.12
            bounce.distance_fade_enabled=true
            bounce.distance_fade_begin=43.
            bounce.distance_fade_length=16.
            campus.add_child(bounce)
            gym_fill.append(bounce)
    sun=campus.get_node("Sun")
    var world:=campus.get_node("Daylight") as WorldEnvironment
    env=world.environment
    world.camera_attributes=CameraAttributesPractical.new()
    for child in campus.get_children():
        if child is LightmapGI:maps.append(child)
        if child is ReflectionProbe:probes.append(child)
    var sources:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://street_lights.json"))
    var positions:Array=sources.road
    for group in ["bridge","path"]:
        for pair in sources[group]:
            var low:=OmniLight3D.new()
            low.position=Vector3(pair[0],.81 if group=="bridge" else 1.14,pair[1])
            low.light_color=Color("ffcf8d")
            low.light_specular=.46
            low.omni_attenuation=1.6
            low.omni_range=4.45 if group=="bridge" else 3.24
            low.light_bake_mode=Light3D.BAKE_DISABLED
            low.distance_fade_enabled=true
            low.distance_fade_length=12.
            add_child(low)
            low_lights.append(low)
    var batch:=MultiMesh.new()
    batch.transform_format=MultiMesh.TRANSFORM_3D
    batch.mesh=QuadMesh.new()
    batch.instance_count=positions.size()
    for i in positions.size():
        var p:=Vector3(positions[i][0],5.69,positions[i][1])
        batch.set_instance_transform(i,Transform3D(Basis.IDENTITY,p))
        var light:=SpotLight3D.new()
        light.position=p
        light.rotation.x=-PI*.5
        light.light_color=Color("ffcf90")
        light.light_specular=.52
        light.spot_range=15.5
        light.spot_angle=61.
        light.spot_angle_attenuation=1.1
        light.spot_attenuation=1.38
        light.distance_fade_enabled=true
        light.distance_fade_length=24.
        light.light_bake_mode=Light3D.BAKE_DISABLED
        add_child(light)
        lamps.append(light)
    var halos:=MultiMeshInstance3D.new()
    halos.multimesh=batch
    glow.shader=preload("res://lamp_glow.gdshader")
    halos.material_override=glow
    halos.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    halos.extra_cull_margin=3.
    add_child(halos)
    # Soft light under the two covered dining walkways.
    # Match the twelve pendant centres on each north walk in skywalk().
    const BAYS:=12
    const SOUTH:=211.75
    const PITCH:=(283.-SOUTH)/BAYS
    for i in 2*BAYS:
        var loc:=Vector3(-43 if i<BAYS else 43,.093,-SOUTH-PITCH*(i%BAYS+.5))
        var bounce:=OmniLight3D.new()
        bounce.position=loc+Vector3.UP*2.6
        bounce.omni_range=5.7
        bounce.omni_attenuation=.82
        bounce.light_color=Color("ffdeb3")
        bounce.light_bake_mode=Light3D.BAKE_DISABLED
        bounce.light_specular=.21
        bounce.distance_fade_enabled=true
        bounce.distance_fade_length=8.
        add_child(bounce)
        low_lights.append(bounce)
    for point in [Vector3(-329.5,2.9,-330.1),Vector3(-329.5,4.8,-327.2),Vector3(-534.5,5.4,-307)]:
        var entrance:=OmniLight3D.new()
        entrance.position=point
        entrance.omni_range=6.4
        entrance.omni_attenuation=.81
        entrance.light_color=Color("ffe4c7")
        entrance.light_bake_mode=Light3D.BAKE_DISABLED
        entrance.distance_fade_enabled=true
        entrance.distance_fade_length=10.
        add_child(entrance)
        low_lights.append(entrance)
    visible=false

func quality(level:int):
    for lamp in hall_lights:lamp.distance_fade_begin=[10.,14.,17.,22.][level]
    for light in lamps:light.distance_fade_begin=[28.,47.,74.,103.][level]
    for light in low_lights:light.distance_fade_begin=[13.,20.,31.,44.][level]

func select(id:int):
    if id==selected or id<0 or id>=4:return
    previous=blend
    selected=id
    age=0.

func update(dt:float,cover:float,force:bool):
    if age>=1. and not force:return
    age=minf(1.,age+dt/2.45)
    blend=previous.lerp(STOPS[selected],smoothstep(0.,1.,age))
    var morning:=blend.x
    var dusk:=blend.z
    var night:=blend.w
    var low:=morning+dusk
    var aim:=Vector2.ZERO
    for i in 4:aim+=ANGLES[i]*blend[i]
    sun.rotation_degrees=Vector3(aim.x,aim.y,0.)
    var sky:=env.sky.sky_material as ShaderMaterial
    sky.set_shader_parameter("period",Vector3(morning,dusk,night))
    sky.set_shader_parameter("storm",cover)
    sky.set_shader_parameter("season",season)
    var key:=Color("ffead1").lerp(Color("d7e6ff"),cover)
    key=key.lerp(Color("fff8df"),season.x*.32).lerp(Color("ffcc92"),season.z*.46).lerp(Color("e0efff"),season.w*.78)
    var warm:=Color("ffb57c").lerp(Color("ff8953"),dusk/maxf(.001,low))
    sun.light_color=key.lerp(warm,low*(1.-cover)).lerp(Color("9bbfff"),night)
    # A broken cloud deck still admits a directional key. Keep the final
    # diffuse overcast transition in step with the disc in atmosphere.gdshader.
    var overcast:=smoothstep(.18,.96,cover)
    var diffuse:=.28*cover+.72*overcast
    sun.light_energy=blend.dot(Vector4(1.19,1.62,1.06,.18))*lerpf(1.,.099,diffuse)
    sun.light_specular=lerpf(.88,.09,cover)*(1.-.57*night)
    sun.shadow_blur=lerpf(1.07,2.55,diffuse)+low*.72
    sun.light_angular_distance=0. if OS.has_feature("android") or OS.get_cmdline_user_args().has("--phone-profile") else lerpf(.53,1.85,diffuse)+low*.41
    sun.shadow_opacity=lerpf(.97,.22,diffuse)
    env.glow_intensity=lerpf(.32,.14,cover)+.13*low+.31*night
    env.tonemap_exposure=lerpf(.84,.93,cover)*(1.-.075*low-.12*night)
    env.ambient_light_energy=lerpf(.398,.35,cover)*(1.-.24*low-.68*night)
    env.ambient_light_color=Color("d9e7ff").lerp(Color("c2cfe1"),cover).lerp(Color("a2bafa"),night)
    haze=Color("c5d4e3").lerp(Color("94a4b5"),cover).lerp(Color("f2aa86"),low*(1.-cover)*.64).lerp(Color("1c304c"),night)
    haze=haze.lerp(Color("dfebf6"),season.w*(.18+.35*cover)*(1.-night))
    # Scale the two daylight bakes along with the sky, leaving real-time
    # street lighting and room lights independent of the baked contribution.
    var indirect:float=blend.dot(Vector4(.61,1.,.42,.19))*(1.-.32*cover)
    for soffit in dining_soffits:
        soffit.set_shader_parameter("daylight",indirect)
    for gi in maps:
        RenderingServer.lightmap_set_baked_exposure_normalization(gi.light_data.get_rid(),1./indirect)
    for probe in probes:
        probe.intensity=(.68+.24*indirect) if probe.has_meta("food_hall") else .74*indirect
    power=smoothstep(.0,1.,.46*morning+.76*dusk+night)
    # Local lights are independent of the exterior bakes. Update only during
    # weather/time changes, and keep the daylight setting as the lower bound.
    var fill:=power+(1.-power)*cover*.28
    if not is_equal_approx(fill,interior_level):
        interior_level=fill
        for lamp in landing_lights:lamp.light_energy=lerpf(1.32,1.94,fill)
        for lamp in hall_lights:lamp.light_energy=lerpf(2.2,5.8,fill)
        for lamp in gym_steps:lamp.light_energy=lerpf(2.5,4.1,fill)
        for lamp in gym_lights:lamp.light_energy=lerpf(5.25,7.5,fill)
        for lamp in gym_fill:lamp.light_energy=lerpf(.86,1.56,fill)
        for lamp in dining_lights:lamp.light_energy=lerpf(1.86,2.74,fill)
        for lamp in classrooms:lamp.light_energy=lerpf(.68,1.85,fill)
    visible=power>.001
    glow.set_shader_parameter("strength",power)
    for light in lamps:light.light_energy=power*9.
    for light in low_lights:light.light_energy=power*1.8
    for lens in lanterns:lens.emission_energy_multiplier=power*4.

