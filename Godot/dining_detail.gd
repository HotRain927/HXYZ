extends RefCounted
# Campus album P4. Spacing, pennant colours and notice lettering are illustrative.
var pieces := []
var flags := SurfaceTool.new()

func block(x,y,z,w,h,d,tint):
    pieces.append([Transform3D(Basis.from_scale(Vector3(w,h,d)),Vector3(x,y,-z)),Color(tint)])

func string_line(a:float,b:float,y:float,z:float):
    var n:=roundi((b-a)/.42)
    for i in n:
        var x:=lerpf(a,b,(i+.5)/n)
        var drop:=.175*sin(PI*(i+.5)/n)
        var top:=y-drop
        # Join the sloped cable segments, including each end at the suspension.
        var step=(b-a)/n
        var y0=y-.175*sin(PI*i/n)
        var y1=y-.175*sin(PI*(i+1)/n)
        var slope=atan2(y1-y0,step)
        pieces.append([Transform3D(Basis(Vector3.BACK,slope)*Basis.from_scale(Vector3(step/cos(slope)+.002,.009,.009)),Vector3(x,(y0+y1)*.5,-z)),Color("888779")])
        flags.set_color(Color(["808bb0","bd746c","d7b575","739b94"][i%4]))
        for p in [Vector3(x-.13,top,-z),Vector3(x+.13,top,-z),Vector3(x+.036*sin(7.1*x),top-.25-.024*cos(x),-z+.063*cos(4.*x))]:
            flags.set_normal(Vector3.BACK)
            flags.add_vertex(p)

func install(parent):
    satin.shader=preload("res://dining_counter.gdshader")
    satin.set_shader_parameter("pressing",preload("res://Baked/CounterSteel.png"))
    satin.set_shader_parameter("grain",preload("res://dining_masks.res"))
    hardware=finish_metal("b9bfbc",.32,.76)
    ceramic.albedo_color=Color("f5f3e9")
    ceramic.roughness=.24
    ceramic.cull_mode=BaseMaterial3D.CULL_DISABLED
    dish_mesh=turned_bowl()
    for side in [-1,1]:
        pier_inlay(parent,side)
        for level in [0,4]:
            var ceiling:=3.72 if level==0 else 8.54
            flags=SurfaceTool.new()
            flags.begin(Mesh.PRIMITIVE_TRIANGLES)
            pieces.clear()
            var signs=[]
            furnish(parent,side,level,ceiling)
            for z in [290.5,299.0]:
                # Leave the stair opening and existing banner faces clear.
                block(side*85.5,ceiling-.15,z,92.8,.33,.40,"eeeee3")
                for j in range(2,15):
                    var x=side*(27+j*7)
                    # Red fascia is 0.61 m deep. Hide the cap behind either face.
                    var behind_banner=z==299.0 and j in [4,5,10,11]
                    block(x,ceiling-.37,z,.73,.13,.56 if behind_banner else .73,"e3e5dc")
                    block(x,ceiling-.46,z,.60,.055,.60,"d4d6ce")
                    block(x,level+.128,z,.572,.112,.572,"858886")
                    # The flag strings run in front of the beam. Fix them to the ceiling.
                    block(x,ceiling-.068,z-1.18,.029,.156,.029,"868781")
                    block(x,ceiling-.12,z-1.18,.61,.014,.014,"888779")
                    for face in 4:
                        var direction=Basis(Vector3.UP,face*PI*.5)
                        var centre=Vector3(x,level,-z)
                        signs.append([Transform3D(direction,centre),(j+face+int(z))%2])
                    if j<14:
                        string_line(minf(x,x+side*7)+.29,maxf(x,x+side*7)-.29,ceiling-.12,z-1.18)
            signs_batch(parent,signs)
            var boxes:=MultiMesh.new()
            boxes.transform_format=MultiMesh.TRANSFORM_3D
            boxes.use_colors=true
            boxes.mesh=BoxMesh.new()
            boxes.instance_count=pieces.size()
            for i in pieces.size():
                boxes.set_instance_transform(i,pieces[i][0])
                boxes.set_instance_color(i,pieces[i][1])
            var fittings:=MultiMeshInstance3D.new()
            fittings.multimesh=boxes
            var cloth:=MeshInstance3D.new()
            cloth.mesh=flags.commit()
            for node in [fittings,cloth]:
                var mat:=StandardMaterial3D.new()
                mat.vertex_color_use_as_albedo=true
                mat.vertex_color_is_srgb=true
                mat.cull_mode=BaseMaterial3D.CULL_DISABLED
                node.material_override=mat
                node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
                node.visibility_range_end=82.
                parent.add_child(node)


