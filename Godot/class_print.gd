extends RefCounted
const Board=preload("res://teaching_board.gd")

static func build():
    var st=SurfaceTool.new()
    st.begin(Mesh.PRIMITIVE_TRIANGLES)
    # Leave the ruled right leaf uncovered. Share dimensions with the writing canvas.
    panel(st,-6.161,Board.CENTER+Board.WRITE_OFFSET,Board.HEIGHT,Board.WRITE_WIDTH,Board.WRITE_HEIGHT,0,0,512,512)
    panel(st,-6.26,-2.37,1.81,1.38,1.26,1024,0,1024,512)
    panel(st,6.24,2,1.78,6.37,1.54,0,646,2048,378)
    panel(st,6.24,2,2.99,6.85,.53,0,512,2048,134)
    var m=StandardMaterial3D.new()
    m.albedo_texture=preload("res://class_print.png")
    m.roughness=.91
    m.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
    m.cull_mode=BaseMaterial3D.CULL_DISABLED
    st.set_material(m)
    var mesh=st.commit()
    var art=SurfaceTool.new()
    art.begin(Mesh.PRIMITIVE_TRIANGLES)
    # Recess the printed dial behind the existing 3D hands.
    for i in 64:
        for p in [Vector2.ZERO,Vector2.from_angle(TAU*i/64.),Vector2.from_angle(TAU*(i+1)/64.)]:
            art.set_uv(Vector2(.25+.249*p.x,.5+.498*p.y))
            art.set_normal(Vector3.RIGHT)
            art.add_vertex(Vector3(-6.171,Board.CLOCK.y-.252*Board.CLOCK_SCALE*p.y,Board.CLOCK.x-.252*Board.CLOCK_SCALE*p.x))
    panel(art,-6.274,-3.444,2.01,.715,1.167,1024,0,512,1024)
    for p in [Vector2.ZERO,Vector2.RIGHT,Vector2.ONE,Vector2.ZERO,Vector2.ONE,Vector2.DOWN]:
        art.set_normal(Vector3.BACK)
        art.set_uv(Vector2(.752+p.x*.246,.002+p.y*.996))
        art.add_vertex(Vector3(-4.04+.519*(p.x-.5),2.27-p.y*.942,-3.889))
    var paper=m.duplicate()
    paper.albedo_texture=preload("res://class_notices.png")
    art.set_material(paper)
    return art.commit(mesh)

static func panel(st,x,z,y,w,h,u,v,du,dv):
    for p in [Vector2.ZERO,Vector2.RIGHT,Vector2.ONE,Vector2.ZERO,Vector2.ONE,Vector2.DOWN]:
        st.set_normal(Vector3(-sign(x),0,0))
        st.set_uv(Vector2((u+2+p.x*(du-4))/2048.,(v+2+p.y*(dv-4))/1024.))
        st.add_vertex(Vector3(x,y+(.5-p.y)*h,z+sign(x)*(p.x-.5)*w))

static func books():
    var rng=RandomNumberGenerator.new()
    rng.seed=343
    var items=[]
    var palette=["934531","637985","d2bf94","718876","dbd7bd","58818c","b38355","ece2d6"]
    for row in 5:
        for section in 4:
            var left=-3.58+section*1.815
            var y=.159+row*.401
            var x=left
            if (row+section)%3!=1:
                for i in rng.randi_range(6,10):
                    var t=rng.randf_range(.021,.032)
                    items.append([Vector3(x+.18,y+t*.5,-3.61),Vector3(.345,t-.002,.264),Color(palette[rng.randi()%8])])
                    y+=t
                    x=left+rng.randf_range(-.013,.013)
                x=left+.41
                y=.159+row*.401
            var end=left+rng.randf_range(1.29,1.71)
            while x<end:
                var t=rng.randf_range(.028,.068)
                var h=rng.randf_range(.243,.337)
                var z=rng.randf_range(-3.623,-3.58)
                items.append([Vector3(x+t*.5,y+h*.5,z),Vector3(t-.002,h,.222),Color(palette[rng.randi()%8])])
                if rng.randf()<.62:
                    items.append([Vector3(x+t*.5,y+.068,z+.112),Vector3(t-.006,.035,.004),Color("f7efdc")])
                x+=t
    var mm=MultiMesh.new()
    mm.transform_format=MultiMesh.TRANSFORM_3D
    mm.use_colors=true
    mm.mesh=BoxMesh.new()
    var m=StandardMaterial3D.new()
    m.vertex_color_use_as_albedo=true
    m.roughness=.84
    mm.mesh.material=m
    mm.instance_count=items.size()
    for i in items.size():
        mm.set_instance_transform(i,Transform3D(Basis.from_scale(items[i][1]),items[i][0]))
        mm.set_instance_color(i,items[i][2])
    return mm
