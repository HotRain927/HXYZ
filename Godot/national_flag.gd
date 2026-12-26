extends RefCounted

const ART=preload("res://national_flag.png")

static func finish() -> StandardMaterial3D:
    var m=StandardMaterial3D.new()
    m.albedo_texture=ART
    m.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
    m.roughness=.86
    m.cull_mode=BaseMaterial3D.CULL_DISABLED
    return m

static func classroom() -> QuadMesh:
    var plaque=QuadMesh.new()
    plaque.size=Vector2(.765,.51)
    plaque.material=finish()
    return plaque

static func hang(room:Node3D,plaque:Mesh):
    var picture=MeshInstance3D.new()
    picture.name="NationalFlag"
    picture.mesh=plaque
    picture.position=Vector3(-6.16,2.98,2.)
    picture.rotation.y=PI/2.
    picture.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    room.add_child(picture)

static func ceremony(site:MeshInstance3D):
    # Keep the plinth and staff. Replace the detached stars and the old cloth
    # with one continuous two-sided surface. UVs follow distance along folds.
    var base=ArrayMesh.new()
    for i in site.mesh.get_surface_count():
        var mat=site.mesh.surface_get_material(i)
        if mat.resource_name in ["e52126","fabb58"]:continue
        base.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,site.mesh.surface_get_arrays(i))
        base.surface_set_material(base.get_surface_count()-1,mat)
    var tip=SphereMesh.new()
    tip.radius=.115
    tip.height=.23
    var metal=StandardMaterial3D.new()
    metal.albedo_color=Color("e4ae4d")
    metal.metallic=.65
    metal.roughness=.32
    var ball=MeshInstance3D.new()
    ball.mesh=tip
    ball.material_override=metal
    ball.position=Vector3(0,20.69,-34)
    site.add_child(ball)
    var st=SurfaceTool.new()
    st.begin(Mesh.PRIMITIVE_TRIANGLES)
    st.set_material(finish())
    const N=80
    var top=Vector3(.065,20.39,-34.)
    for i in N:
        var angle=.36*sin((i+.5)*TAU*1.35/N)
        var next=top+Vector3(cos(angle),0,sin(angle))*3.6/N
        for q in [Vector2.ZERO,Vector2.RIGHT,Vector2.ONE,Vector2.ZERO,Vector2.ONE,Vector2.DOWN]:
            var u=(i+q.x)/N
            var a=.36*sin(u*TAU*1.35)
            st.set_normal(Vector3(-sin(a),0,cos(a)))
            st.set_uv(Vector2(u,q.y))
            st.add_vertex(top.lerp(next,q.x)+Vector3.DOWN*2.4*q.y)
        top=next
    st.index()
    st.commit(base)
    site.mesh=base