var lettering:=finish_metal("c57b4e",.34,.62) as StandardMaterial3D
var steel:=ShaderMaterial.new()
var pads:=StandardMaterial3D.new()
var glazing:=StandardMaterial3D.new()
var satin:=ShaderMaterial.new()
var hardware:=StandardMaterial3D.new()
var ceramic:=StandardMaterial3D.new()
var dish_mesh:ArrayMesh

func finish_metal(color_code:String,rough:float,metal:float):
    var mat=StandardMaterial3D.new()
    mat.albedo_color=Color(color_code)
    mat.roughness=rough
    mat.metallic=metal
    return mat

func refine(child:MeshInstance3D,label:String):
    if label.begins_with("DiningFit_"):
        # Keep the screens and banners. Supersede the old bench and pictogram surfaces.
        var revised=ArrayMesh.new()
        for slot in child.mesh.get_surface_count():
            var original=child.mesh.surface_get_material(slot)
            if original.resource_name in ["b8c3c6","99a6aa","74818b","88959c","3a4145","e8e9e6","60924e","cf8434","52733a","475541","f1e1ce"]:continue
            revised.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,child.mesh.surface_get_arrays(slot))
            if original.resource_name in ["bf392e","ca4430","b83829"]:
                original=finish_metal("b3372d",.45,.16)
            elif original.resource_name=="dbe1df":
                var dado:=ShaderMaterial.new()
                dado.shader=preload("res://dining_fill.gdshader")
                original=dado
            revised.surface_set_material(revised.get_surface_count()-1,original)
        child.mesh=revised
        return
    for slot in child.mesh.get_surface_count():
        var src=child.mesh.surface_get_material(slot)
        var key=src.resource_name
        if key=="708a99":
            child.set_surface_override_material(slot,glazing)
        elif key in ["9da4a7","b3babc","758183","989493"]:
            child.set_surface_override_material(slot,hardware)
        elif key=="bc6642":
            child.set_surface_override_material(slot,finish_metal("664037",.48,.36))
        elif key in ["Tiles","eeeede"]:
            var finish=ShaderMaterial.new()
            if key=="Tiles":
                finish.shader=preload("res://dining_tile.gdshader")
                finish.set_shader_parameter("masks",preload("res://dining_masks.res"))
            else:
                finish.shader=preload("res://dining_ceiling.gdshader")
                child.set_meta("dining_soffit",finish)
            child.set_surface_override_material(slot,finish)
        elif key in ["Plaster","Steps","34424a","364853","fffde9","Slate"]:
            var finish:=StandardMaterial3D.new()
            if key=="fffde9":
                finish.emission_enabled=true
                finish.emission=Color("fffaeb")
                finish.emission_energy_multiplier=1.85
            elif key=="Plaster":
                finish.albedo_color=Color("f3f3ea")
                finish.roughness=.64
            elif key=="Slate":
                finish.albedo_color=Color("827f78")
                finish.roughness=.69
            elif key=="Steps":
                finish.albedo_color=Color("b7b6ab")
                finish.roughness=.39
            else:
                finish.albedo_color=Color("454f4c")
                finish.roughness=.46
            child.set_surface_override_material(slot,finish)

func batches(parent,positions,mesh,mat,tag="",distance=0.):
    var group=MultiMesh.new()
    group.transform_format=MultiMesh.TRANSFORM_3D
    group.mesh=mesh
    group.instance_count=positions.size()
    for i in positions.size():group.set_instance_transform(i,Transform3D(Basis.IDENTITY,positions[i]))
    var node=MultiMeshInstance3D.new()
    node.multimesh=group
    node.material_override=mat
    if not tag.is_empty():
        node.set_meta("dining_part",tag)
        # The dummy rendering server cannot return instance transforms.
        if DisplayServer.get_name()=="headless":
            node.set_meta("source_centres",PackedVector3Array(positions))
    node.visibility_range_end=distance if distance>0. else (62. if positions.size()==8 else 82.)
    node.visibility_range_end_margin=4.
    parent.add_child(node)

