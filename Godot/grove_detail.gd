extends RefCounted

# Preserve the imported paving and planters. Only replace the two furniture surfaces.
static func refine(site:MeshInstance3D):
    var base=ArrayMesh.new()
    var wood:StandardMaterial3D
    for i in site.mesh.get_surface_count():
        var mat=site.mesh.surface_get_material(i)
        if mat.resource_name=="Timber":
            wood=mat.duplicate()
            wood.albedo_color*=Color(.69,.72,.74)
        elif mat.resource_name!="74818b":
            base.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,site.mesh.surface_get_arrays(i))
            base.surface_set_material(base.get_surface_count()-1,mat)
    if not wood:return
    site.mesh=base
    var rng=RandomNumberGenerator.new()
    rng.seed=1247
    var parts={}
    var centres:Array=JSON.parse_string(FileAccess.get_file_as_string("res://grove_centres.json"))
    assert(centres.size()==28)
    for row in 4:
        for j in 7:
            var point=centres[row*7+j]
            var center=Vector3(point[0],0,-point[1])
            for i in 8:
                var rot=Basis(Vector3.UP,TAU*(i+.5)/8)
                place(parts,"slats",rot,center,Color.WHITE)
                for offset in [-.51,.51]:
                    for r in [1.78,2.18]:
                        place(parts,"steel",rot.scaled_local(Vector3(.048,.39,.054)),center+rot*Vector3(r,.285,offset),Color.WHITE)
                    for y in [.099,.477]:
                        place(parts,"steel",rot.scaled_local(Vector3(.447,.037,.054)),center+rot*Vector3(1.98,y,offset),Color.WHITE)
                place(parts,"rail",rot.scaled_local(Vector3(.065,.076,1.64)),center+rot*Vector3(1.98,.441,0),Color.WHITE)
            for i in 5:
                var a=i*TAU/5+rng.randf()
                var d=Vector3(cos(a),0,sin(a))
                var start=center+d*rng.randf_range(.2,.52)
                start.y=.29
                var tip=center+d*rng.randf_range(.65,1.23)+Vector3.UP*rng.randf_range(3.5,4.3)
                var mid=start.lerp(tip,.57)+d*.13
                branch(parts,start,mid,.065)
                branch(parts,mid,tip,.046)
                branch(parts,mid,tip.lerp(center+Vector3.UP*4,.68),.029)
                place(parts,"crown",Basis.IDENTITY.scaled(Vector3(.84,.83,.86)),tip,Color("537438").lerp(Color("879d48"),rng.randf()))
            for i in 115:
                var a=rng.randf()*TAU
                var pos=center+Vector3(cos(a),0,sin(a))*sqrt(rng.randf())*1.39
                pos.y=rng.randf_range(.34,.47)
                var b=Basis(Vector3.UP,a)*Basis(Vector3.RIGHT,rng.randf_range(-.6,.6))
                place(parts,"shrub",b.scaled_local(Vector3(.32,rng.randf_range(.18,.36),.28)),pos,Color("294326").lerp(Color("77883c"),rng.randf()))
    for key in parts:
        var mesh:Mesh=BoxMesh.new()
        var mat=StandardMaterial3D.new()
        mat.vertex_color_use_as_albedo=true
        if key=="slats":
            mesh=seat()
            mat=wood
        elif key=="steel":
            mat.albedo_color=Color("929b9e")
            mat.metallic=.55
            mat.roughness=.39
        elif key=="rail":mat.albedo_color=Color("302c27")
        elif key=="trunk":
            mesh=CylinderMesh.new()
            mesh.top_radius=.72
            mesh.bottom_radius=1
            mesh.height=1
            mesh.radial_segments=7
            mat.albedo_color=Color("514537")
        else:
            mesh=leaves(125 if key=="crown" else 19)
            mat.cull_mode=BaseMaterial3D.CULL_DISABLED
            mat.albedo_color=Color(.55,.62,.42)
            mat.roughness=.94
        if mesh is PrimitiveMesh:mesh.material=mat
        else:mesh.surface_set_material(0,mat)
        var mm=MultiMesh.new()
        mm.transform_format=MultiMesh.TRANSFORM_3D
        mm.use_colors=true
        mm.mesh=mesh
        mm.instance_count=parts[key].size()
        for i in mm.instance_count:
            mm.set_instance_transform(i,parts[key][i][0])
            mm.set_instance_color(i,parts[key][i][1])
        var node=MultiMeshInstance3D.new()
        node.multimesh=mm
        site.add_child(node)
        node.global_transform=Transform3D.IDENTITY

static func place(parts,key,b,p,color):
    if not parts.has(key):parts[key]=[]
    parts[key].append([Transform3D(b,p),color])

static func branch(parts,p,q,r):
    var b=Basis(Quaternion(Vector3.UP,(q-p).normalized()))
    place(parts,"trunk",b.scaled_local(Vector3(r,p.distance_to(q),r)),(p+q)*.5,Color.WHITE)

static func seat():
    var st=SurfaceTool.new()
    st.begin(Mesh.PRIMITIVE_TRIANGLES)
    for i in 6:
        var r=1.72+i*.089
        var pts=[]
        for y in [.496,.549]:
            for x in [r,r+.079]:
                for sign_z in [-1,1]:
                    pts.append(Vector3(x,y,sign_z*(x*tan(PI/8)-.003)))
        for face in [[4,6,7,5],[0,1,3,2],[0,4,5,1],[2,3,7,6],[0,2,6,4],[1,5,7,3]]:
            var n=Plane(pts[face[0]],pts[face[1]],pts[face[2]]).normal
            for k in [0,1,2,0,2,3]:
                var v=pts[face[k]]
                st.set_normal(n)
                st.set_uv(Vector2(v.z*.58+.5,v.x+v.y+i*.18))
                st.add_vertex(v)
    st.generate_tangents()
    return st.commit()

static func leaves(count):
    var rng=RandomNumberGenerator.new()
    rng.seed=57
    var st=SurfaceTool.new()
    st.begin(Mesh.PRIMITIVE_TRIANGLES)
    for i in count:
        var a=rng.randf()*TAU
        var d=Vector3(cos(a),rng.randf_range(-.65,1.1),sin(a)).normalized()
        var p=d*rng.randf_range(.08,.84)
        var side=Vector3(-sin(a),0,cos(a))*.166
        var tip=p+d*.39+Vector3.UP*.16
        var mid=(p+tip)*.5
        var tint=Color.WHITE*(.48+.38*(p.y+.5)+rng.randf()*.16)
        tint.a=1
        for v in [p,mid+side,tip,p,tip,mid-side]:
            st.set_color(tint)
            st.set_normal((d+Vector3.UP*1.25).normalized())
            st.add_vertex(v)
    return st.commit()
