extends SceneTree
var out:=OS.get_cmdline_user_args()
var errors:=0
var p
func _initialize():
    run.call_deferred()
func check(what,ok):
    print(what," ",ok)
    if not ok:errors+=1
func frame(pos:Vector3,target:Vector3,fov:float,tag:String):
    p.global_position=Vector3(pos.x,.07,pos.z)
    p.eye.global_position=pos
    p.eye.look_at(target)
    p.eye.fov=fov
    p.campus.set_player_room(p.global_position,false)
    if out.is_empty():return
    for i in 15:await process_frame
    var t:=Time.get_ticks_usec()
    for i in 18:await process_frame
    print(tag," ms ",snappedf((Time.get_ticks_usec()-t)/18000.,.01)," calls ",Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
    await RenderingServer.frame_post_draw
    check(tag,root.get_texture().get_image().save_png(out[0]+"/"+tag+".png")==OK)
func uses_finish(node:MeshInstance3D,slot_name:String,shader:Shader)->bool:
    for slot in node.mesh.get_surface_count():
        if node.mesh.surface_get_material(slot).resource_name==slot_name:
            var finish=node.get_surface_override_material(slot) as ShaderMaterial
            return finish!=null and finish.shader==shader
    return false

func run():
    var fixture=load(get_script().resource_path.get_base_dir().path_join("VisitorFixture.gd"))
    var game=fixture.create(fixture)
    root.add_child(game)
    p=game.get_node("Visitor")
    p.set_physics_process(false)
    p.set_process_unhandled_input(false)
    p.get_node("HUD").visible=false
    p.third_person=false
    p.go(4)
    p.weather.quality(2)
    p.avatar.visible=false
    p.contact.visible=false
    await physics_frame
    var model=p.campus.get_node("Model")
    var rooms=model.find_children("Room_*","MeshInstance3D",false,false)
    check("160 rooms",rooms.size()==160)
    var first=game.get_node("Campus/FirstFloor")
    check("320 corridor lamps",model.find_children("HallLamp*","SpotLight3D",true,false).size()==320)
    check("24 main hall lamps",first.find_children("HallLamp*","SpotLight3D",true,false).size()==24)
    check("all lamps scheduled",p.weather.cycle.hall_lights.size()==344)
    check("all room fittings",rooms.all(func(room):
        return room.has_node("HallLamp-1") and room.has_node("HallLamp1") and room.has_node("Transom-1") and room.has_node("Transom1") and room.has_node("ClassEquipment") and room.has_node("BoardLamp")))
    check("desk details",model.find_children("DeskDetails","MeshInstance3D",true,false).size()==160)
    check("dynamic lamps",p.weather.cycle.hall_lights.all(func(lamp):
        return lamp.light_bake_mode==Light3D.BAKE_DISABLED and lamp.distance_fade_enabled and not lamp.shadow_enabled))
    var fits=model.find_children("Fitout_*","MeshInstance3D",false,false)
    var bays=model.find_children("Bay_*","MeshInstance3D",false,false)
    check("curtains / cabinets",rooms.all(func(room):
        var cabinet=uses_finish(room,"d54532",preload("res://hall_finish.gdshader"))
        if room.position.y<1.:
            var path="Bay_"+String(room.name)+"/Cabinet/"
            cabinet=first.has_node(path+"Poster") and first.has_node(path+"Hydrant") and not cabinet
        return uses_finish(room,"b1ab9f",preload("res://curtain.gdshader")) and uses_finish(room,"d7cfc2",preload("res://curtain.gdshader")) and cabinet))
    check("all fan and desk materials",fits.size()==160 and fits.all(func(fit):
        var desks=fit.get_node_or_null("PupilDesks") as MultiMeshInstance3D
        var far_mesh=fit.get_node_or_null("DeskDistance") as MeshInstance3D
        var props=fit.get_node_or_null("DeskDetails") as MeshInstance3D
        return uses_finish(fit,"Plaster",preload("res://ceiling_fan.gdshader")) and (
            desks and desks.material_override.shader==preload("res://pupil_desk.gdshader")
            and desks.multimesh.mesh==preload("res://Baked/PupilDesk.res")
            and desks.multimesh.instance_count==63 and not fit.has_node("Distant")
            and far_mesh and far_mesh.visibility_range_begin==desks.visibility_range_end
            and far_mesh.custom_aabb==desks.custom_aabb and far_mesh.custom_aabb.has_volume()
            and props and props.mesh.get_surface_count()>=2
            and props.mesh.surface_get_material(0).vertex_color_use_as_albedo
            and props.mesh.surface_get_material(1).metallic>0.)))
    check("both gallery layouts",bays.size()==160 and bays.all(func(bay):return uses_finish(bay,"a03b45",preload("res://hall_finish.gdshader"))))
    var blocked:=0
    for room in rooms:
        var ray=PhysicsRayQueryParameters3D.create(room.to_global(Vector3(1.,1.65,7.3)),room.to_global(Vector3(1.,1.65,8.5)))
        if not room.get_world_3d().direct_space_state.intersect_ray(ray).is_empty():blocked+=1
    check("160 window barriers",blocked==160)
    await frame(Vector3(-74.75,1.63,-50),Vector3(-86,1.82,-50),54.,"Room")
    await frame(Vector3(-81.2,1.72,-49.9),Vector3(-86,1.74,-50),51.,"Screen")
    await frame(Vector3(-75.37,1.68,-57.9),Vector3(-122,1.48,-58.05),61.,"Hall")
    await frame(Vector3(-76.74,1.51,-57.87),Vector3(-80.01,.88,-56.36),52.,"Oak")
    await frame(Vector3(-75.32,1.46,-57.46),Vector3(-78.14,.73,-59.55),53.,"Bins")
    await frame(Vector3(-83.3,1.59,-57.91),Vector3(-61,1.6,-58.),61.,"Landing")
    await frame(Vector3(-78.3,1.62,-47.),Vector3(-82.61,1.95,-44.4),53.,"Curtain")
    await frame(Vector3(-75.6,1.48,-50.4),Vector3(-78,3.08,-47.9),46.,"Fan")
    await frame(Vector3(-81.05,1.43,-46.35),Vector3(-81.97,.93,-46.07),41.,"Desk")
    await frame(Vector3(-77.3,1.53,-57.91),Vector3(-76.01,.98,-56.35),51.,"Cabinet")
    p.weather.cycle.select(3)
    p.weather.select(4)
    p.weather.update_weather(20.)
    check("night illumination",p.weather.cycle.hall_lights.all(func(lamp):return lamp.light_energy>5.) and p.campus.room_lamps.all(func(lamp):return lamp.light_energy>1.5))
    await frame(Vector3(-75.37,1.68,-57.9),Vector3(-122,1.48,-58.05),61.,"HallNight")
    await frame(Vector3(-74.75,1.63,-50),Vector3(-86,1.82,-50),54.,"RoomNight")
    p.weather.cycle.select(1)
    p.weather.select(0)
    p.weather.update_weather(20.)
    check("day restored",p.weather.cycle.hall_lights.all(func(lamp):return is_equal_approx(lamp.light_energy,2.2)))
    print("DONE errors=",errors)
    quit(errors)
