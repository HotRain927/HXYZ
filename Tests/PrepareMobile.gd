extends SceneTree
func _initialize():run.call_deferred()
func run():
    if not OS.get_cmdline_user_args().has("--bake-walls") or not OS.get_cmdline_user_args().has("--phone-profile"):
        push_error("Use -- --phone-profile --bake-walls")
        quit(1)
        return
    var icon=Image.new()
    if icon.load_svg_from_string(FileAccess.get_file_as_string("res://campus.svg"),.375)!=OK:quit(1);return
    icon.save_png("res://boot_icon.png")
    var game=load("res://Tour.tscn").instantiate()
    root.add_child(game)
    var data={}
    var seen={}
    for item in game.get_node("Campus/Model").get_children():
        if not item is MeshInstance3D or seen.has(item.mesh):continue
        if String(item.name).get_slice("_",0) not in ["Room","A","B","C","D","Dining","Residence","Gym","Forum","Hall","Stair","EndStair"]:continue
        seen[item.mesh]=true
        var shape=null
        for node in item.get_children():
            if node is OccluderInstance3D:shape=node;break
        var entry=[item.mesh.get_aabb(),item.mesh.get_surface_count()]
        if shape is OccluderInstance3D:
            entry.append(shape.occluder.vertices)
            entry.append(shape.occluder.indices)
        data[String(item.name)]=entry
    print("cached ",data.size())
    var f=FileAccess.open_compressed("res://mobile_walls.bin",FileAccess.WRITE,FileAccess.COMPRESSION_ZSTD)
    f.store_var(data)
    f.close()
    game.queue_free()
    await process_frame
    quit()
