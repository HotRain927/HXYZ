extends RefCounted
# Mesh-local finishes keep the hall, lectern and outdoor paving independent.
var finishes={}
var wall_mesh:Mesh
const Board=preload("res://teaching_board.gd")
const Layout=preload("res://study_layout.gd")
var desk_mesh:Mesh
var distance_mesh:Mesh
var fixtures:Mesh
var shared_desks:=MultiMesh.new()
var finish_desk:=ShaderMaterial.new()
var pane:Mesh
var unit_box=BoxMesh.new()
var unit_pipe=CylinderMesh.new()
var unit_ball=SphereMesh.new()
var batches={}
var surfaces={}

func coat(rgb, rough=.6, metal=0.):
    var mat=StandardMaterial3D.new()
    mat.albedo_color=Color(rgb)
    mat.roughness=rough
    mat.metallic=metal
    return mat

const MICRO=preload("res://Baked/FinishMicro.png")
const WOOD=preload("res://Baked/Veneer.png")

func powder(rgb,insert=false):
    var mat=ShaderMaterial.new()
    mat.shader=preload("res://powder.gdshader")
    mat.set_shader_parameter("micro",MICRO)
    mat.set_shader_parameter("panel",preload("res://Baked/Powder.png"))
    mat.set_shader_parameter("insert",insert)
    mat.set_shader_parameter("tint",Color(rgb))
    return mat

func laminated(wood):
    var m=ShaderMaterial.new()
    m.shader=preload("res://classroom_finish.gdshader")
    m.set_shader_parameter("maple",wood)
    m.set_shader_parameter("bake_map",preload("res://Baked/DeskEdges.png") if wood else preload("res://Baked/PupilFloor.res"))
    m.set_shader_parameter("micro",MICRO)
    m.set_shader_parameter("tint",Color("dfbc86") if wood else Color("999b9e"))
    m.set_shader_parameter("finish_map",preload("res://Baked/Tiles_Color.png"))
    m.set_shader_parameter("detail",WOOD if wood else preload("res://Baked/Tiles_NR.png"))
    return m

func hall_finish(rgb,kind):
    var mat=ShaderMaterial.new()
    mat.shader=preload("res://hall_finish.gdshader")
    mat.set_shader_parameter("finish",kind)
    mat.set_shader_parameter("tint",Color(rgb))
    mat.set_shader_parameter("noise_map",preload("res://weather_noise.png"))
    mat.set_shader_parameter("wood_map",WOOD)
    mat.set_shader_parameter("micro",MICRO)
    return mat

func fabric(rgb):
    var mat=ShaderMaterial.new()
    mat.shader=preload("res://curtain.gdshader")
    mat.set_shader_parameter("cloth",Color(rgb))
    mat.set_shader_parameter("micro",MICRO)
    return mat

