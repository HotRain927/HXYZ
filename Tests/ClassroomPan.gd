extends SceneTree

# Face the door, then the rear board. The old prototype GI switched on between
# -45 and -72 degrees and shifted the entire room by > 0.10 in red minus blue.
func _initialize():
    run.call_deferred()

func run():
    var fixture=load(get_script().resource_path.get_base_dir().path_join("VisitorFixture.gd"))
    var scene=fixture.create(fixture)
    root.add_child(scene)
    var player=scene.get_node("Visitor")
    player.set_physics_process(false)
    player.get_node("HUD").visible=false
    player.third_person=false
    player.go(4)
    var camera=Camera3D.new()
    root.add_child(camera)
    camera.current=true
    camera.position=Vector3(-80,1.74,-50)
    camera.fov=75
    var errors=0
    var output=OS.get_cmdline_user_args()
    var prev=null
    for angle in [98,72,48,24,0,-25,-45,-54,-60,-66,-72,-90,-72,-45,0]:
        camera.rotation=Vector3(-.16,deg_to_rad(angle),0)
        for frame in 5:await RenderingServer.frame_post_draw
        var im=root.get_texture().get_image()
        if output.size() and im.save_png(output[0]+"/Pan"+str(angle)+".png")!=OK:errors+=1
        im.resize(1,1,Image.INTERPOLATE_LANCZOS)
        var mean=im.get_pixel(0,0)
        var warmth=mean.r-mean.b
        print(angle," ",mean)
        if angle<=-45 and prev!=null and absf(warmth-prev)>.055:errors+=1
        if warmth>.06:errors+=1
        prev=warmth
    print("DONE errors=",errors)
    quit(errors)
