extends SceneTree
var checks:=0
var errors:=0
var p
func verify(condition:bool,what:String):
    checks+=1
    if not condition:
        errors+=1
        if errors<18:print("FAIL ",what)

func _initialize():run.call_deferred()
func march(at:Vector3,dir:Vector3,metres:float):
    p.global_position=at
    p.velocity=Vector3.ZERO
    for i in ceili(metres*20.):
        await physics_frame
        p.velocity=dir*3.+Vector3.DOWN
        p.move_and_slide()
    verify(p.is_on_floor() and (p.global_position-at).dot(dir)>metres-.12,"passage "+str(at)+" end "+str(p.global_position))

func run():
    var game=load("res://Tour.tscn").instantiate()
    p=game.get_node("Visitor")
    p.set_meta("click_to_play",true)
    root.add_child(game)
    p.set_physics_process(false)
    await physics_frame
    await physics_frame
    var hall=p.campus.get_node("FirstFloor")
    var model=p.campus.get_node("Model")
    verify(hall.lobbies==8 and hall.corridors==40,"count")
    verify(hall.find_children("Stand","Node3D",true,false).size()==4,"four central mirrors")
    var links=hall.find_children("LobbyRun*","Node3D",false,false)
    verify(links.size()==8,"eight gallery connections")
    for link in links:
        var tray=link.get_node("Tray")
        var bounds: AABB=tray.global_transform*tray.get_aabb()
        verify(absf(bounds.size.x-21.)<.003 and bounds.position.y>3.1,"continuous cable run")
        verify(absf(absf(bounds.get_center().x)-63.)<.002,"centred cable run")
        var boards:=0
        for part in link.get_children():
            if part is MeshInstance3D and part.material_override is StandardMaterial3D and part.material_override.albedo_texture==hall.BEAMS:boards+=1
        verify(boards==6,"paired lobby signs")
        var space=p.get_world_3d().direct_space_state
        var at=link.position+Vector3(6. if link.position.x>=0 else -6.,1.25,13.89)
        var gap=space.intersect_ray(PhysicsRayQueryParameters3D.create(at+Vector3.BACK*.4,at+Vector3.FORWARD*.4,1,[p.get_rid()]))
        verify(gap.is_empty(),"clear entrance axis")
        for side in [-1.,1.]:
            var pt=at+Vector3.RIGHT*1.58*side
            var hit=space.intersect_ray(PhysicsRayQueryParameters3D.create(pt+Vector3.BACK*.4,pt+Vector3.FORWARD*.4,1,[p.get_rid()]))
            verify(not hit.is_empty(),"fixed glass collision")
    var old_text:=0
    var upper_text:=0
    for room in model.get_children():
        if room.name.begins_with("今日有心") or room.name.begins_with("消防栓"):
            if room.position.y<4.:
                old_text+=1
                verify(not room.visible,"duplicate lettering")
            else:
                upper_text+=1
                verify(room.visible,"upper floor lettering")
        if not room.name.begins_with("Room_"):continue
        var low=room.position.y<1.
        verify((room.mesh==hall.bay)==low,"room sharing")
        var window:=false
        var cabinet:=false
        for i in room.mesh.get_surface_count():
            var key=room.mesh.surface_get_material(i).resource_name
            if key=="868d94":verify((room.get_active_material(i)==hall.stone)==low,"floor")
            if key=="d8dedf":verify((room.get_active_material(i)==hall.ceramic)==low,"dado")
            if key=="a5261e":cabinet=true
            if key=="aec3c7":window=room.get_active_material(i)==hall.glass
        verify(window and cabinet!=low,"pane or cabinet "+str(room.name))
    print("Original first floor text hidden ",old_text," retained upstairs ",upper_text)
    verify(old_text==120 and upper_text==120,"original lettering")
    for bay in hall.find_children("Bay_*","Node3D",false,false):
        var signs=bay.find_children("Script*","MeshInstance3D",false,false)
        verify(signs.size()==2 and signs[0].material_override!=signs[1].material_override,"beam faces")
        verify(bay.get_node("Cabinet/Poster").global_position.z<bay.position.z-4.17,"flush cabinet")
    for k in [-1.,1.]:
        for y in [52.,105.,156.,209.]:
            await march(Vector3(k*69.,.13,-y+9.5),Vector3.FORWARD,15.5)
            await march(Vector3(k*69.,.13,-y-6.),Vector3.RIGHT*k,15.)
    await march(Vector3(-71.26,.12,-54.),Vector3.BACK,6.)
    var mirror=hall.mirrors[0]
    verify(mirror.capture==null,"lazy reflection")
    mirror.create_view()
    verify(mirror.capture.world_3d==null or mirror.capture.find_world_3d()==p.get_world_3d(),"shared world")
    verify((mirror.layers & mirror.lens.cull_mask)==0,"no recursion")
    var material_count:=0
    for shader in [hall.stone.shader,mirror.material_override.shader]:
        material_count+=shader.get_shader_uniform_list().size()
    verify(material_count>=8,"surface shader uniforms")
    for eye in [Vector3(.0,0.,3.),Vector3(-.8,.44,1.4),Vector3(1.,-.41,4.5)]:
        mirror.frame(eye)
        var projection:Projection=mirror.lens.get_camera_projection()
        for u in [-1.,1.]:
            for v in [-1.,1.]:
                var world=mirror.to_global(Vector3(u*1.32,v*1.02,0))
                var corner:Vector3=mirror.lens.to_local(world)
                var clip:=projection*Vector4(corner.x,corner.y,corner.z,1.)
                verify(absf(clip.x/clip.w+u)<.003 and absf(clip.y/clip.w-v)<.003,"reflection corner "+str(clip/clip.w))
    verify(Input.mouse_mode!=Input.MOUSE_MODE_CAPTURED,"mouse")
    print("HallPhoto checks=",checks," errors=",errors)
    quit(errors)
