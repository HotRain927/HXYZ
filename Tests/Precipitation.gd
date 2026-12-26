extends SceneTree

var errors:=0
var checks:=0

func check(valid:bool,why:String):
    checks+=1
    if not valid:
        print("FAIL ",why)
        errors+=1

func _initialize():
    run.call_deferred()

func run():
    var scene=load("res://Tour.tscn").instantiate()
    var visitor=scene.get_node("Visitor")
    visitor.set_meta("click_to_play",true)
    root.add_child(scene)
    visitor.set_physics_process(false)
    var w=visitor.weather
    w.set_physics_process(false)
    await physics_frame
    await physics_frame
    var h=w.hedges
    var overrides:=0
    for item in visitor.campus.get_node("Model").get_children():
        if not item is MeshInstance3D or not item.mesh:continue
        for slot in item.mesh.get_surface_count():
            var mat=item.mesh.surface_get_material(slot)
            if mat and mat.resource_name in ["456b38","678c36"]:
                check(item.get_active_material(slot).resource_name=="PlantingGuide","guide visible on "+item.name)
                overrides+=1
    check(overrides==28 and h.beds==330,"all original beds")
    var tips:=0
    for batch in h.detail_tiles:
        var mm:MultiMesh=batch.multimesh
        tips+=mm.instance_count
        check(mm.use_custom_data and mm.mesh.get_surface_count()==1,"batch data")
        check(mm.mesh.surface_get_arrays(0)[Mesh.ARRAY_TEX_UV].size()>4,"branch UV")
        check(batch.material_override==h.materials[1] and batch.cast_shadow==0,"single detail material")
    check(tips==h.crowns and tips>330,"no missing tips")
    print("beds=",h.beds," crowns=",tips," tiles=",h.detail_tiles.size())
    for mode in 4:
        w.quality(mode)
        var r:float=[14.,23.,34.,46.][mode]
        check(h.detail_tiles[0].visibility_range_end>r+29.7,"tile boundary")
        for m in h.materials:
            check(m.get_shader_parameter("detail_range")==r,"distance")
            check(m.get_shader_parameter("spray")!=null,"leaf cutout")
            check(m.shader.get_shader_uniform_list().size()>=7,"foliage uniforms")
    var mm:MultiMesh=w.drops.multimesh
    check(mm.visible_instance_count==0 and not w.drops.visible,"dry")
    check(w.streaks.shader.get_shader_uniform_list().size()>=7,"weather uniforms")
    w.select(3)
    w.update_weather(5.)
    check(mm.visible_instance_count==6290 and w.drops.visible,"light shower")
    w.select(4)
    w.update_weather(5.)
    check(mm.visible_instance_count==18500 and w.liquid==1.,"storm")
    w.drops.global_position=visitor.eye.global_position
    visitor.eye.global_position.x+=.18
    w._physics_process(.016)
    check(w.eye_velocity.x>0. and w.eye_velocity.length()<=12.,"strafing")
    visitor.eye.global_position.x+=93.
    w._physics_process(.016)
    check(w.eye_velocity==Vector3.ZERO,"camera cut")
    for m in h.materials:
        check(m.get_shader_parameter("rain")==1.,"rain on shrubs")
    w.seasons.select(3)
    w.update_weather(2.)
    check(is_equal_approx(w.streaks.get_shader_parameter("snow"),.5),"sleet transition")
    w.update_weather(23.)
    check(w.liquid==0. and w.streaks.get_shader_parameter("snow")==1.,"snow")
    for m in h.materials:
        check(m.get_shader_parameter("rain")==0. and m.get_shader_parameter("snow_cover")==1.,"snow on shrubs")
    for pos in [Vector3(4,.1,-66),Vector3(-5.3,.1,20),Vector3(-209,.12,-70),Vector3(-84.14,.13,-57.67),Vector3(-74.6,.13,-50),Vector3(-43,.1,-223),Vector3(-97,.1,-241),Vector3(314,.15,-90)]:
        var info:Color=w.sample_at(pos)
        var rebound:=info.r*63.75<.1 and roundi(info.g*8.5) in [0,1,3,6]
        check(rebound==(pos.x in [4.,-209.] or is_equal_approx(pos.x,-5.3)),"splash surface "+str(pos))
    w.select(0)
    w.update_weather(3.)
    check(not w.drops.visible and mm.visible_instance_count==0,"clears")
    scene.queue_free()
    await process_frame
    await process_frame
    print("Precipitation checks=",checks," errors=",errors)
    quit(errors)