func _init():
    var fans=ShaderMaterial.new()
    fans.shader=preload("res://ceiling_fan.gdshader")
    fans.set_shader_parameter("micro",MICRO)
    var pages=ShaderMaterial.new()
    pages.shader=preload("res://desk_items.gdshader")
    var flask=pages.duplicate()
    flask.set_shader_parameter("flask",true)
    var screen=coat("141b20",.14)
    screen.clearcoat_enabled=true
    screen.clearcoat=.52
    screen.clearcoat_roughness=.1
    var glaze=hall_finish("eceeea",1)
    var jamb=powder("8a8c98")
    var lever=coat("353537",.27,.61)
    var steel=powder("888c89")
    var maple=laminated(true)
    finishes={
        "Door":{"273749":jamb,"30415a":powder("9e9eac",true),"232f42":powder("82889c"),
          "838b98":coat("3b3c43",.31,.4),"c3cad1":lever,"25272f":coat("292b30"),"74818b":lever},
        "Room":{"384d5b":jamb,"354959":jamb,"273749":coat("9197a4",.42,.12),
          "Tiles":laminated(false),"Timber":coat("818789",.44,.13),"Maple":coat("805338",.42),
          "d5d4c7":coat("949899",.51,.1),"e3e0d5":coat("e4e6e8",.27),
          "254b44":coat("203e35",.49),"1b3037":screen,"292d36":coat("343941",.32,.28),
          "868d94":hall_finish("777b7d",0),"737980":coat("64676a",.4),
          "d8dedf":glaze,"e2e6e5":glaze,"a9b6bc":coat("ced2cf",.49),"b1bfc4":coat("ced2cf",.49),
          "d9b57f":hall_finish("e7be87",2),"b68a55":hall_finish("d9a971",2),
          "a5794e":hall_finish("b68b59",2),"c39a67":hall_finish("d9aa78",2),
          "bd945e":hall_finish("d7ac73",2),"cb9e64":hall_finish("e2b47d",2),
          "bc9564":hall_finish("c79d6b",2),
          "d54532":hall_finish("ca3a32",4),"a5261e":coat("94241f",.39,.18),
          "b1ab9f":fabric("bcafa1"),"d7cfc2":fabric("d9cebd")},
        "Bay":{"a03b45":hall_finish("ab3e46",5),"e3e6e1":glaze,"416a91":hall_finish("236b97",3),"284b72":hall_finish("14547b",3),
          "6089af":hall_finish("4187b0",3),"4b759e":hall_finish("367ba5",3),
          "274361":coat("163c50",.32),"527ca1":hall_finish("357faa",3)},
        "Fitout":{"Plaster":fans,"f0e6ca":pages,"98b7ae":flask,
          "Maple":maple,"70808c":steel,"74818b":steel,"a3adb3":powder("989c99"),
          "486993":coat("414d86",.65),"9da4a7":coat("d8d9d5",.45,.18),"303843":coat("34373a",.63)}
    }
    unit_pipe.radial_segments=12
    unit_pipe.rings=0
    unit_pipe.height=1.
    unit_ball.radial_segments=16
    unit_ball.rings=7
    unit_ball.height=1.
    pane=BoxMesh.new()
    pane.size=Vector3(1.215,.763,.009)
    var glass=coat("89969f",.27)
    glass.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
    glass.albedo_color.a=.48
    pane.material=glass
    wall_equipment()
    wall_mesh=commit()
    desks()

static func add_detail(parent,title,mesh,pos,limit,margin:=0.):
    var part=MeshInstance3D.new()
    part.name=title
    part.mesh=mesh
    part.position=pos
    part.visibility_range_end=limit
    part.visibility_range_end_margin=margin
    part.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    parent.add_child(part)

var dressed_room:ArrayMesh

func dress_windows(node:MeshInstance3D):
    if not dressed_room:
        dressed_room=preload("res://pleated_curtain.gd").dress(node.mesh)
        Board.fit(dressed_room)
    node.mesh=dressed_room

func apply(node:MeshInstance3D,group:String):
    if group=="Fitout":
        if not fixtures:fixtures=keep_fixtures(node.mesh)
        node.mesh=fixtures
        node.visibility_range_end=62.
    var palette=finishes[group]
    for i in node.mesh.get_surface_count():
        var mat=node.mesh.surface_get_material(i)
        if mat and palette.has(mat.resource_name):
            node.set_surface_override_material(i,palette[mat.resource_name])
    if group=="Room":
        for sign_x in [-1,1]:
            # Match the two ceiling fixtures modelled in 03_School.py.
            var downlight=SpotLight3D.new()
            downlight.name="HallLamp"+str(sign_x)
            downlight.position=Vector3(sign_x*3.,3.65,-5.92)
            downlight.rotation.x=-PI*.5
            downlight.light_color=Color("fff1da")
            downlight.light_energy=2.2
            downlight.light_specular=.38
            downlight.spot_angle=54.
            downlight.spot_range=5.35
            downlight.spot_attenuation=1.05
            downlight.light_bake_mode=Light3D.BAKE_DISABLED
            downlight.distance_fade_enabled=true
            downlight.distance_fade_begin=17.
            downlight.distance_fade_length=10.
            node.add_child(downlight)
            add_detail(node,"Transom"+str(sign_x),pane,Vector3(sign_x*5.14,2.75,-4.057),29.)
        # One wide beam for the three linked chalkboard luminaires.
        var board=SpotLight3D.new()
        board.name="BoardLamp"
        board.position=Vector3(-4.63,3.27,2.)
        board.rotation=Vector3(-.74,PI*.5,0.)
        board.spot_range=5.35
        board.spot_angle=69.
        board.spot_angle_attenuation=.58
        board.spot_attenuation=.82
        board.light_energy=1.35
        board.light_specular=.09
        board.light_color=Color("fff6e7")
        board.light_bake_mode=Light3D.BAKE_DISABLED
        board.distance_fade_enabled=true
        board.distance_fade_begin=12.
        board.distance_fade_length=5.
        node.add_child(board)
        add_detail(node,"ClassEquipment",wall_mesh,Vector3.ZERO,23.)
    if group=="Fitout":
        var group_node=MultiMeshInstance3D.new()
        group_node.name="PupilDesks"
        group_node.multimesh=shared_desks
        group_node.material_override=finish_desk
        group_node.visibility_range_end=11.5
        node.add_child(group_node)
        add_detail(node,"DeskDetails",desk_mesh,Vector3.ZERO,14.)
        add_detail(node,"DeskDistance",distance_mesh,Vector3.ZERO,62.)
        var far_mesh=node.get_node("DeskDistance")
        far_mesh.visibility_range_begin=group_node.visibility_range_end
        # Identical centres and margins prevent both models from disappearing
        # or drawing on top of one another as the camera crosses the threshold.
        var bounds=shared_desks.get_aabb().merge(distance_mesh.get_aabb())
        group_node.custom_aabb=bounds
        far_mesh.custom_aabb=bounds

