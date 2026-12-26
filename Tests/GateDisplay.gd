extends "Routes.gd"
func run():
    var game=load("res://Tour.tscn").instantiate()
    p=game.get_node("Visitor")
    p.set_meta("click_to_play",true)
    root.add_child(game)
    p.set_physics_process(false)
    await physics_frame
    await physics_frame
    var face=game.get_node("Campus/SouthGateDisplay/Video")
    if face.global_position.distance_to(Vector3(0,2.20,2.202))>.001:errors+=1
    if face.mesh.size.x<5.4 or face.mesh.size.y<2.8:errors+=1
    var code=face.mesh.material.shader.code
    if "EMISSION" in code or "sampler2D" in code or "ALBEDO" not in code:errors+=1
    var view=p.get_world_3d().direct_space_state
    for x in [-2.45,0.,2.45]:
        var ray=PhysicsRayQueryParameters3D.create(Vector3(x,1.75,9.),Vector3(x,1.75,0.),1,[p.get_rid()])
        var r=view.intersect_ray(ray)
        if r.is_empty() or absf(r.position.z-2.21)>.03:errors+=1
    for side in [-1.,1.]:
        for off in [0.,.90,1.8]: # Folded fence ends at 4.508, outer gates begin at 7.6.
            var x=side*(5.15+off)
            await course("gate lane",[[x,-16.3],[x,6.]])
    print("GateDisplay legs=",total," errors=",errors)
    quit(errors)

