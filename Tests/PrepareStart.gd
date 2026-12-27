extends SceneTree

# Save the exact CPU lookup images and seeded transforms. Regenerate after
# changing ground_lookup, shore, lawn_cells, or the hedge planting guides.
func _initialize():run.call_deferred()

func run():
    var campus=load("res://Campus.tscn").instantiate()
    root.add_child(campus)
    var data=Resource.new()
    for label in ["ground_lookup","shore","lawn_cells"]:
        var source=load("res://"+label+".png").get_image()
        if source.is_compressed():source.decompress()
        source.clear_mipmaps()
        var cpu=Image.create_from_data(source.get_width(),source.get_height(),false,source.get_format(),source.get_data())
        data.set_meta(label,cpu)
    var plants=load("res://hedges.gd").new()
    var layout=plants.layout(campus,ShaderMaterial.new())
    var packed={}
    for key in layout:
        var buf=PackedFloat32Array()
        for entry in layout[key]:
            var t:Transform3D=entry[0]
            var m=t.basis
            var v=t.origin
            var c:Color=entry[1]
            buf.append_array(PackedFloat32Array([m.x.x,m.y.x,m.z.x,v.x,
                m.x.y,m.y.y,m.z.y,v.y,m.x.z,m.y.z,m.z.z,v.z,c.r,c.g,c.b,c.a]))
        packed[key]=buf
    data.set_meta("hedges",packed)
    data.set_meta("beds",plants.beds)
    data.set_meta("crowns",plants.crowns)
    print("Hedges ",plants.beds," ",plants.crowns," ",packed.size())
    if plants.crowns<=0:quit(1);return
    var code=ResourceSaver.save(data,"res://mobile_start.res",ResourceSaver.FLAG_COMPRESS)
    campus.queue_free()
    await process_frame
    quit(code)