# Combine the small parts by finish once, then instance the result in all rooms.
func shape(prim,c,p,size,b=Basis.IDENTITY,kind=0):
    if not batches.has(kind):
        var st=SurfaceTool.new()
        st.begin(Mesh.PRIMITIVE_TRIANGLES)
        batches[kind]=st
    if not surfaces.has(prim):surfaces[prim]=prim.get_mesh_arrays()
    var a=surfaces[prim]
    var tool:SurfaceTool=batches[kind]
    var color=Color(c)
    for i in a[Mesh.ARRAY_INDEX]:
        tool.set_color(color)
        tool.set_normal((b*(a[Mesh.ARRAY_NORMAL][i]/size)).normalized())
        tool.add_vertex(p+b*(a[Mesh.ARRAY_VERTEX][i]*size))

func box(c,x,y,z,w,h,d,kind=0):
    shape(unit_box,c,Vector3(x,y,z),Vector3(w,h,d),Basis.IDENTITY,kind)

func line(c,p,q,diameter,kind=0):
    var axis=Basis(Quaternion(Vector3.UP,(q-p).normalized()))
    shape(unit_pipe,c,(p+q)*.5,Vector3(diameter,p.distance_to(q),diameter),axis,kind)

func wire(c,points,d):
    for i in range(1,points.size()):line(c,points[i-1],points[i],d)

func commit():
    var mesh=ArrayMesh.new()
    for k in batches:
        var st:SurfaceTool=batches[k]
        var m=StandardMaterial3D.new()
        m.vertex_color_use_as_albedo=true
        m.vertex_color_is_srgb=true
        m.roughness=[.63,.22,.42][k]
        if k==1:m.metallic=.32
        if k==2:
            m.emission_enabled=true
            m.emission=Color("fffdf4")
            m.emission_energy_multiplier=1.23
        st.index()
        st.set_material(m)
        st.commit(mesh)
    batches.clear()
    return mesh

func camera(p):
    line("e1e0db",p,p+Vector3.DOWN*.088,.188)
    line("939698",p+Vector3.DOWN*.087,p+Vector3.DOWN*.10,.17)
    shape(unit_ball,"181d26",p+Vector3.DOWN*.103,Vector3(.155,.144,.155),Basis.IDENTITY,1)
    shape(unit_ball,"283b4c",p+Vector3(.063,-.126,0),Vector3(.046,.048,.048),Basis.IDENTITY,1)
    box("514e47",p.x+.094,p.y-.049,p.z,.004,.007,.027)