func furnish(parent,side,level,ceiling):
    steel.shader=preload("res://dining_steel.gdshader")
    steel.set_shader_parameter("response",preload("res://dining_response.res"))
    steel.set_shader_parameter("masks",preload("res://dining_masks.res"))
    pads.albedo_color=Color("32302e")
    pads.roughness=.75
    glazing.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
    glazing.albedo_color=Color(.64,.78,.78,.115)
    glazing.roughness=.12
    glazing.cull_mode=BaseMaterial3D.CULL_DISABLED
    var shields=[]
    var clips=[]
    var rails=[]
    var feet=[]
    # Heights from the top faces in Campus/05_Links.py, in metres.
    var counter=5.2825 if level else 1.213
    var lid_height=5.42 if level else 1.2805
    var lips=[]
    var lids=[]
    var bowls=[]
    for j in range(15):
        var center=side*(30.5+7*j)
        if j not in [1,2,7,12]:
            var places=[]
            for v in [290.15 if j==0 else 289.12,293.,297.,301.]:
                for dx in [-1.54,1.54]:
                    places.append(Vector3(center+dx,level+.07,-v))
            batches(parent,places,preload("res://dining_Brushed.res"),steel,"seats")
            batches(parent,places,preload("res://dining_Rubber.res"),pads,"caps")
        # Service screen, upper shelf, folded metal lip and sliding door frames.
        var h=counter+.323
        for dx in [-2.88,-1.44,0,1.44,2.88]:
            block(center+dx,h,305.625,.032,.646,.035,"979d99")
            feet.append(Vector3(center+dx,counter+.016,-305.625))
            for sign_y in [-1,1]:
                clips.append(Vector3(center+dx,h+sign_y*.225,-305.625))
        for dx in [-2.16,-.72,.72,2.16]:
            shields.append(Vector3(center+dx,h,-305.625))
        rails.append(Vector3(center,h+.323,-305.625))
        rails.append(Vector3(center,h-.295,-305.625))
        block(center,counter-.075,305.36,6.34,.047,.075,"8e9795")
        for offset in [-2.17,-.73,.72,2.18]:
            block(center+offset,level+2.15,306.49,1.39,.045,.28,"c6cbc6")
            block(center+offset,level+2.32,306.52,1.38,.25,.04,"a8b0aa")
        var base=lid_height+.0015
        for t in range(-2,3):
            if level:
                lips.append(Vector3(center+t,5.398,-306.0))
            lids.append(Vector3(center+t,base,-(306.12 if level==0 else 306.0)))
        for n in range(4+j%4):
            bowls.append(Vector3(center+2.76,counter+n*.026,-306.02))
        for row in [0,1]:
            block(center,level+.1+row*.95,305.48,6.23,.042,.095,"6b7471")
        for x in [-2.95,-1.49,0,1.49,2.95]:
            block(center+x,level+.58,305.48,.018,.95,.084,"858b88")
        for depth in [288.,296.,304.]:
            var lamp:=OmniLight3D.new()
            # Keep the fill below the luminaires so light also reaches the ceiling.
            lamp.position=Vector3(center,ceiling-.78,-depth)
            lamp.light_color=Color("fffaed")
            lamp.light_energy=1.12 if level else .99
            lamp.light_specular=.13
            lamp.omni_range=6.8
            lamp.omni_attenuation=.64
            lamp.distance_fade_enabled=true
            lamp.distance_fade_begin=35.
            lamp.distance_fade_length=18.
            parent.add_child(lamp)
    # Batch hardware separately so the tiny fixings disappear at corridor distance.
    for kit in [[feet,Vector3(.092,.032,.08),"feet",28.],[clips,Vector3(.086,.046,.052),"clips",22.],[rails,Vector3(5.82,.028,.045),"rails",52.]]:
        var box=BoxMesh.new()
        box.size=kit[1]
        batches(parent,kit[0],box,hardware,kit[2],kit[3])
    if level:
        var rim=BoxMesh.new()
        rim.size=Vector3(.863,.044,.536)
        batches(parent,lips,rim,hardware,"pan_rim",46.)
    batches(parent,lids,preload("res://dining_lid.res"),satin,"lids",46.)
    batches(parent,bowls,dish_mesh,ceramic,"bowls",34.)
    var pane=BoxMesh.new()
    pane.size=Vector3(1.41,.615,.008)
    batches(parent,shields,pane,glazing,"shield",56.)
    var probe=ReflectionProbe.new()
    probe.size=Vector3(104.4,ceiling-level-.1,20.)
    probe.position=Vector3(side*79.5,(ceiling+level)*.5,-296.9)
    probe.box_projection=true
    probe.interior=true
    probe.ambient_mode=ReflectionProbe.AMBIENT_COLOR
    probe.ambient_color=Color("f8f6ed")
    probe.ambient_color_energy=.46
    probe.max_distance=59.
    probe.set_meta("food_hall",true)
    parent.add_child(probe)

