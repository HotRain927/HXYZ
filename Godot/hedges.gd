extends RefCounted

const SOURCE=preload("res://Baked/Hedge.glb")
const TILE:=42.
var beds:=0
var crowns:=0
var materials:Array[ShaderMaterial]=[]
var detail_tiles:Array[MultiMeshInstance3D]=[]

func quality(level:int):
    var limit:float=[14.,23.,34.,46.][level]
    for m in materials:m.set_shader_parameter("detail_range",limit)
    # CPU culling works on the batch centre. Keep the half-diagonal
    # beyond the vertex shader fade for observers near a tile boundary.
    for tile in detail_tiles:tile.visibility_range_end=limit+TILE*.72+2.

func layout(campus:Node3D,hidden:ShaderMaterial)->Dictionary:
    var tiles:={}
    var rng:=RandomNumberGenerator.new()
    rng.seed=75396
    for site in campus.get_node("Model").get_children():
        if not site is MeshInstance3D or not site.mesh or site.name.begins_with("Plant_"):continue
        var mesh:Mesh=site.mesh
        for i in mesh.get_surface_count():
            var mat:=mesh.surface_get_material(i)
            if not mat or mat.resource_name not in ["456b38","678c36"]:continue
            site.set_surface_override_material(i,hidden)
            if mat.resource_name!="456b38":continue
            var arrays:=mesh.surface_get_arrays(i)
            var v:PackedVector3Array=arrays[Mesh.ARRAY_VERTEX]
            var idx:PackedInt32Array=arrays[Mesh.ARRAY_INDEX]
            var seen:={}
            # The two triangles on each upper face have the same bounding box.
            for j in range(0,idx.size(),3):
                var a:=v[idx[j]]
                var b:=v[idx[j+1]]
                var c:=v[idx[j+2]]
                if a.y<.2 or absf(a.y-b.y)+absf(a.y-c.y)>.002:continue
                var lo:=a.min(b).min(c)
                var hi:=a.max(b).max(c)
                if seen.has(lo):continue
                seen[lo]=true
                var width:=Vector2(hi.x-lo.x,hi.z-lo.z)
                var origin:=Vector3(lo.x,0.,lo.z)
                populate(tiles,site.global_transform,origin,width,a.y/.95,rng)
                beds+=1
    return tiles

func install(campus:Node3D,foliage:Array,ground:Texture2D,prepared:Resource=null):
    # Original two-tone boxes remain only as anchors in the imported file.
    # A degenerate surface override preserves the other slots, LODs and UV2.
    var hidden:=ShaderMaterial.new()
    hidden.shader=Shader.new()
    hidden.shader.code="shader_type spatial; void vertex(){POSITION=vec4(2.,2.,2.,1.);}"
    hidden.resource_name="PlantingGuide"
    var tiles:Dictionary
    if prepared:
        # The offline layout uses the same seed and world-space transforms.
        # Keep hiding the original planting guides without reading GPU vertices.
        tiles=prepared.get_meta("hedges")
        beds=prepared.get_meta("beds")
        crowns=prepared.get_meta("crowns")
        for site in campus.get_node("Model").get_children():
            if not site is MeshInstance3D or not site.mesh or site.name.begins_with("Plant_"):continue
            for i in site.mesh.get_surface_count():
                var mat=site.mesh.surface_get_material(i)
                if mat and mat.resource_name in ["456b38","678c36"]:
                    site.set_surface_override_material(i,hidden)
    else:
        tiles=layout(campus,hidden)
    var source:=SOURCE.instantiate()
    for fine in [false,true]:
        var mesh:Mesh=source.get_node("FineShoots" if fine else "Evergreen").mesh
        var m:=ShaderMaterial.new()
        m.resource_name="HedgeTips" if fine else "HedgeCrown"
        m.shader=preload("res://hedge.gdshader")
        m.set_shader_parameter("spray",preload("res://Huaxian_Foliage_69994b.png") if fine else preload("res://Huaxian_Foliage_449344.png"))
        m.set_shader_parameter("ground",ground)
        m.set_shader_parameter("fine",fine)
        materials.append(m)
        foliage.append(m)
        for key in tiles:
            var tile:=MultiMeshInstance3D.new()
            var mm:=MultiMesh.new()
            mm.transform_format=MultiMesh.TRANSFORM_3D
            mm.use_custom_data=true
            mm.mesh=mesh
            if prepared:
                var buffer:PackedFloat32Array=tiles[key]
                mm.instance_count=buffer.size() >> 4
                mm.buffer=buffer
            else:
                var group:Array=tiles[key]
                mm.instance_count=group.size()
                for j in group.size():
                    mm.set_instance_transform(j,group[j][0])
                    mm.set_instance_custom_data(j,group[j][1])
            tile.name=m.resource_name+"_%d_%d"%[key.x,key.y]
            tile.multimesh=mm
            tile.material_override=m
            tile.extra_cull_margin=.12
            if fine:
                tile.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
                detail_tiles.append(tile)
            campus.add_child(tile)
    source.free()

func populate(tiles:Dictionary,world:Transform3D,origin:Vector3,size:Vector2,height:float,rng:RandomNumberGenerator):
    var cols:=maxi(1,roundi(size.x/.69))
    var rows:=maxi(1,roundi(size.y/.69))
    var dx:=size.x/cols
    var dz:=size.y/rows
    for i in cols:
        for j in rows:
            var x:=i+rng.randf_range(.42,.58)
            var z:=j+rng.randf_range(.42,.58)
            var point:=world*(origin+Vector3(x*dx,0.,z*dz))
            var key:=Vector2i(floori(point.x/TILE),floori(point.z/TILE))
            if not tiles.has(key):tiles[key]=[]
            var h:=height*(rng.randf_range(.87,1.13)+.075*sin(point.x*1.27+point.z*1.71))
            var scale:=Vector3(1.39*dx,h,1.39*dz)
            var basis:=Basis(Vector3.UP,rng.randf()*TAU).scaled(scale)
            var data:=Color(rng.randf(),rng.randf(),rng.randf(),rng.randf())
            tiles[key].append([Transform3D(basis,point),data])
            crowns+=1

