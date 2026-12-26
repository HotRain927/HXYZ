extends Node3D

const KIT=preload("res://HallPhoto.glb")
const BEAMS=preload("res://Baked/BeamScript.png")
const MIRROR=preload("res://hall_mirror.gd")
var recipes:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://Baked/hall_photo.json"))
var parts:={}
var finishes:={}
var prints:={}
var backing:={}
var bay: ArrayMesh
var stone:ShaderMaterial
var ceramic:ShaderMaterial
var foyer:ShaderMaterial
var corridors:=0
var lobbies:=0
var mirrors:Array[MeshInstance3D]=[]
var glass:ShaderMaterial
var bars:Mesh
var beam_kit:Mesh
var channel_kit:Mesh
var light_kit:Mesh

func surface(key:String,lobby:=false)->ShaderMaterial:
    var mat:=ShaderMaterial.new()
    var info:Array=recipes[key]
    mat.shader=preload("res://hall_stone.gdshader")
    mat.set_shader_parameter("pigment",Vector3(info[0][0],info[0][1],info[0][2]))
    mat.set_shader_parameter("polish",info[1])
    mat.set_shader_parameter("dado",key=="Enamel")
    mat.set_shader_parameter("lobby",lobby)
    mat.set_shader_parameter("field",preload("res://weather_noise.png"))
    mat.set_shader_parameter("mineral",preload("res://Baked/HallMineral.png"))
    return mat

func install(campus:Node3D,pane:ShaderMaterial):
    name="FirstFloor"
    campus.add_child(self)
    glass=pane
    var source:=KIT.instantiate()
    for part in source.find_children("*","MeshInstance3D",true,false):
        var key:=String(part.name).get_slice("_",0)
        if not parts.has(key):parts[key]=[]
        parts[key].append([part.mesh,String(part.name).get_slice("_",1)])
    source.free()
    for key in recipes:
        var info:Array=recipes[key]
        var mat:=StandardMaterial3D.new()
        mat.albedo_color=Color(info[0][0],info[0][1],info[0][2]).linear_to_srgb()
        mat.roughness=info[1]
        mat.metallic=info[2]
        if key=="Glass":
            mat.albedo_color=Color("566368")
            mat.clearcoat_enabled=true
            mat.clearcoat=.55
        finishes[key]=mat
    stone=surface("Granite")
    foyer=surface("Granite",true)
    ceramic=surface("Enamel")
    bars=ceiling_details()
    lobby_parts()
    for k in [-1,1]:
        for middle in [78.5,182.5]:
            main_hall(k,middle)
        for center in [52,105,156,209]:
            continue_passage(k,center)
            notices(Vector3(62.5*k,.07,-center-2.64))
            entry(Vector3(69.*k,.07,-center+7.89))

func mesh_at(parent:Node3D,tag:String,geometry:Mesh,mat:Material,at:Vector3,limit:=38.)->MeshInstance3D:
    var instance:=MeshInstance3D.new()
    instance.name=tag
    instance.mesh=geometry
    instance.material_override=mat
    instance.position=at
    instance.visibility_range_end=limit
    instance.visibility_range_end_margin=2.
    instance.gi_mode=GeometryInstance3D.GI_MODE_DISABLED
    parent.add_child(instance)
    return instance

func kit(parent:Node3D,key:String,at:Vector3,angle:=0.,limit:=36.)->Node3D:
    var root:=Node3D.new()
    root.name=key
    root.position=at
    root.rotation.y=angle
    parent.add_child(root,true)
    for pair in parts[key]:
        mesh_at(root,pair[1],pair[0],finishes[pair[1]],Vector3.ZERO,limit)
    return root

func collider(parent:Node3D,at:Vector3,size:Vector3):
    var body:=StaticBody3D.new()
    body.position=at
    var hit:=CollisionShape3D.new()
    var shape:=BoxShape3D.new()
    shape.size=size
    hit.shape=shape
    body.add_child(hit)
    parent.add_child(body)

