extends RefCounted

# Keep rain, music and interface sounds out of the character's reflections.
var bus:StringName
var reflection:=AudioEffectReverb.new()
var ray:=PhysicsRayQueryParameters3D.new()
var elapsed:=1.
var target:=0.
var size:=.38
var mix_level:=0.
var current_size:=.38

func setup(player:CharacterBody3D,contacts:Array,fx:Dictionary):
    bus=StringName("Visitor_"+str(player.get_instance_id()))
    var index:=AudioServer.bus_count
    AudioServer.add_bus()
    AudioServer.set_bus_name(index,bus)
    AudioServer.set_bus_send(index,&"Master")
    reflection.dry=1.
    reflection.wet=0.
    reflection.room_size=current_size
    reflection.damping=.64
    reflection.predelay_msec=19.
    AudioServer.add_bus_effect(index,reflection)
    for ch in contacts:ch.bus=bus
    for key in fx:
        if key!="rise_chime":fx[key].bus=bus
    ray.collision_mask=1
    ray.exclude=[player.get_rid()]

func cast_distance(space:PhysicsDirectSpaceState3D,at:Vector3,delta:Vector3)->float:
    ray.from=at
    ray.to=at+delta
    var hit:=space.intersect_ray(ray)
    if hit.is_empty():return INF
    return at.distance_to(hit.position)

func sample_room(player:CharacterBody3D):
    var space:=player.get_world_3d().direct_space_state
    var ear:=player.global_position+Vector3.UP*1.22
    var roof:=cast_distance(space,ear,Vector3.UP*21.)
    target=0.
    if is_inf(roof):return
    var enclosed:=0
    for dir in [Vector3.RIGHT,Vector3.LEFT,Vector3.FORWARD,Vector3.BACK]:
        if cast_distance(space,ear,dir*35.)<35.:enclosed+=1
    # Shelter alone produces a faint return. Broad, high rooms ring longer.
    var high:=smoothstep(3.,10.,roof)
    size=lerpf(.36,.79,high)
    target=lerpf(.046,.225+.095*high,smoothstep(1.,4.,float(enclosed)))

func advance(player:CharacterBody3D,dt:float,water:float):
    if dt<=0.:return
    elapsed+=dt
    if elapsed>=.14:
        elapsed=0.
        if water>.65:target=0.
        else:sample_room(player)
    var k:=1.-exp(-dt*6.4)
    mix_level=lerpf(mix_level,target*(1.-water),k)
    current_size=lerpf(current_size,size,k)
    reflection.room_size=current_size
    reflection.wet=mix_level

func close():
    var index:=AudioServer.get_bus_index(bus)
    if index>0:AudioServer.remove_bus(index)
