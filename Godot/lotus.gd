extends RefCounted
# One centre and twelve triangles per original pad. Extract while the source
# mesh is still intact, then replace only the pads, preserving stems and flowers.
const PADS=["397a47","529344","407448","5c9a42","699e38","769c4b","67a043","83ae52",
            "558243","407341","316336","709648","497b43"]
# Only alter these slots on the two pond meshes. Several colours (especially
# the yellow centres) are also used for building trim elsewhere in the scene.
static func seasonal_plants(model:Node3D,foliage:Array[ShaderMaterial]):
    for label in ["LotusWater","LotusMarginals"]:
        var node:MeshInstance3D=model.get_node(label)
        for i in node.mesh.get_surface_count():
            var base:=node.mesh.surface_get_material(i) as StandardMaterial3D
            if not base:continue
            var key:=base.resource_name
            var reeds:=key in ["335827","5b783a","7a984b","425f23"]
            var bloom:=key in ["faacba","fabb58","557c44","4b793e","f899b0","ffe3dd"]
            if not reeds and not bloom and key not in ["397049","457447","7ea24d","43733e"]:continue
            var mat:=ShaderMaterial.new()
            mat.shader=preload("res://pond_plants.gdshader")
            mat.set_shader_parameter("tint",base.albedo_color)
            mat.set_shader_parameter("reeds",reeds)
            mat.set_shader_parameter("bloom",bloom)
            node.mesh.surface_set_material(i,mat)
            foliage.append(mat)

# Place the marginal lotuses on the same water footprint used in play.
# Accept only wet centres. Keep the existing stems, reeds and seeded colour
# sequence elsewhere, including the separate canal through HallGarden.
static func wet_bank(basins, centre:Vector3)->bool:
    return basins.sample_water(centre).g>=.5

static func install(model:Node3D, basins, inspect_root:=Callable(), bake:Resource=null) -> ShaderMaterial:
    var master:=preload("res://LotusLeaf.glb").instantiate()
    var leaf:Mesh=master.find_child("LotusLeaf",true,false).mesh
    master.free()
    var wax:=ShaderMaterial.new()
    wax.shader=preload("res://lotus.gdshader")
    wax.set_shader_parameter("pigment",preload("res://Baked/Leaf_Color.png"))
    wax.set_shader_parameter("wax",preload("res://Baked/Leaf_NR.png"))
    if not bake and not inspect_root.is_valid() and (OS.has_feature("android") or "--phone-profile" in OS.get_cmdline_user_args()):
        if ResourceLoader.exists("res://mobile_pond.res"):
            var prepared=load("res://mobile_pond.res")
            if prepared and restore(model,prepared):
                print("CampusBoot prepared pond")
                return spawn(model,leaf,wax,prepared.get_meta("cells"),prepared.get_meta("rocks"),prepared.get_meta("count"))
    var rng:=RandomNumberGenerator.new()
    rng.seed=250
    var count:=0
    var cells:={}
    var rocks:=[]
    # Replace the canal's old disks with clusters of the same waxy leaves.
    for bed in [Vector3(-48.7,.076,-161),Vector3(-48.9,.076,-181),Vector3(-49.3,.076,-202)]:
        var tile:=Vector2i(floori(bed.x/14.),floori(bed.z/14.))
        if not cells.has(tile):cells[tile]=[]
        for i in 26:
            var a:=rng.randf_range(-PI,PI)
            var centre:Vector3=bed+Vector3(.85*cos(a),.015,1.75*sin(a))*sqrt(rng.randf())
            var size:=rng.randf_range(.122,.285)
            var rot:=Basis(Vector3.UP,a)*Basis(Vector3.BACK,rng.randf_range(-.062,.1))
            var xf:=Transform3D(rot.scaled_local(Vector3(size,size,size*.97)),centre)
            cells[tile].append([xf,Color(1.,rng.randf_range(.76,1.16),.92)])
            count+=1
    for name in ["LotusWater","LotusMarginals","HallGarden"]:
        var source:MeshInstance3D=model.get_node(name)
        var mesh:ArrayMesh=source.mesh.duplicate()
        source.mesh=mesh
        mesh.shadow_mesh=null
        for slot in range(mesh.get_surface_count()-1,-1,-1):
            var tint:=mesh.surface_get_material(slot).resource_name
            # Remove the old thin stems in the same clearing as the pads.
            if tint in ["43733e","4b793e","f899b0","ffe3dd"] and name!="HallGarden":
                var pieces:=mesh.surface_get_arrays(slot)
                var points:PackedVector3Array=pieces[Mesh.ARRAY_VERTEX]
                var indices:PackedInt32Array=pieces[Mesh.ARRAY_INDEX]
                var kept:=PackedInt32Array()
                # A marginal stem is a five-sided closed cylinder. Classify
                # the whole cylinder so a shoreline never cuts it lengthwise.
                var margins:bool=tint=="43733e" and name=="LotusMarginals"
                var stride:=48 if margins else 3
                assert(indices.size()%stride==0)
                for j in range(0,indices.size(),stride):
                    var point:=points[indices[j]]
                    if margins:
                        var bounds:=AABB(point,Vector3.ZERO)
                        for key in range(j+1,j+stride):bounds=bounds.expand(points[indices[key]])
                        point=bounds.get_center()
                        if not wet_bank(basins,point):continue
                    if Vector2(point.x+96.,point.z+249.).length()<5.6:continue
                    if margins:kept.append_array(indices.slice(j,j+stride))
                    else:
                        kept.append(indices[j])
                        kept.append(indices[j+1])
                        kept.append(indices[j+2])
                if kept.size()!=indices.size():
                    var finish:=mesh.surface_get_material(slot)
                    mesh.surface_remove(slot)
                    if not kept.is_empty():
                        pieces[Mesh.ARRAY_INDEX]=kept
                        mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,pieces)
                        mesh.surface_set_material(mesh.get_surface_count()-1,finish)
                continue
            if tint=="649151" and name=="HallGarden":
                mesh.surface_remove(slot)
                continue
            if tint in ["a4907c","797465","b3a99b","847c69","b4a493","9a897c"] and name!="HallGarden":
                var geom:=mesh.surface_get_arrays(slot)
                var v:PackedVector3Array=geom[Mesh.ARRAY_VERTEX]
                var faces:PackedInt32Array=geom[Mesh.ARRAY_INDEX]
                var stride:=156 if name=="LotusWater" else 180
                for j in range(0,faces.size(),stride):
                    var bounds:=AABB(v[faces[j]],Vector3.ZERO)
                    for k in stride:bounds=bounds.expand(v[faces[j+k]])
                    var xf:=Transform3D(Basis(Vector3.UP,rng.randf_range(-.37,.37)).scaled_local(bounds.size*.51),bounds.get_center())
                    rocks.append([xf,Color(tint)*1.6])
                mesh.surface_remove(slot)
                continue
            if tint not in PADS and tint!="83a65b":continue
            if tint in PADS:
                var arrays:=mesh.surface_get_arrays(slot)
                var verts:PackedVector3Array=arrays[Mesh.ARRAY_VERTEX]
                var ids:PackedInt32Array=arrays[Mesh.ARRAY_INDEX]
                var hue:=Color(tint)
                for j in range(0,ids.size(),36):
                    var centre:=verts[ids[j]]
                    var edge:=verts[ids[j+1]]-centre
                    var angle:=atan2(edge.z,edge.x)
                    var size:=Vector2(edge.x,edge.z).length()
                    var tilt:=clampf((verts[ids[j+1]].y-verts[ids[j+19]].y)/maxf(.10,2.*size),-.42,.42)
                    var rot:=Basis(Vector3.UP,-angle)*Basis(Vector3.BACK,tilt)
                    var scale:=Vector3(size,size*rng.randf_range(.74,1.31),size*.94)
                    var xf:=Transform3D(rot.scaled_local(scale),centre)
                    var cell:=Vector2i(floori(centre.x/14.),floori(centre.z/14.))
                    if not cells.has(cell):cells[cell]=[]
                    var color:=Color(.43+hue.r*1.92,.29+hue.g*1.22,.52+hue.b*1.24)*rng.randf_range(.73,1.14)
                    if Vector2(centre.x+96.,centre.z+249.).length()<5.6:continue
                    if not wet_bank(basins,centre):continue
                    if inspect_root.is_valid():inspect_root.call(centre)
                    color.a=1.
                    cells[cell].append([xf,color])
                    count+=1
            mesh.surface_remove(slot)
    if bake:
        bake.set_meta("cells",cells)
        bake.set_meta("rocks",rocks)
        bake.set_meta("count",count)
    return spawn(model,leaf,wax,cells,rocks,count)

