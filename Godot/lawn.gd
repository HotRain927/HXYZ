extends Node3D
# All cells of one layer share a single instancing buffer. Stream only
# occupied cells and let the renderer cull their individual bounding boxes.
const SIZE:=[4,8]
const SIDE:=[27,21]
const RADII:=[[5.,14.],[7.,20.],[10.,26.],[13.,33.]]
var cells:Image
var grids:Array[MultiMesh]=[]
var materials:Array[ShaderMaterial]=[]
var pools:=[[],[]]
var live:=[{},{}]
var idle:=[[],[]]
var previous:=[Vector3i.MAX,Vector3i.MAX]
var quality_level:=2

func install(weather:Array[ShaderMaterial],prepared:Resource=null):
    cells=prepared.get_meta("lawn_cells") if prepared else preload("res://lawn_cells.png").get_image()
    for k in 2:
        var mm:=MultiMesh.new()
        mm.transform_format=MultiMesh.TRANSFORM_3D
        mm.mesh=fan(k)
        mm.instance_count=SIDE[k]*SIDE[k]
        for i in mm.instance_count:mm.set_instance_transform(i,Transform3D.IDENTITY)
        var mat:=ShaderMaterial.new()
        mat.shader=preload("res://lawn.gdshader")
        mat.set_shader_parameter("terrain",preload("res://landscape.png"))
        mat.set_shader_parameter("side",SIDE[k])
        mat.set_shader_parameter("spacing",float(SIZE[k])/SIDE[k])
        mat.set_shader_parameter("tall",k==1)
        grids.append(mm)
        materials.append(mat)
        weather.append(mat)
    quality(2)

func quality(level:int):
    quality_level=level
    for k in materials.size():
        materials[k].set_shader_parameter("radius",RADII[level][k])
        for tile in pools[k]:
            tile.visibility_range_end=RADII[level][k]+SIZE[k]*.75+1.
        previous[k]=Vector3i.MIN

func new_cell(k:int) -> MultiMeshInstance3D:
    var tile:=MultiMeshInstance3D.new()
    var size:float=SIZE[k]
    tile.multimesh=grids[k]
    tile.material_override=materials[k]
    tile.custom_aabb=AABB(Vector3(-.28,-.12,-.28),Vector3(size+.56,1.86,size+.56))
    tile.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    tile.gi_mode=GeometryInstance3D.GI_MODE_DISABLED
    tile.layers=4
    tile.visibility_range_end=RADII[quality_level][k]+size*.75+1.
    add_child(tile)
    return tile

# Quantise at half the cell width. Test the closest point of each candidate
# against the whole camera bin, so a tile never disappears inside the fade.
func follow(eye:Vector3):
    for k in 2:
        var size:int=SIZE[k]
        var radius:float=RADII[quality_level][k]
        var step:=size >> 1
        var centre:=Vector3i.MAX
        if eye.y<=radius+1. and eye.y>=-radius:
            centre=Vector3i(floori(eye.x/step),0,floori(eye.z/step))
        if centre==previous[k]:continue
        previous[k]=centre
        var desired:={}
        if centre.y==0:
            var x0:=centre.x*step
            var z0:=centre.z*step
            var limit:=radius+.28
            for z in range(floori((z0-limit)/size),floori((z0+step+limit)/size)+1):
                var row:=(z*size+464)>>2
                if row<0 or row>=cells.get_height():continue
                var dz:=maxi(0,maxi(z0-(z+1)*size,z*size-z0-step))
                for x in range(floori((x0-limit)/size),floori((x0+step+limit)/size)+1):
                    var dx:=maxi(0,maxi(x0-(x+1)*size,x*size-x0-step))
                    if dx*dx+dz*dz>limit*limit:continue
                    var col:=(x*size+560)>>2
                    if col<0 or col>=cells.get_width() or cells.get_pixel(col,row)[k]<.5:continue
                    desired[Vector2i(x,z)]=true
        var active:Dictionary=live[k]
        var free_tiles:Array=idle[k]
        for key in active.keys():
            if desired.has(key):continue
            var old:MultiMeshInstance3D=active[key]
            old.visible=false
            free_tiles.append(old)
            active.erase(key)
        for key in desired:
            if active.has(key):continue
            var tile:MultiMeshInstance3D
            if free_tiles.is_empty():
                tile=new_cell(k)
                pools[k].append(tile)
            else:
                tile=free_tiles.pop_back()
            tile.position=Vector3(key.x*size,0.,key.y*size)
            tile.visible=true
            active[key]=tile

# Curved short blades mixed with a sparser layer of taller, broad tips.
func fan(k:int) -> ArrayMesh:
    var rng:=RandomNumberGenerator.new()
    rng.seed=9654+k
    var st:=SurfaceTool.new()
    st.begin(Mesh.PRIMITIVE_TRIANGLES)
    for j in (11 if k==0 else 8):
        var a:=j*2.4
        var face:=Vector3(cos(a),0,sin(a))
        var axis:=face.cross(Vector3.UP)
        var foot:=face*rng.randf_range(.009,.069)
        var height:=rng.randf_range(.072,.158) if k==0 else rng.randf_range(.125,.24)
        var width:=rng.randf_range(.006,.012) if k==0 else rng.randf_range(.01,.018)
        var bend:=face*rng.randf_range(.045,.12)
        var tip:=foot+Vector3.UP*height+bend
        var mid:=foot+Vector3.UP*height*.62+bend*.32
        # Twist through the middle instead of a single planar silhouette.
        var turn:=axis.rotated(Vector3.UP,rng.randf_range(-.46,.46))
        tip+=axis*rng.randf_range(-.019,.019)
        var verts:=[foot-axis*width,foot+axis*width,mid-turn*width*.68,mid+turn*width*.68,tip]
        for idx in [0,1,2,1,3,2,2,3,4]:
            st.set_uv(Vector2(float(j)/(10. if k==0 else 7.),[0.,0.,.62,.62,1.][idx]))
            st.set_normal((Vector3.UP+face*.44).normalized())
            st.add_vertex(verts[idx])
    st.index()
    return st.commit()
