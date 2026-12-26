extends RefCounted
const RAIN=preload("res://Baked/PaneRain.res")
var recipe:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://Baked/entry_glass.json"))
var surfaces:Array[ShaderMaterial]=[]
var painted:Dictionary={}

func make_pane(guard:=false)->ShaderMaterial:
    var mat=ShaderMaterial.new()
    var row=recipe["Guard" if guard else "Pane"]
    mat.shader=preload("res://guard_glass.gdshader") if guard else preload("res://window.gdshader")
    mat.set_shader_parameter("dry_roughness",row[0])
    mat.set_shader_parameter("glass_ior",row[1])
    mat.set_shader_parameter("tint",Vector3(row[2][0],row[2][1],row[2][2]))
    mat.set_shader_parameter("beads",RAIN)
    if not guard:mat.set_shader_parameter("open_width",Vector3.ZERO)
    surfaces.append(mat)
    return mat

func apply_trim(mesh:MeshInstance3D):
    var gate=mesh.name=="Gate"
    for i in mesh.mesh.get_surface_count():
        var original=mesh.mesh.surface_get_material(i)
        if not original is StandardMaterial3D:continue
        if gate and original.resource_name=="FacadeGlass1" and original.albedo_texture:
            var glass=make_pane(true)
            glass.set_shader_parameter("facade",original.albedo_texture)
            mesh.set_surface_override_material(i,glass)
        elif original.resource_name==("272e31" if gate else "273341"):
            var key="GuardFrame" if gate else "Frame"
            if not painted.has(key):
                var row=recipe[key]
                var frame=original.duplicate()
                frame.roughness=row[0]
                frame.metallic=0.
                frame.albedo_color=Color(row[2][0],row[2][1],row[2][2]).linear_to_srgb()
                painted[key]=frame
            mesh.set_surface_override_material(i,painted[key])

func set_rain(film:float,fall:float):
    for pane in surfaces:pane.set_shader_parameter("pane_water",Vector2(film,fall))