func panel(parent:Node3D,tag:String,at:Vector3,size:Vector2,angle:float,mat:Material):
    if not backing.has(size):
        var quad:=QuadMesh.new()
        quad.size=size
        backing[size]=quad
    var face:=mesh_at(parent,tag,backing[size],mat,at,43.)
    face.rotation.y=angle
    face.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func print_mat(tex:Texture2D,row:=-1)->StandardMaterial3D:
    var key:=tex.resource_path+str(row)
    if not prints.has(key):
        var mat:=StandardMaterial3D.new()
        mat.albedo_texture=tex
        mat.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
        mat.roughness=.62
        if row>=0:
            mat.uv1_scale=Vector3(1.,.122,1.)
            mat.uv1_offset=Vector3(0.,row*.125+.0015,0.)
        else:
            mat.roughness=.26
            mat.clearcoat_enabled=true
            mat.clearcoat=.39
        prints[key]=mat
    return prints[key]

# Building coordinates progress from the plaza (51.3) to the court (75.95).
# The central section is independent of the classroom and stair prototypes.
# A single outward-only sheet per hall repeats the neighbouring facade UVs.
# The inner panes keep the clear, rain-responsive view from the gallery.
var sky_finish:StandardMaterial3D
func plaza_glazing(root:Node3D,k:int,mid:float):
    if not sky_finish:
        var shell:Mesh=get_parent().get_node("Model/D_Frame").mesh
        for i in shell.get_surface_count():
            var source:=shell.surface_get_material(i)
            if source is StandardMaterial3D and source.resource_name=="FacadeGlass0":
                sky_finish=source.duplicate()
                break
        if not sky_finish:
            sky_finish=StandardMaterial3D.new()
            sky_finish.albedo_texture=preload("res://Huaxian_FacadeGlass0.png")
            sky_finish.roughness=.23
        sky_finish.cull_mode=BaseMaterial3D.CULL_BACK
    var batch:=SurfaceTool.new()
    batch.begin(Mesh.PRIMITIVE_TRIANGLES)
    for v in [-3.46,-1.385,1.39,3.465]:
        for idx in [0,1,2,0,2,3]:
            var z:float=-v+(.917 if idx in [1,2] else -.917)*k
            var y:=7.338 if idx<2 else 5.034
            batch.set_normal(Vector3(-k,0.,0.))
            batch.set_uv(Vector2((mid-z)*.25,1.-(y+.07)*.25))
            batch.add_vertex(Vector3(51.74*k,y,z))
    var skin:=mesh_at(root,"PlazaReflection",batch.commit(),sky_finish,Vector3.ZERO,0.)
    skin.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func main_hall(k:int,mid:float):
    var root:=Node3D.new()
    root.name="Center"+(("A" if k<0 else "B") if mid<120. else ("C" if k<0 else "D"))
    root.position=Vector3(0,.07,-mid)
    add_child(root)
    plaza_glazing(root,k,mid)
    var front:float=-k*PI*.5
    var gate:=portal(root,Vector3(k*51.32,0.,0.),front)
    gate.name="MainEntry"
    fit_portal(gate,.883,1.32)
    var stand:=kit(root,"Stand",Vector3(k*66.95,0.,0.),front,48.)
    collider(stand,Vector3(0,1.33,0),Vector3(3.04,2.66,.114))
    for dir in [-1.,1.]:
        collider(stand,Vector3(1.46*dir,.065,0),Vector3(.099,.13,.94))
    var mirror:=MIRROR.new()
    mirrors.append(mirror)
    mirror.name="SilveredGlass"
    mirror.position=Vector3(0,1.53,.024)
    stand.add_child(mirror)
    # End doors are perpendicular to the court. Leave the centre open at grade.
    for side in [-1.,1.]:
        var door:=portal(root,Vector3(k*73.24,0.,side*7.24),0. if side>0 else PI)
        door.name="CourtLeft" if k*side<0 else "CourtRight"
        fit_portal(door,.944,1.065)
        var header:=Vector3(k*73.24,3.536,side*7.24)
        trim(root,header,Vector3(4.31,.294,.216),finishes.Porcelain)
        collider(root,header,Vector3(4.31,.294,.216))
        for u in [71.14,75.34]:
            var jamb:=Vector3(k*u,1.7,side*7.24)
            trim(root,jamb,Vector3(.14,3.40,.14))
            collider(root,jamb,Vector3(.14,3.40,.14))
        var center:float=side*3.52
        var pane_at:=Vector3(k*51.32,1.605,center)
        panel(root,"PlazaWindow",pane_at,Vector2(1.79,3.21),front,glass)
        collider(root,pane_at,Vector3(.078,3.21,1.79))
        for v in [2.632,3.52,4.406]:
            trim(root,Vector3(k*51.32,1.61,v*side),Vector3(.104,3.22,.069))
        for z in [.071,3.19]:
            trim(root,Vector3(k*51.32,z,center),Vector3(.113,.07,1.79))
        var col:=Vector3(k*63.73,1.89,side*4.68)
        trim(root,col,Vector3(.51,3.78,.49),finishes.Porcelain)
        collider(root,col,Vector3(.51,3.78,.49))
        trim(root,Vector3(col.x,.667,col.z),Vector3(.536,1.334,.515),ceramic)
        var beam_pos:=Vector3(k*58.,3.636,side*4.93)
        trim(root,beam_pos,Vector3(11.86,.416,.44),finishes.Porcelain)
        for u in [53.65,62.93,70.5]:
            var light:=SpotLight3D.new()
            light.name="HallLamp"
            light.position=Vector3(k*u,7.54 if u<64. else 3.58,side*3.54)
            light.rotation.x=-PI/2.
            light.light_color=Color("fff1de")
            light.light_energy=2.2
            light.spot_range=10.4 if u<64. else 6.6
            light.spot_angle=62.
            light.light_specular=.43
            light.distance_fade_enabled=true
            light.distance_fade_begin=24.
            light.distance_fade_length=9.
            light.light_bake_mode=Light3D.BAKE_DISABLED
            root.add_child(light,true)
    hall_finish(root,k)
    var tiles:=PlaneMesh.new()
    tiles.size=Vector2(19.67,10.46)
    var floor_node:=mesh_at(root,"PolishedFloor",tiles,foyer,Vector3(k*61.165,.008,0.),52.)
    floor_node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    # Only the dated event letters are temporary. All four halls have a mirror.
    if root.name!="CenterA":return
    var base:=kit(root,"Display",Vector3(k*65.22,0.,0.),front,42.)
    collider(base,Vector3(0,.43,0),Vector3(3.04,.86,.38))
    var seal:=print_mat(preload("res://Baked/HallSeal.png"))
    seal.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
    for face in [-1.,1.]:
        panel(base,"Seal",Vector3(.33,.59,face*.024),Vector2(.642,.642),0. if face>0 else PI,seal)

