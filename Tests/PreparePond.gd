extends SceneTree
# Build only from the same imported mesh and shoreline used in the game.
func _initialize():run.call_deferred()
func run():
    var model=load("res://Huaxian.glb").instantiate()
    var basins=load("res://basins.gd").new()
    basins.mask=basins.SHORE.get_image()
    var data=Resource.new()
    var sources={}
    for label in ["LotusWater","LotusMarginals","HallGarden"]:
        sources[label]=model.get_node(label).mesh
    load("res://lotus.gd").install(model,basins,Callable(),data)
    for label in sources:
        var mesh=model.get_node(label).mesh
        var ids=PackedInt32Array()
        var original=sources[label]
        for slot in mesh.get_surface_count():
            var mat=mesh.surface_get_material(slot)
            var idx=-1
            for i in original.get_surface_count():
                if original.surface_get_material(i)==mat:
                    idx=i
                    break
            if idx<0:push_error("Unmatched pond material");quit(1);return
            ids.append(idx)
            mesh.surface_set_material(slot,null)
        data.set_meta(label,[mesh,ids,original.get_surface_count(),original.get_aabb()])
    basins.particles.free()
    if data.get_meta("cells").size()!=18 or data.get_meta("count")!=4474:
        push_error("Review changed shoreline before updating the cache")
        quit(1)
        return
    var code=ResourceSaver.save(data,"res://mobile_pond.res",ResourceSaver.FLAG_COMPRESS)
    print("Prepared pond groups ",data.get_meta("cells").size()," saved=",code)
    model.free()
    quit(code)