# Separate the upper artwork and the text strip to follow the wider tiled base.
func signs_batch(parent,transforms):
    var st=SurfaceTool.new()
    st.begin(Mesh.PRIMITIVE_TRIANGLES)
    for item in transforms:
        var tr:Transform3D=item[0]
        var u=item[1]*.5
        for patch in [[.494,1.51,2.39,.259,.004,.884],[.552,1.377,1.487,.287,.895,.994]]:
            var w=patch[0]*.5
            var a=patch[1]
            var b=patch[2]
            var z=patch[3]
            var points=[Vector3(-w,b,z),Vector3(w,b,z),Vector3(w,a,z),Vector3(-w,a,z)]
            for idx in [0,1,2,0,2,3]:
                st.set_normal(tr.basis.z)
                st.set_uv(Vector2(u+(.496 if idx in [1,2] else .004),patch[4] if idx<2 else patch[5]))
                st.add_vertex(tr*points[idx])
    st.index()
    var node=MeshInstance3D.new()
    node.mesh=st.commit()
    var ink=StandardMaterial3D.new()
    ink.albedo_texture=preload("res://dining_print.res")
    ink.roughness=.64
    node.material_override=ink
    node.set_meta("column_faces",transforms.size())
    node.visibility_range_end=60.
    node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    parent.add_child(node)

# Slim bronze returns in front of the darker structural grille.
func pier_inlay(parent,side):
    var st=SurfaceTool.new()
    st.begin(Mesh.PRIMITIVE_TRIANGLES)
    var bars=[]
    for x in [-.29,0.,.29]:
        bars.append([x,0.,.028,8.10])
    for k in 12:
        var z=(k-5.5)*.675
        for sign_x in [-1.,1.]:
            var y=z+sign_x*.085
            bars.append([sign_x*.145,y,.29,.024])
            bars.append([sign_x*.145,y-sign_x*.116,.024,.232])
            bars.append([sign_x*.218,y-sign_x*.225,.145,.024])
    for bar in bars:
        var box=BoxMesh.new()
        box.size=Vector3(bar[2],bar[3],.031)
        st.append_from(box,0,Transform3D(Basis.IDENTITY,Vector3(bar[0],bar[1],0)))
    var centres=[]
    for x in [34.,39.5,46.5,55.,62.,69.,74.5,81.5,90.,97.,104.,110.5,117.5,125.]:
        centres.append(Vector3(side*x,4.61,-281.622))
    batches(parent,centres,st.commit(),finish_metal("b97857",.39,.52),"lattice",70.)

# One continuous section from the foot through the rolled rim to the inner well.
# The 26 mm rise leaves the nested bowls clear of one another.
func turned_bowl() -> ArrayMesh:
    var profile=[Vector2(0,0),Vector2(.044,0),Vector2(.046,.008),Vector2(.068,.022),
        Vector2(.088,.049),Vector2(.094,.071),Vector2(.096,.074),Vector2(.094,.077),
        Vector2(.090,.076),Vector2(.082,.052),Vector2(.063,.027),Vector2(.04,.014),Vector2(0,.014)]
    var st=SurfaceTool.new()
    st.begin(Mesh.PRIMITIVE_TRIANGLES)
    for k in 20:
        var a=Vector3(cos(TAU*k/20.),0,sin(TAU*k/20.))
        var b=Vector3(cos(TAU*(k+1)/20.),0,sin(TAU*(k+1)/20.))
        for i in range(1,profile.size()):
            var lo=profile[i-1]
            var hi=profile[i]
            var va=a*lo.x+Vector3.UP*lo.y
            var vb=b*lo.x+Vector3.UP*lo.y
            var vc=a*hi.x+Vector3.UP*hi.y
            var vd=b*hi.x+Vector3.UP*hi.y
            if lo.x>0:
                for point in [va,vb,vc]:st.add_vertex(point)
            if hi.x>0:
                for point in [vb,vd,vc]:st.add_vertex(point)
    st.generate_normals()
    st.index()
    return st.commit()