# Keep the live GLB's original materials. Only reuse the offline-trimmed
# surfaces and deterministic plant positions for a matching source mesh.
static func restore(model:Node3D,data:Resource)->bool:
    var names=["LotusWater","LotusMarginals","HallGarden"]
    for label in names:
        if not data.has_meta(label):return false
        var record=data.get_meta(label)
        var source=model.get_node(label).mesh
        if record[2]!=source.get_surface_count() or record[3]!=source.get_aabb():return false
    for label in names:
        var record=data.get_meta(label)
        var host=model.get_node(label)
        var mesh:ArrayMesh=record[0]
        for i in mesh.get_surface_count():
            mesh.surface_set_material(i,host.mesh.surface_get_material(record[1][i]))
        host.mesh=mesh
    return true

static func spawn(model:Node3D,leaf:Mesh,wax:ShaderMaterial,cells:Dictionary,rocks:Array,count:int)->ShaderMaterial:
    for cell in cells:
        var batch:Array=cells[cell]
        var origin:=Vector3(cell.x*14.+7.,0.,cell.y*14.+7.)
        var mm:=MultiMesh.new()
        mm.transform_format=MultiMesh.TRANSFORM_3D
        mm.use_colors=true
        mm.mesh=leaf
        mm.instance_count=batch.size()
        for i in batch.size():
            var xf:Transform3D=batch[i][0]
            xf.origin-=origin
            mm.set_instance_transform(i,xf)
            mm.set_instance_color(i,batch[i][1])
        var patch:=MultiMeshInstance3D.new()
        patch.name="WaterLilies_%d_%d"%[cell.x,cell.y]
        patch.multimesh=mm
        patch.material_override=wax
        patch.position=origin
        model.add_child(patch)
    var sphere:=SphereMesh.new()
    sphere.radius=1.
    sphere.height=2.
    sphere.radial_segments=20
    sphere.rings=12
    var stones:=MultiMesh.new()
    stones.mesh=sphere
    stones.transform_format=MultiMesh.TRANSFORM_3D
    stones.use_colors=true
    stones.instance_count=rocks.size()
    for i in rocks.size():
        stones.set_instance_transform(i,rocks[i][0])
        stones.set_instance_color(i,rocks[i][1])
    var bank:=MultiMeshInstance3D.new()
    bank.name="PondBank"
    bank.multimesh=stones
    var stone:=ShaderMaterial.new()
    stone.shader=preload("res://shore.gdshader")
    stone.set_shader_parameter("field",preload("res://weather_noise.png"))
    bank.material_override=stone
    model.add_child(bank)
    print("LOTUS pads=",count," groups=",cells.size())
    return wax
