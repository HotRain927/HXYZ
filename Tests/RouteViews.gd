extends SceneTree
func _initialize():
    run.call_deferred()

func run():
    var vp=SubViewport.new()
    vp.own_world_3d=true
    vp.msaa_3d=Viewport.MSAA_2X
    vp.size=Vector2i(1536,864)
    vp.render_target_update_mode=SubViewport.UPDATE_ALWAYS
    root.add_child(vp)
    var game=load("res://Tour.tscn").instantiate()
    vp.add_child(game)
    for n in game.find_children("*","WorldEnvironment",true,false):
        if n.environment:n.environment.fog_enabled=false
    var p=game.get_node("Visitor")
    p.set_physics_process(false)
    p.get_node("HUD").visible=false
    p.avatar.visible=false
    var c=Camera3D.new()
    vp.add_child(c)
    c.far=1600
    c.current=true
    var folder=OS.get_cmdline_user_args()[0]
    var views={
        "WestCourts":[-92,97,-145,-268,1,-153,57],
        "EastCourts":[393,100,-120,210,1,-120,54],
        "SchoolCourt":[229,29,-112,94,1,-126,55],
        "Atrium":[0,1.55,-299,0,2.75,-345,78],
        "Stand":[-269,1.2,-162,-357,4,-162,48],
        "Dorm":[270,1.67,-278,214,5,-278,69],
        "Annex":[-29,2.1,-250,-6,6,-224,77],
        "Forum":[-29,2,-142,2,8,-177,70],
        "Classrooms":[-18,15,-25,-66,7,-106,62],
        "Track":[-278,2,-231,-168,5,-102,69],
        "School":[43,22,-116,76,7,-174,68],
        "Midair":[-185,62,-261,-17,4,-207,49],
    }
    var shots=[["Panorama",-57,425,-265,560],["WestGate",-389,214,230,314],["Garden",-40,90,183,84],["Gym",-279,174,77,162],["Lotus",-93,142,258,110],["Paths",0,238,245,209],["Campus",-61,680,214,540],["Bank",-62,31,204,57],["Bridge",-109,1.75,252,71],["East",49,2,240,72]]
    for key in views:shots.append([key,0,0,0,0])
    for shot in shots:
        c.position=Vector3(shot[1],shot[2],-shot[3])
        if views.has(shot[0]):
            var a=views[shot[0]]
            c.position=Vector3(a[0],a[1],a[2])
            c.projection=Camera3D.PROJECTION_PERSPECTIVE
            c.fov=a[6]
            c.look_at(Vector3(a[3],a[4],a[5]))
        elif shot[0]=="Panorama":
            c.projection=Camera3D.PROJECTION_ORTHOGONAL
            c.size=shot[4]
            c.look_at(Vector3(-57,0,-212))
        elif shot[0] in ["Bank","Bridge","East"]:
            c.projection=Camera3D.PROJECTION_PERSPECTIVE
            c.fov=shot[4]
            c.look_at({"Bank":Vector3(-95,1,-258),"Bridge":Vector3(-97,1.0,-251),"East":Vector3(97,1.5,-242)}[shot[0]])
        else:
            c.projection=Camera3D.PROJECTION_ORTHOGONAL
            c.size=shot[4]
            c.rotation=Vector3(-PI/2,0,0)
        for i in 4:
            await process_frame
            RenderingServer.force_draw(false)
        var result=vp.get_texture().get_image().save_png(folder+"/"+shot[0]+".png")
        print(shot[0],result)
        if result!=OK:quit(1);return
    quit()