func wall_equipment():
    # Five sliders per panel sit in the underside of the existing pelmet.
    for x in [-6.02,-2.61,2.61,6.02]:
        for j in range(-2,3):
            box("989793",x+j*.109,3.388,7.614,.028,.058,.072,1)
    # Black monitor speaker at the windows, grey PA receiver by the door.
    box("c1c0b8",-6.026,3.041,-3.367,.468,.53,.39)
    box("a8a79f",-5.786,3.041,-3.367,.018,.478,.34)
    box("e4e3da",-6.214,2.982,-2.954,.21,.364,.34)
    line("45494b",Vector3(-6.112,2.982,-2.954),Vector3(-6.093,2.982,-2.954),.261)
    for j in range(-8,9):
        box("d6d5cd",-6.088,2.982,-2.954+j*.016,.009,.274,.007)
    for j in range(4):
        box("373d3c",-5.774,2.851,-3.43+.033*j,.008,.014,.019)
    for j in range(19):
        box("121518",-5.785,2.858+j*.02,7.367,.014,.012,.292)
    box("b4b5af",-5.776,2.863,7.367,.012,.028,.072)
    box("e2dfd7",-6.308,2.639,-3.298,.057,1.216,.042)
    wire("74767a",[Vector3(-6.25,3.18,-3.48),Vector3(-6.28,3.18,-3.91),Vector3(-6.28,3.27,-3.96),Vector3(-6.28,3.51,-3.89),Vector3(-6.28,3.51,-4.07)],.018)
    # Ceiling drop, wall mount and equipment box.
    line("e4e2dc",Vector3(-1.35,3.75,2),Vector3(-1.35,3.18,2),.035)
    camera(Vector3(-1.35,3.18,2))
    box("e5e4da",-6.139,2.839,7.177,.433,.057,.22)
    camera(Vector3(-5.994,2.811,7.177))
    box("dfdede",-6.251,1.978,6.08,.192,.454,.384)
    box("acaead",-6.149,1.978,6.08,.02,.419,.349)
    box("e4e8e5",-6.132,1.981,6.08,.014,.064,.148)
    box("d5d6d2",-6.161,2.402,6.08,.38,.086,.082)
    line("dddeda",Vector3(-6.06,2.46,6.08),Vector3(-5.863,2.404,6.08),.138)
    line("1d2630",Vector3(-5.86,2.404,6.08),Vector3(-5.844,2.40,6.08),.098,1)
    wire("3f4141",[Vector3(-6.06,2.83,7.35),Vector3(-6.16,2.617,7.32),Vector3(-6.276,2.611,7.109),Vector3(-6.276,2.63,6.08),Vector3(-6.276,2.174,6.08)],.013)
    # Board lamps hang parallel to the chalk tray.
    # Only the outer edge of the door-side leaf carries a narrow ruled grid.
    # Keep the ruling visible when the chalk canvas is attached at x=-6.169.
    for j in 3:box("819087",-6.162,Board.HEIGHT,Board.GRID_START+j*Board.GRID_WIDTH*.5,.006,Board.WRITE_HEIGHT,.005)
    for j in 15:box("819087",-6.162,Board.HEIGHT+(j-7)*Board.WRITE_HEIGHT/14.,Board.GRID_START+Board.GRID_WIDTH*.5,.006,.004,Board.GRID_WIDTH)
    for z in [.37,2.,3.63]:
        for t in [-.52,.52]:
            box("929391",-5.57,3.558,z+t,.011,.394,.011)
        box("b6b7b3",-5.57,3.341,z,.154,.088,1.376)
        box("f5f4ec",-5.59,3.29,z,.128,.019,1.334,2)
    for z in [-2.02,6.013]:
        box("e5e4dd",-6.302,.335,z,.053,.123,.132)
        box("303132",-6.259,.335,z,.044,.073,.054)
    wire("333436",[Vector3(-6.117,Board.TRAY_Y-.004,Board.GRID_START+.067),Vector3(-6.23,.584,-.188),Vector3(-6.262,.248,-.878),Vector3(-6.26,.17,-1.785),Vector3(-6.23,.15,-1.92),Vector3(-6.22,.208,-2.02),Vector3(-6.225,.335,-2.02)],.014)
    # White tile joints, right angle trim and a raised kick plate on the lectern.
    for y in [.39,.784,1.18]:
        box("c5c8c7",-6.32,y,2,.007,.006,11.94)
    for z in range(-3,8):
        box("c3c6c5",-6.32,.597,z,.007,1.15,.005)
    box("52575a",-4.612,.117,2,.025,.133,1.789)
    box("636968",-4.61,.923,2,.025,.036,1.792)
    for z in [1.17,2.83]:
        box("9a9d98",-4.61,.535,z,.021,.731,.042)