# Details of the passage running behind the mirror. Each material group is
# shared by the four halls, including the paired brackets of the cable tray.
var center_stock:Dictionary={}
func cross_run():
    var shell:=SurfaceTool.new()
    var tray:=SurfaceTool.new()
    var frame:=SurfaceTool.new()
    var lamps:=SurfaceTool.new()
    for st in [shell,tray,frame,lamps]:st.begin(Mesh.PRIMITIVE_TRIANGLES)
    append_box(tray,Vector3(66.62,3.21,0),Vector3(.24,.131,35.98))
    var disk:=CylinderMesh.new()
    disk.radial_segments=24
    disk.rings=1
    disk.height=.049
    disk.top_radius=.198
    disk.bottom_radius=.198
    for i in range(-10,11):
        var z:=float(i)*1.72
        append_box(tray,Vector3(66.62,3.126,z),Vector3(.37,.042,.054))
        for u in [66.46,66.78]:
            append_box(frame,Vector3(u,3.456,z),Vector3(.013,.616,.013))
    for i in range(-2,3):
        for offset in [-1.76,1.76]:
            var pt:=Vector3(68.61,3.755,7.*i+offset)
            lamps.append_from(disk,0,Transform3D(Basis.IDENTITY,pt))
            frame.append_from(disk,0,Transform3D(Basis.IDENTITY.scaled(Vector3(1.095,.65,1.095)),pt+Vector3.UP*.04))
    for sign_dir in [-1.,1.]:
        for dist in [5.24,12.24]:
            append_box(shell,Vector3(67.51,3.555,sign_dir*dist),Vector3(6.95,.462,.275))
        # Return lights and glazing in the narrow bays flanking both garden doors.
        var mid:float=sign_dir*5.50
        for z in [4.26,5.50,6.74]:
            append_box(frame,Vector3(75.49,2.285,sign_dir*z),Vector3(.116,2.43,.075))
        for h in [1.115,2.51,3.47]:
            append_box(frame,Vector3(75.49,h,mid),Vector3(.119,.068,2.55))
        for h in [.99,2.47]:
            append_box(frame,Vector3(51.286,h,3.52*sign_dir),Vector3(.109,.052,1.78))
    center_stock={"TransverseBeams":[shell.commit(),finishes.Porcelain],
        "Conduit":[tray.commit(),finishes.Tray],"Mullions":[frame.commit(),finishes.Alloy],
        "Discs":[lamps.commit(),finishes.Lamp]}

