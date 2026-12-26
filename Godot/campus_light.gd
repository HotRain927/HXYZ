extends RefCounted
# Source meshes only carry the first UV set. Bind their original Godot materials
# to the UV2 geometry used by the offline LightmapGI stage.
static func bind_mesh(instance:MeshInstance3D) -> ArrayMesh:
    var source:ArrayMesh=instance.mesh
    var baked:ArrayMesh=load("res://Baked/"+String(instance.name)+".res")
    assert(source.get_surface_count()==baked.get_surface_count())
    for slot in source.get_surface_count():
        var original:=source.surface_get_material(slot)
        assert(baked.surface_get_material(slot).resource_name==original.resource_name)
        baked.surface_set_material(slot,original)
    # A generic shadow proxy would restore the removed centre grille.
    baked.shadow_mesh=null if baked.has_meta("flag_photo") else source.shadow_mesh
    instance.mesh=baked
    instance.gi_mode=GeometryInstance3D.GI_MODE_STATIC
    return baked

static func install(campus:Node3D) -> void:
    var model:=campus.get_node("Model")
    install_lods(model)
    # The classroom bake only covers a prototype at the origin. Reusing it in
    # distant rooms makes lighting depend on whether the camera sees that origin.
    # Classrooms use their local lamps and daylight instead.
    for label in ["school","plaza"]:
        var data:LightmapGIData=load("res://Baked/"+label+".lmbake")
        var gi:=LightmapGI.new()
        gi.name="Indirect_"+label
        var records:Array=data.get("user_data")
        for i in range(0,records.size(),4):
            var instance:MeshInstance3D=model.get_node(NodePath(String(records[i].get_name(2))))
            bind_mesh(instance)
        gi.light_data=data
        campus.add_child(gi)
        print("INDIRECT ",label," users=",data.get_user_count())

static func install_lods(model:Node3D) -> void:
    var ranges:={"Room":42.0,"Door":33.0,"Stair":38.0,"EndStair":38.0,"Hall":53.0,"Bay":55.0,"WaterRoom":37.0}
    var cache:={}
    for obj in model.get_children():
        if not obj is MeshInstance3D:continue
        var group:=String(obj.name).get_slice("_",0)
        # These kits supply their own near and distant meshes.
        if group in ["Fitout","WC"]:continue
        if not ranges.has(group):
            # Small 3D lettering cannot be read from across campus.
            if not String(obj.name).is_valid_ascii_identifier() and obj.mesh.get_aabb().size.length()<3.8:
                obj.visibility_range_end=110. if obj.position.y>7. or String(obj.name).begins_with("综   合") else 41.
                obj.visibility_range_end_margin=3.
                obj.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
            continue
        if not cache.has(obj.mesh):
            var path:="res://Baked/Far_"+String(obj.name)+".res"
            if not ResourceLoader.exists(path):continue
            cache[obj.mesh]=load(path)
        var proxy:=MeshInstance3D.new()
        proxy.name="Distant"
        proxy.mesh=cache[obj.mesh]
        proxy.custom_aabb=obj.mesh.get_aabb()
        proxy.visibility_range_begin=ranges[group]
        obj.visibility_range_end=ranges[group]
        obj.add_child(proxy)