func keep_fixtures(old:Mesh)->ArrayMesh:
    # The export joins desks, fans, chalk and lettering. Keep only triangles
    # outside the old desks' volume. Do this once for the entire building set.
    var mesh=ArrayMesh.new()
    for i in old.get_surface_count():
        # Two leftover curtain blocks overlap the first panel and its track.
        if old.surface_get_material(i).resource_name=="dfd3b7":continue
        var arrays=old.surface_get_arrays(i)
        Board.move_chalk(arrays,old.surface_get_material(i).resource_name)
        var v=arrays[Mesh.ARRAY_VERTEX]
        var idx=arrays[Mesh.ARRAY_INDEX]
        var kept=PackedInt32Array()
        for k in range(0,idx.size(),3):
            var p=v[idx[k]]
            # Original ceiling fixtures occupy a separate band above the desks.
            if p.y>2.81 and absf(p.x)<4.6:continue
            if p.y<1.13 and p.x> -3.6 and p.x<5.5 and p.z> -2.55 and p.z<6.5:continue
            kept.append(idx[k])
            kept.append(idx[k+1])
            kept.append(idx[k+2])
        if kept.is_empty():continue
        arrays[Mesh.ARRAY_INDEX]=kept
        mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
        var original:=old.surface_get_material(i)
        if original.resource_name=="Plaster":
            # The bottle caps used to share the white fan paint.
            original=original.duplicate()
            original.resource_name="BottleCaps"
        mesh.surface_set_material(mesh.get_surface_count()-1,original)
    var ceiling:ArrayMesh=preload("res://Baked/ClassCeiling.res")
    mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,ceiling.surface_get_arrays(0),[],{.014:ceiling.get_meta("proxy")})
    var tag:=StandardMaterial3D.new()
    tag.resource_name="Plaster"
    mesh.surface_set_material(mesh.get_surface_count()-1,tag)
    return mesh