func hall_finish(root:Node3D,k:int):
    if center_stock.is_empty():cross_run()
    for label in center_stock:
        var pair:Array=center_stock[label]
        var piece:=mesh_at(root,label,pair[0],pair[1],Vector3.ZERO,48.)
        piece.scale.x=k
    var angle:float=k*PI*.5
    for dir in [-1.,1.]:
        var window:=Vector3(75.50*k,2.287,dir*5.50)
        panel(root,"SidePane",window,Vector2(2.49,2.38),-angle,glass)
        collider(root,window,Vector3(.087,2.38,2.23))
        for idx in 2:
            var vz:float=dir*(5.24+idx*7.)
            for face in [-1.,1.]:
                var row:int=([0,1] if face>0 else [2,3])[idx]
                panel(root,"BeamScript",Vector3(k*68.61,3.544,vz+face*.142),Vector2(3.46,.346),0. if face>0 else PI,print_mat(BEAMS,row))
        # Tiled pier, half-height fire cabinet and upper camera at the inner return.
        var pier:=Vector3(k*65.88,1.894,dir*5.24)
        trim(root,pier,Vector3(.53,3.788,.91),finishes.Porcelain)
        trim(root,Vector3(pier.x,.667,pier.z),Vector3(.551,1.334,.932),ceramic)
        collider(root,pier,Vector3(.55,3.788,.93))
        if dir<0.:
            var box:=kit(root,"Cabinet",Vector3(k*66.162,0.,pier.z),angle,29.)
            panel(box,"Poster",Vector3(0,1.152,.021),Vector2(.597,.75),0.,print_mat(preload("res://Baked/HydrantPoster.png")))
            panel(box,"Hydrant",Vector3(0,.46,.021),Vector2(.597,.505),0.,print_mat(preload("res://Baked/HydrantDoor.png")))
            kit(root,"Camera",Vector3(k*66.15,2.687,pier.z),angle,32.)
        else:
            panel(root,"PierNotice",Vector3(k*65.88,1.49,pier.z-.461),Vector2(.405,.536),PI,print_mat(preload("res://Baked/HydrantPoster.png")))
# The walkway continues for 21 m between the last teaching bay and the stair lobby.
# Coordinates relative to the centre of this span (x=63 m, depth=6 m).
func append_box(st:SurfaceTool,at:Vector3,extent:Vector3):
    var box:=BoxMesh.new()
    box.size=extent
    st.append_from(box,0,Transform3D(Basis.IDENTITY,at))

func lobby_parts():
    var beams:=SurfaceTool.new()
    var cable:=SurfaceTool.new()
    var lights:=SurfaceTool.new()
    for st in [beams,cable,lights]:st.begin(Mesh.PRIMITIVE_TRIANGLES)
    for x in [-6.,1.,8.]:
        append_box(beams,Vector3(x,3.545,0),Vector3(.295,.43,3.884))
    append_box(cable,Vector3(0,3.21,1.704),Vector3(21.,.137,.288))
    for i in 13:
        var x:float=-10.+1.676*i
        append_box(cable,Vector3(x,3.12,1.696),Vector3(.045,.04,.422))
        for z in [1.517,1.881]:
            append_box(cable,Vector3(x,3.437,z),Vector3(.013,.633,.013))
    var roundel:=CylinderMesh.new()
    roundel.radial_segments=32
    roundel.rings=0
    roundel.top_radius=.206
    roundel.bottom_radius=.206
    roundel.height=.065
    for point in [Vector3(5.,3.696,0.),Vector3(6.,3.696,4.6),Vector3(6.,3.696,10.75),Vector3(-2.,3.696,0.)]:
        lights.append_from(roundel,0,Transform3D(Basis.IDENTITY,point))
    beam_kit=beams.commit()
    channel_kit=cable.commit()
    light_kit=lights.commit()
    var steel:=StandardMaterial3D.new()
    steel.albedo_color=Color("343941")
    steel.metallic=.28
    steel.roughness=.37
    finishes["Tray"]=steel
    var lamp:=StandardMaterial3D.new()
    lamp.albedo_color=Color("e8e7e1")
    lamp.emission_enabled=true
    lamp.emission=Color("fff4e4")
    lamp.emission_energy_multiplier=.48
    finishes["Lamp"]=lamp

