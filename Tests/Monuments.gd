extends "Routes.gd"

func run():
    var game=load("res://Tour.tscn").instantiate()
    p=game.get_node("Visitor")
    p.set_meta("click_to_play",true)
    root.add_child(game)
    p.set_physics_process(false)
    await physics_frame
    await physics_frame
    var model=game.get_node("Campus/Model")
    for key in ["ReadingGallery","Readers","Sundial","Inquiry","WestSeal"]:
        var node=model.get_node(key)
        if not node.visible or node.mesh.get_faces().size()<2000:
            errors+=1
            print("FAIL ",key)
        if key in ["Readers","Sundial","WestSeal"]:
            var bronze_slots:=0
            for slot in node.mesh.get_surface_count():
                if node.mesh.surface_get_material(slot).resource_name not in ["735035","504531","a57b48"]:continue
                var mat:=node.get_active_material(slot) as StandardMaterial3D
                if mat and mat.normal_enabled and mat.normal_texture==load("res://Baked/BronzeCast.png"):
                    bronze_slots+=1
            if not bronze_slots:
                print("FAIL bronze normal ",key)
                errors+=1
    var flights=0
    for n in model.get_children():
        if not String(n.name).begins_with("EndStair_"):continue
        flights+=1
        if not n.has_node("Distant"):errors+=1
        for j in n.mesh.get_surface_count():
            if n.mesh.surface_get_material(j).resource_name in ["bd2429","ffda66"]:errors+=1
    if flights!=24:errors+=1
    var space=p.get_world_3d().direct_space_state
    for v in [Vector3(126,1,-271.2),Vector3(156.25,1,-244.6),Vector3(-38.54,.55,-176.51),Vector3(-394.85,2,-307)]:
        var ray=PhysicsRayQueryParameters3D.create(v+Vector3.LEFT*1.2,v,1,[p.get_rid()])
        if space.intersect_ray(ray).is_empty():
            errors+=1
            print("FAIL solid ",v)
    # The pavilion sits on the transverse path. The former site is now in the open.
    var weather=p.get("weather")
    var deck:=Vector3(153.1,.07,-250)
    var old_site:=Vector3(149,.07,-257.25)
    if weather.exposed(deck) or not weather.exposed(old_site) or weather.surface_at(deck)!="wood" or weather.surface_at(old_site)!="brick":
        print("FAIL deck or shelter ",weather.surface_at(deck)," ",weather.surface_at(old_site))
        errors+=1
    for side in [-1.,1.]:
        var seat:=deck+Vector3(side*1.1,.50,side*1.85)
        if space.intersect_ray(PhysicsRayQueryParameters3D.create(seat+Vector3.UP,seat,1,[p.get_rid()])).is_empty():
            print("FAIL seat ",seat)
            errors+=1
    await course("open north path",[[149,227],[149,250],[149,257],[149,271],[149,277]])
    for offset in [-.85,.85]:
        await course("no old pavilion",[[149+offset,252],[149+offset,262]])
    await course("pavilion axis",[[143,250],[153.1,250],[160,250]])
    # The south dorm facade starts at x=176. Stop on the sidewalk, 0.75 m short.
    for y in [250,271]:
        # Pass both tree rows (x=160,174) and both sides of the marked crossing.
        await course("east lane",[[137,y],[149,y],[167,y],[175.25,y]])
        for edge in [y-0.9,y+0.9]:
            await course("east lane edge "+str(edge),[[149,edge],[175.25,edge]])
    await course("pavilion to dorm street",[[153.1,250],[149,250],[149,271],[175.25,271],[175.25,278],[192,278]])
    for y in [240,264]:
        for offset in [-1.55,0.,1.55]:
            var lane:float=y+offset
            await course("cross plaza "+str(lane),[[43,lane],[114,lane],[149,lane]])
    await course("sundial",[[114,271],[123,271],[123,273],[129,273],[129,271],[137,271]])
    await course("inquiry", [[-43,169],[-43,177],[-43,185]])
    print("MONUMENTS flights=",flights," legs=",total," errors=",errors)
    quit(errors)
