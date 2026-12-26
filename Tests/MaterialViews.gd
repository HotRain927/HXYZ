extends "NorthPass.gd"

func verify_finishes(model):
    var counts={"Room":0,"Door":0,"Fitout":0,"Screens":0}
    var sheets={"Room":"Tiles","Door":"30415a"}
    var shared={}
    for node in model.get_children():
        if not node is MeshInstance3D:continue
        var group=String(node.name).get_slice("_",0)
        var frame=String(node.name).ends_with("_Frame")
        if group=="Fitout":
            var desks=node.get_node_or_null("PupilDesks") as MultiMeshInstance3D
            if not desks:continue
            var finish=desks.material_override as ShaderMaterial
            if not finish or finish.shader!=preload("res://pupil_desk.gdshader"):continue
            if finish.get_shader_parameter("micro")!=preload("res://Baked/FinishMicro.png"):continue
            if finish.get_shader_parameter("veneer")!=preload("res://Baked/Veneer.png"):continue
            if shared.has(group) and shared[group]!=finish:errors+=1
            if not shared.has(group):
                var mesh=desks.multimesh.mesh
                var target=Color(mesh.get_meta("Veneer")).srgb_to_linear()
                var data=mesh.surface_get_arrays(0)
                var tray=false
                for j in data[Mesh.ARRAY_VERTEX].size():
                    var c=data[Mesh.ARRAY_COLOR][j]
                    if c.a>.2:continue
                    var v=data[Mesh.ARRAY_VERTEX][j]
                    if absf(v.x+.188)<.01 and absf(v.y-.773)<.001:tray=true
                    if maxf(absf(c.r-target.r),maxf(absf(c.g-target.g),absf(c.b-target.b)))>.005:
                        errors+=1
                        break
                var far=node.get_node("DeskDistance").mesh.surface_get_arrays(0)
                if not tray or far[Mesh.ARRAY_COLOR][0].to_html(false)!=mesh.get_meta("Veneer"):errors+=1
                print("Veneer ",mesh.get_meta("Veneer")," frame ",mesh.get_meta("Enamel")," caps ",mesh.get_meta("Blue")," tray ",tray)
            shared[group]=finish
            counts[group]+=1
            continue
        if not frame and not sheets.has(group):continue
        for i in node.mesh.get_surface_count():
            var name_id=node.mesh.surface_get_material(i).resource_name
            var shader=node.get_surface_override_material(i) as ShaderMaterial
            if frame:
                if name_id=="e77735" and shader and shader.shader==preload("res://powder.gdshader"):
                    counts["Screens"]+=1
                continue
            if name_id!=sheets[group] or not shader:continue
            var tex=shader.get_shader_parameter("panel" if group=="Door" else "detail")
            if not tex or not shader.get_shader_parameter("micro"):continue
            if group=="Door" and not shader.get_shader_parameter("insert"):continue
            if group=="Room" and shader.get_shader_parameter("bake_map")!=preload("res://Baked/PupilFloor.res"):continue
            if shared.has(group) and shader!=shared[group]:errors+=1
            shared[group]=shader
            counts[group]+=1
    print("Finish bindings ",counts)
    if counts["Room"]!=160 or counts["Door"]!=336 or counts["Fitout"]!=160 or counts["Screens"]<4:
        errors+=1

func run():
    var game=load("res://Tour.tscn").instantiate()
    root.add_child(game)
    p=game.get_node("Visitor")
    p.set_physics_process(false)
    p.set_process_unhandled_input(false)
    p.get_node("HUD").visible=false
    p.set("third_person",false)
    p.get("avatar").visible=false
    p.get("contact").visible=false
    var weather=p.get("weather")
    weather.quality(2)
    weather.set_physics_process(false)
    weather.update_weather(20.)
    await physics_frame
    await physics_frame
    verify_finishes(game.get_node("Campus/Model"))
    await capture("Brick",Vector3(81.2,8.8,-232),Vector3(71.2,7.5,-218),61.)
    var door=game.get_node("Campus/Model/Door_A_S101F")
    await capture("Door",door.to_global(Vector3(1.31,1.56,-1.83)),door.to_global(Vector3(.62,1.32,0)),69.)
    await capture("Lock",door.to_global(Vector3(.48,1.35,-.64)),door.to_global(Vector3(.98,1.08,0)),53.)
    await capture("Floor",Vector3(-78.4,.75,-50),Vector3(-79.2,.29,-49.9),55.)
    await capture("Wall",Vector3(73.3,5.68,-221.3),Vector3(71.1,5.5,-218.8),55.)
    await capture("Outer",Vector3(90.,9.65,-219.25),Vector3(112.,9.31,-220.12),72.)
    await capture("Room",Vector3(-74.75,1.63,-50),Vector3(-86,1.82,-50),54.)
    await capture("Desk",Vector3(-81.05,1.43,-46.35),Vector3(-81.97,.93,-46.07),41.)
    await capture("Top",Vector3(-78.4,1.26,-50),Vector3(-79.2,.68,-49.9),55.)
    await capture("Hall",Vector3(-75.37,1.68,-57.9),Vector3(-122,1.48,-58.05),61.)
    await capture("Curtain",Vector3(-78.3,1.62,-47.),Vector3(-82.61,1.95,-44.4),53.)
    await capture("Gate",Vector3(-8,1.74,11),Vector3(-13,4.45,0),54.)
    await capture("Porch",Vector3(-76.74,1.51,-57.87),Vector3(-80.01,.88,-56.36),52.)
    weather.select(4)
    weather.update_weather(20.)
    await capture("Rain",Vector3(90.,9.65,-219.25),Vector3(112.,9.31,-220.12),72.)
    weather.cycle.select(3)
    weather.update_weather(20.)
    await capture("Night",Vector3(43,1.67,-217.5),Vector3(43,1.08,-238),63.)
    print("DONE errors=",errors)
    quit(errors)