func continue_passage(k:int,center:float):
    var passage:=Node3D.new()
    passage.name="LobbyRun"
    passage.position=Vector3(63.*k,.07,-center-6.)
    add_child(passage,true)
    for part in [["Beams",beam_kit,finishes.Porcelain],["Tray",channel_kit,finishes.Tray],["RoundLights",light_kit,finishes.Lamp]]:
        var chunk:=mesh_at(passage,part[0],part[1],part[2],Vector3.ZERO,47.)
        # Use the same geometry for the two mirrored classroom wings.
        if k<0:
            chunk.scale.x=-1.
    for i in 3:
        var x:float=[-6.,1.,8.][i]*k
        for face in [-1.,1.]:
            var row:int=([6,5,4] if face>0 else [1,5,3])[i]
            panel(passage,"Motto",Vector3(x+face*.151,3.51,0),Vector2(3.39,.316),face*PI*.5,print_mat(BEAMS,row))
    # The exposed end wall has no doors. Stop the facing short of the corner.
    panel(passage,"Tiling",Vector3(k*10.486,1.054,7.97),Vector2(11.58,2.095),-k*PI*.5,ceramic)
    kit(passage,"Camera",Vector3(-k*6.15,2.64,1.89),PI,27.)

func notices(at:Vector3):
    var board:=BoxMesh.new()
    board.size=Vector3(3.46,1.31,.051)
    mesh_at(self,"NoticeRail",board,finishes.Alloy,at+Vector3(0,1.457,-.025),28.)
    panel(self,"DutyChart",at+Vector3(0,1.457,-.054),Vector2(3.41,1.26),PI,print_mat(preload("res://Baked/HallBoard.png")))

func fit_portal(frame:Node3D,ratio:float,width:=1.):
    for obj in frame.get_children():
        obj.position.y*=ratio
        obj.position.x*=width
        if obj is StaticBody3D:
            var hit:=obj.get_child(0) as CollisionShape3D
            hit.shape.size.y*=ratio
            hit.shape.size.x*=width
        else:
            obj.scale.y*=ratio
            # Glass leaves are rotated 90 degrees and still swing the same distance.
            if absf(obj.rotation.y)<.1:obj.scale.x*=width

var stock:={}
func trim(parent:Node3D,at:Vector3,size:Vector3,mat:Material=null):
    if not stock.has(size):
        var shape:=BoxMesh.new()
        shape.size=size
        stock[size]=shape
    mesh_at(parent,"Trim",stock[size],finishes.Alloy if not mat else mat,at,61.)

func entry(at:Vector3):
    portal(self,at,0.)
    lobbies+=1

func portal(parent:Node3D,at:Vector3,angle:float)->Node3D:
    var door:=kit(parent,"Entry",at,angle,64.)
    var sign:=print_mat(preload("res://Baked/HallExit.png"))
    sign.emission_enabled=true
    sign.emission_texture=sign.albedo_texture
    sign.emission=Color(.38,.48,.38)
    for side in [-1.,1.]:
        panel(door,"Exit",Vector3(0,2.99,side*.04),Vector2(.407,.14),0. if side>0 else PI,sign)
        panel(door,"Fixed",Vector3(side*1.54,1.338,0),Vector2(.78,2.49),0.,glass)
        panel(door,"Open",Vector3(side*1.12,1.29,-.535),Vector2(1.009,2.39),PI*.5,glass)
        collider(door,Vector3(side*1.56,1.31,0),Vector3(.86,2.62,.115))
        collider(door,Vector3(side*1.12,1.29,-.535),Vector3(.066,2.58,1.08))
    panel(door,"Transom",Vector3(0,3.13,0),Vector2(3.87,.967),0.,glass)
    collider(door,Vector3(0,3.12,0),Vector3(3.93,1.03,.114))
    return door