func desks():
    finish_desk.shader=preload("res://pupil_desk.gdshader")
    finish_desk.set_shader_parameter("micro",MICRO)
    finish_desk.set_shader_parameter("veneer",WOOD)
    shared_desks.transform_format=MultiMesh.TRANSFORM_3D
    shared_desks.mesh=preload("res://Baked/PupilDesk.res")
    shared_desks.instance_count=int(Layout.config.rows)*Layout.config.columns.size()
    var rng=RandomNumberGenerator.new()
    rng.seed=1403
    var colors=["426878","b17552","9a3f38","388686","6f839c","ddbc7a"]
    for i in int(Layout.config.rows):
        for j in Layout.config.columns.size():
            var pos=Layout.center(i,j)
            var x=pos.x
            var z=pos.z
            var n=i*Layout.config.columns.size()+j
            shared_desks.set_instance_transform(n,Transform3D(Basis.from_scale(Vector3(1./Layout.config.scale,1,1)),pos))
            # Upper and lower trays have the same opening height but different
            # depths. Keep each pile behind its own folded front lip.
            for shelf in 2:
                var base_y=.5915 if shelf==0 else .4275
                var front=.201 if shelf==0 else .148
                var length=.305 if shelf==0 else .246
                var edge=(front-rng.randf_range(.009,.035))/Layout.config.scale
                var offset_z=(.122 if (n+shelf)%2==0 else -.115)
                for k in rng.randi_range(1,4) if (n+3*shelf)%7!=0 else 0:
                    var y=base_y+.011+k*.022
                    var shift=rng.randf_range(-.018,.018)
                    var spine=edge-rng.randf_range(0.,.013)
                    box("d8d2c1",x+spine-length*.5,y,z+offset_z+shift,length,.022,.207)
                    box(colors[(k+n+shelf)%6],x+spine,y,z+offset_z+shift,.006,.022,.208)
            if n%5 in [0,2,3]:
                # Two gently raised pages, printed rules and a coloured spine.
                box(colors[n%6],x,.782,z-.058,.315,.005,.415)
                for side in [-1,1]:
                    var page=Vector3(x,.797,z-.058+side*.101)
                    var tilt=Basis(Vector3.RIGHT,side*.075)
                    shape(unit_box,"f8f5ec",page,Vector3(.303,.021,.202),tilt)
                    for row in 10:
                        shape(unit_box,"457285" if row==0 else "969898",page+tilt*Vector3(-.118+.026*row,.011,0),Vector3(.004 if row==0 else .002,.001,.165 if row!=9 else .087),tilt)
                line("356288",Vector3(x+.02,.785,z+.216),Vector3(x+.173,.785,z+.232),.01)
            elif n%5==1:
                for k in 3:
                    box("e8e1d4",x-.064,.793+k*.028,z-.105,.32,.026,.215)
                    box(colors[(n+k)%6],x-.064,.807+k*.028,z-.105,.326,.002,.219)
                box("516477",x+.161,.799,z+.12,.078,.041,.209)
                box("cbcab7",x+.161,.821,z+.12,.006,.003,.194)
            else:
                shape(unit_box,"faf9ee",Vector3(x,.781,z-.05),Vector3(.317,.003,.224),Basis(Vector3.UP,.14))
            if n%4==0:
                line(colors[n%6],Vector3(x-.156,.779,z+.258),Vector3(x-.156,1.012,z+.258),.073)
                line("e4e5e0",Vector3(x-.156,1.012,z+.258),Vector3(x-.156,1.048,z+.258),.075)
            if n%7==2:
                for side in [-1,1]:
                    var center=Vector3(x-.042,.785,z+.245+.026*side)
                    for k in 10:
                        var a=TAU*k/10.
                        var b=TAU*(k+1)/10.
                        line("76634e",center+Vector3(.018*sin(a),0,.022*cos(a)),center+Vector3(.018*sin(b),0,.022*cos(b)),.0025,1)
                    line("76634e",center+Vector3(0,0,.022*side),center+Vector3(-.122,0,.018*side),.0025,1)
                box("76634e",x-.042,.786,z+.245,.003,.003,.012,1)
            if i%2==0 and Layout.outer(j):
                var c=Layout.crate(i,j)
                box("9fc2d2",x,.107,c.z,.41,.214,.24)
                for side in [-1,1]:
                    box("3684ae",x,.217,c.z+side*.119,.415,.027,.017)
                    box("3684ae",x+side*.199,.217,c.z,.018,.027,.24)
                for k in 10:
                    var h=rng.randf_range(.05,.103)
                    box(colors[(k+i)%6],x-.168+.037*k,.21+h*.5,c.z,.032,h,.19)
                    box("eee4cd",x-.168+.037*k,.21+h,c.z,.028,.002,.18)
    desk_mesh=commit()
    var timber=shared_desks.mesh.get_meta("Veneer")
    var enamel=shared_desks.mesh.get_meta("Enamel")
    var caps=shared_desks.mesh.get_meta("Blue")
    for i in int(Layout.config.rows):
        for j in Layout.config.columns.size():
            var p=Layout.center(i,j)
            box(timber,p.x,.766,p.z,.502,.026,.68)
            # Keep both openings, the stepped sides and open space between posts.
            for level in 2:
                var half_depth=(.201 if level==0 else .148)/Layout.config.scale
                var h=.5915 if level==0 else .4275
                box("3f4446",p.x-half_depth+.005,h+.078,p.z,.01,.156,.604)
                box(enamel,p.x,h-.004,p.z,2.*half_depth,.008,.604)
                for k in [-1,1]:
                    box(enamel,p.x,h+.074,p.z+k*.307,2.*half_depth,.164,.01)
            for k in [-1,1]:
                box(enamel,p.x,.35,p.z+k*.301,.176,.145,.021)
                box(enamel,p.x,.031,p.z+k*.287,.46,.039,.034)
                box(enamel,p.x+.5,.325,p.z+k*.152,.20,.212,.013)
                box(enamel,p.x+.5,.031,p.z+k*.132,.321,.039,.034)
                for sign_x in [-1,1]:
                    box(enamel,p.x+.5+.071*sign_x,.151,p.z+k*.132,.036,.216,.032)
                    box(caps,p.x+.217*sign_x,.027,p.z+k*.287,.052,.054,.046)
                    box(caps,p.x+.5+.147*sign_x,.027,p.z+k*.132,.052,.054,.046)
                box(enamel,p.x,.177,p.z+k*.287,.150,.277,.032)
                box(enamel,p.x+.5+k*.071,.146,p.z,.026,.041,.262)
            box(enamel,p.x,.162,p.z,.033,.043,.574)
            box(timber,p.x+.5,.451,p.z,.347,.026,.38)
    distance_mesh=commit()