# One combined mesh per bay. The old cable tray already has a dark channel
# and bottom clips. Complete its suspension and recess the round ceiling lamps.
func ceiling_details()->Mesh:
    var st:=SurfaceTool.new()
    st.begin(Mesh.PRIMITIVE_TRIANGLES)
    var rod:=CylinderMesh.new()
    rod.top_radius=.006
    rod.bottom_radius=.006
    rod.radial_segments=8
    rod.rings=0
    rod.height=.634
    var ring:=CylinderMesh.new()
    ring.radial_segments=32
    ring.rings=0
    ring.height=.052
    ring.top_radius=.218
    ring.bottom_radius=.218
    for x in [-5.6,-3.8,-2.,-.39,.39,2.,3.8,5.6]:
        for z in [-4.143,-4.489]:
            st.append_from(rod,0,Transform3D(Basis.IDENTITY,Vector3(x,3.437,z)))
    for x in [-3.,3.]:
        st.append_from(ring,0,Transform3D(Basis.IDENTITY,Vector3(x,3.711,-5.92)))
    return st.commit()

# The classroom board shares its finish with the passage tray. Lower only
# the tray and clips so the steel run continues below the cross beams.
func lower_tray(slot:int):
    var data:=bay.surface_get_arrays(slot)
    var points:PackedVector3Array=data[Mesh.ARRAY_VERTEX]
    for i in points.size():
        var v:=points[i]
        if v.z< -4.086 and v.z> -4.54 and v.y>3.49:
            points[i].y-=.4
    var material:=bay.surface_get_material(slot)
    data[Mesh.ARRAY_VERTEX]=points
    bay.surface_remove(slot)
    bay.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,data)
    bay.surface_set_material(bay.get_surface_count()-1,material)

func prepare(node:MeshInstance3D,label:String):
    # First floor only. Leave the shared prototype and all upper floors intact.
    if node.position.y>3.99:return
    if label.begins_with("今日有心") or label.begins_with("消防栓"):
        node.visible=false
    if label.begins_with("Hall_"):
        for i in node.mesh.get_surface_count():
            if node.mesh.surface_get_material(i).resource_name=="Tiles":
                node.set_surface_override_material(i,foyer)
    if not label.begins_with("Room_"):return
    if not bay:
        bay=node.mesh.duplicate()
        bay.shadow_mesh=null
        for i in range(bay.get_surface_count()-1,-1,-1):
            var key:=bay.surface_get_material(i).resource_name
            if key in ["292d36","74818b"]:lower_tray(i)
            elif key in ["a5261e","d54532","f7dfcb","737980","a9b6bc","b1bfc4"]:bay.surface_remove(i)
    node.mesh=bay

func dress(room:MeshInstance3D):
    if room.position.y>1.:return
    for i in room.mesh.get_surface_count():
        var key:=room.mesh.surface_get_material(i).resource_name
        if key=="868d94":room.set_surface_override_material(i,stone)
        if key=="d8dedf":room.set_surface_override_material(i,ceramic)
    var n:=String(room.name).right(1).to_int()-1
    var bay_x:=room.scale.x
    var corridor:=Node3D.new()
    corridor.name="Bay_"+String(room.name)
    corridor.position=room.position
    add_child(corridor)
    var box:=kit(corridor,"Cabinet",Vector3(3.99*bay_x,0.,-4.174),PI,25.)
    panel(box,"Poster",Vector3(0,1.152,.0205),Vector2(.597,.75),0.,print_mat(preload("res://Baked/HydrantPoster.png")))
    panel(box,"Hydrant",Vector3(0,.46,.0205),Vector2(.597,.505),0.,print_mat(preload("res://Baked/HydrantDoor.png")))
    var suspension:=mesh_at(corridor,"Suspension",bars,finishes.Alloy,Vector3.ZERO,27.)
    suspension.scale.x=bay_x
    if n%2==0:
        kit(corridor,"Camera",Vector3(-2.47,2.64,-4.112),PI,27.)
    for side in [-1.,1.]:
        var row:int=([0,1,5,6,4] if side>0 else [2,3,4,5,1])[n]
        panel(corridor,"ScriptEast" if side>0 else "ScriptWest",Vector3(side*(.1965*bay_x+.004),3.51,-5.98),Vector2(3.39,.314),side*PI*.5,print_mat(BEAMS,row))
    corridors+=1
