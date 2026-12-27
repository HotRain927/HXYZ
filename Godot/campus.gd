extends Node3D
const Washrooms=preload("res://washrooms.gd")
const NationalFlag=preload("res://national_flag.gd")

var doors: Array[Node3D] = []
var shape_count := 0
var room_count := 0
var glazing=preload("res://entry_glass.gd").new()
var wc_count := 0
var fitouts := 0
var grove_count := 0
var room_lamps:Array[OmniLight3D]=[]
var active_lamp:OmniLight3D

# Index by the fixed hinges and the lamp anchors. Keep the original array
# order in each bucket for ties, including rooms across a cell boundary.
var lamp_cells:Dictionary={}
var door_cells:Dictionary={}
func index_nearby():
    for pair in [[room_lamps,lamp_cells,8.],[doors,door_cells,3.]]:
        var cells:Dictionary=pair[1]
        cells.clear()
        for o in pair[0]:
            var p:Vector3=o.global_position
            var r:float=pair[2]
            for x in range(floori((p.x-r)/16.),floori((p.x+r)/16.)+1):
                for z in range(floori((p.z-r)/16.),floori((p.z+r)/16.)+1):
                    var key:=Vector2i(x,z)
                    if not cells.has(key):cells[key]=[]
                    cells[key].append(o)

func nearby(cells:Dictionary,full:Array,p:Vector3)->Array:
    if cells.is_empty():return full
    return cells.get(Vector2i(floori(p.x/16.),floori(p.z/16.)),[])

func set_player_room(at:Vector3, free_camera:bool):
    # Use only the occupied room's shadow map. Check height as well as floor plan.
    var selected:OmniLight3D
    if not free_camera:
        for lamp:OmniLight3D in nearby(lamp_cells,room_lamps,at):
            var delta=lamp.global_position-at
            if absf(delta.x)>7 or absf(delta.z)>6:continue
            var p:Vector3=lamp.get_parent().to_local(at)
            if p.y>=-.1 and p.y<3.78 and absf(p.x)<6.36 and absf(p.z-2.)<5.9:
                selected=lamp
                break
    if selected==active_lamp:return
    if active_lamp:active_lamp.shadow_enabled=false
    active_lamp=selected
    if active_lamp:active_lamp.shadow_enabled=true

# Group identical plants locally, keeping individual tree collision shapes.
func _batch_groves(groups: Dictionary) -> void:
    for batch in groups.values():
        if batch.size()<3:
            continue
        var m := MultiMesh.new()
        m.transform_format = MultiMesh.TRANSFORM_3D
        m.mesh = batch[0].mesh
        m.instance_count = batch.size()
        var grove := MultiMeshInstance3D.new()
        grove.name = "Grove_" + str(grove_count)
        grove_count += 1
        grove.multimesh = m
        # Include displaced outer leaves in frustum and shadow culling.
        grove.extra_cull_margin=1.95
        add_child(grove)
        grove.global_transform = Transform3D(Basis.IDENTITY,batch[0].global_position)
        var inv := grove.global_transform.affine_inverse()
        for i in batch.size():
            m.set_instance_transform(i,inv*batch[i].global_transform)
            batch[i].visible = false


func _ready() -> void:
    # Keep unsupported screen passes out of the mobile environment even
    # while loading the scene, before the saved quality profile runs.
    if RenderingServer.get_current_rendering_method()=="forward_plus":
        var daylight:Environment=$Daylight.environment
        daylight.ssao_enabled=true
        daylight.ssil_enabled=true
        daylight.ssr_enabled=true
    preload("res://campus_light.gd").install(self)
    var raw := FileAccess.get_file_as_string("res://solids.json")
    var shapes: Array = JSON.parse_string(raw)
    # Exported wall panels share the same spatial groups and shape cache.
    shapes.append_array(JSON.parse_string(FileAccess.get_file_as_string("res://wall_panels.json")))
    # Use actual shore rocks instead of the invisible closed ring around the pond.
    shapes=shapes.filter(func(b):return not (b[1]==.44 and b[4]==.85 and b[5]==.54 and b[0]>-135 and b[0]<-51 and b[2]>-265 and b[2]<-224))
    shapes.append_array(JSON.parse_string(FileAccess.get_file_as_string("res://shore_rocks.json")))
    shapes=preload("res://study_layout.gd").collisions($Model,shapes)
    shapes=Washrooms.collisions($Model,shapes)
    var cache := {}
    var groups := {}
    for data in shapes:
        var p := Vector3(data[0], data[1], data[2])
        var key := Vector3i(floori(p.x/20.0), floori(p.y/4.0), floori(p.z/20.0))
        if not groups.has(key):
            var body := StaticBody3D.new()
            body.position = Vector3(key)*Vector3(20.0,4.0,20.0)
            add_child(body)
            groups[key] = body
        var parent_body: StaticBody3D = groups[key]
        var dims := Vector3(data[3],data[4],data[5])
        if not cache.has(dims):
            var box := BoxShape3D.new()
            box.size = dims
            cache[dims] = box
        var id := parent_body.create_shape_owner(parent_body)
        var basis3 := Basis(Vector3.UP,data[6])*Basis(Vector3.RIGHT,data[7])
        parent_body.shape_owner_set_transform(id,Transform3D(basis3,p-parent_body.position))
        parent_body.shape_owner_add_shape(id,cache[dims])
        shape_count += 1
    var print_mesh=preload('res://class_print.gd').build()
    var classroom_flag=NationalFlag.classroom()
    var dining=preload("res://dining_detail.gd").new()
    dining.install(self)
    var interior=preload("res://classroom_details.gd").new()
    var screen_coats:Dictionary={}
    var shelf_books=preload('res://class_print.gd').books()
    var plots := {}
    var hall_glass := {}
    # Linked room instances use the same light, clear window glass.
    var pane := glazing.make_pane()
    var photo:=preload("res://hall_photo.gd").new()
    photo.install(self,pane)
    var pane_slots:={}
    for child in $Model.find_children("*","Node3D",true,false):
        var label := String(child.name)
        if child is MeshInstance3D:
            var group=label.get_slice("_",0)
            # Blender exports each upright character as a separate text mesh.
            if group in ["东","西","餐","厅"] and child.mesh:
                for slot in child.mesh.get_surface_count():
                    if child.mesh.surface_get_material(slot).resource_name=="c87b4d":
                        child.set_surface_override_material(slot,dining.lettering)
            if label in ["Readers","WestSeal","Sundial"]:
                # The relief is baked in tangent space on a 40 cm casting sample.
                for slot in child.mesh.get_surface_count():
                    var source:=child.mesh.surface_get_material(slot) as StandardMaterial3D
                    if source.resource_name not in ["735035","504531","a57b48"]:continue
                    var bronze:=source.duplicate() as StandardMaterial3D
                    bronze.normal_enabled=true
                    bronze.normal_texture=preload("res://Baked/BronzeCast.png")
                    bronze.uv1_scale=Vector3(10,10,10)
                    bronze.normal_scale=1.14
                    child.set_surface_override_material(slot,bronze)
            if label=="Gate" or label.begins_with("ExitGlass_"):glazing.apply_trim(child)
            if label in ["GraduationBoard","GraduationMessage"]:child.visible=false
            if label=="BedroomFit":
                child.visibility_range_end=52.
                child.visibility_range_end_margin=6.
            if group=="Room":interior.dress_windows(child)
            photo.prepare(child,label)
            if group in ["Room","Fitout","Door","Bay"]:interior.apply(child,group)
            if group=="Room":photo.dress(child)
            # Blender font meshes extrude 25 mm on either side of the local Y
            # axis. Seat the small print just above its panel, not in mid-air.
            if label.begins_with("消防栓"):
                child.translate_object_local(Vector3(0,-.027,0))
                child.scale.y=.075
            elif label.begins_with("班 级 公 示 栏"):
                child.translate_object_local(Vector3(0,-.014,0))
                child.scale.y=.09
            elif label.begins_with("今日有心"):
                child.translate_object_local(Vector3(0,-.020,0))
                child.scale.y=.10
            if label.ends_with("_Frame") or label=="ResidenceSample" or label.begins_with("ExitGlass_"):
                for slot in child.mesh.get_surface_count():
                    var paint_id=child.mesh.surface_get_material(slot).resource_name
                    if paint_id=="7b909f":
                        child.set_surface_override_material(slot,pane)
                    elif label.ends_with("_Frame") and paint_id in ["e77735","ae4835","ba382a","c84832","b6392b","bc6642","be4e36","b94432"]:
                        if not screen_coats.has(paint_id):
                            screen_coats[paint_id]=interior.powder(paint_id)
                        child.set_surface_override_material(slot,screen_coats[paint_id])
            if label.begins_with("Gym"):
                const ARENA_FINISH={"29bdb4":0,"e05174":0,"162432":2,"e74529":3,
                    "d32f23":4,"1860ad":5,"d4312c":5,"cbd7d3":6,"c1ccca":6}
                if label in ["GymTruss","GymSeats","GymCourt","GymStage"]:
                    child.visibility_range_end=94.
                    child.visibility_range_end_margin=6.
                for slot in child.mesh.get_surface_count():
                    var material:StandardMaterial3D=child.mesh.surface_get_material(slot)
                    var tint=material.resource_name
                    if tint=="708a99":
                        child.set_surface_override_material(slot,pane)
                    elif ARENA_FINISH.has(tint):
                        var finish:=ShaderMaterial.new()
                        finish.shader=preload("res://arena_finish.gdshader")
                        finish.set_shader_parameter("base",material.albedo_color)
                        finish.set_shader_parameter("kind",ARENA_FINISH[tint])
                        if ARENA_FINISH[tint]==6:
                            finish.set_shader_parameter("stone",preload("res://Huaxian_Steps.png"))
                        child.set_surface_override_material(slot,finish)
            if label=="Ceremony":NationalFlag.ceremony(child)
            if label=='EastGrove':preload('res://grove_detail.gd').refine(child)
            if label.begins_with("Fitout_"):
                fitouts += 1
                var print_node=MeshInstance3D.new()
                print_node.mesh=print_mesh
                print_node.visibility_range_end=24
                print_node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
                child.add_child(print_node)
                var shelf=MultiMeshInstance3D.new()
                shelf.multimesh=shelf_books
                shelf.visibility_range_end=16
                shelf.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
                child.add_child(shelf)
                child.visibility_range_end = 29.0
                child.visibility_range_end_margin = 0.0
            elif label.begins_with("Plaque_"):
                child.visibility_range_end = 38.0
            elif label.begins_with("Plant_"):
                child.extra_cull_margin=1.95
                var pos := to_local(child.global_position)
                var tile := Vector3i(floori(pos.x/70),floori(pos.z/70),child.mesh.get_instance_id() % 2147483647)
                if not plots.has(tile):
                    plots[tile] = []
                plots[tile].append(child)
        if label in ["CourtTrim","SouthDetail","PromenadeDetail","PondPlaques","Exhibits","TreeBands","DiningFit_East","DiningFit_West"] and child is MeshInstance3D:
            child.visibility_range_end=128. if label.begins_with("DiningFit") else 164.
            child.visibility_range_end_margin=9.
        if label.begins_with("DiningFit_") or label.begins_with("Dining_"):
            dining.refine(child,label)
        if label.begins_with("Bay_") and child is MeshInstance3D:
            if not hall_glass.has(child.mesh):
                for slot in child.mesh.get_surface_count():
                    var finish:Material=child.mesh.surface_get_material(slot)
                    if finish != null and finish.resource_name.begins_with("FacadeGlass0"):
                        hall_glass[child.mesh]=slot
            if hall_glass.has(child.mesh):
                child.set_surface_override_material(hall_glass[child.mesh],pane)
        if label.begins_with("Room_"):
            NationalFlag.hang(child,classroom_flag)
            if not pane_slots.has(child.mesh):
                pane_slots[child.mesh]=-1
                for slot in child.mesh.get_surface_count():
                    var mat:Material=child.mesh.surface_get_material(slot)
                    if mat!=null and mat.resource_name.begins_with("aec3c7"):
                        pane_slots[child.mesh]=slot
            var pane_slot:int=pane_slots[child.mesh]
            if pane_slot>=0:
                child.set_surface_override_material(pane_slot,pane)
            room_count += 1
            var lamp := OmniLight3D.new()
            lamp.light_color = Color.WHITE
            lamp.light_energy = .68
            lamp.omni_range = 6.4
            lamp.omni_attenuation = 1.13
            lamp.light_specular = 0.2
            lamp.distance_fade_enabled = true
            lamp.distance_fade_begin = 14.0
            lamp.distance_fade_length = 8.0
            lamp.position = Vector3(-0.5,2.92,2)
            lamp.shadow_caster_mask=2
            lamp.shadow_blur=1.55
            lamp.shadow_opacity=.89
            child.add_child(lamp)
            room_lamps.append(lamp)
        if label=="Campus_Base" and child is MeshInstance3D:
            var source: StandardMaterial3D
            var slot := -1
            for u in child.mesh.get_surface_count():
                var source_mat: Material = child.mesh.surface_get_material(u)
                if source_mat==null:
                    continue
                if source_mat.resource_name=="Asphalt":
                    source = source_mat
                if source_mat.resource_name=="827f7c":
                    slot = u
            if source!=null and slot>=0:
                var apron: StandardMaterial3D = source.duplicate()
                apron.albedo_color = Color(.96,.94,.92)
                child.set_surface_override_material(slot,apron)
        if label.begins_with("WC_"):
            Washrooms.install(child)
            wc_count += 1
        elif label.begins_with("男 卫") or label.begins_with("女 卫"):
            Washrooms.align_sign(child,label.begins_with("男"))
        if label.begins_with("Door_") or label.begins_with("ExitGlass_"):
            if label.begins_with("ExitGlass_"):
                child.set_meta("swing",signf(child.position.x)*(1. if label.ends_with("L") else -1.))
            doors.append(child)
            child.set_meta("closed_angle",child.rotation.y)
            child.set_meta("open",false)
            var panel := StaticBody3D.new()
            panel.name = "Panel"
            var s := BoxShape3D.new()
            s.size = Vector3(1.221,2.29,0.087)
            var hit := CollisionShape3D.new()
            hit.shape = s
            hit.position = Vector3(0.611,1.168,0)
            child.add_child(panel)
            panel.add_child(hit)
    _batch_groves(plots)
    print("Room glass variants ",pane_slots.size()," ground floor ",photo.corridors)
    # A single open door beyond the foreground desks. All other doors stay operable.
    for d in doors:
        if String(d.name) in ["Door_B_S204R"]:
            d.rotation.y=float(d.get_meta("closed_angle"))+PI/2
            d.set_meta("open",true)
    preload("res://fountain.gd").install(self)
    # 4 号楼, west-facing plaza front. Only use with the matching trimmed frame.
    var four_frame:MeshInstance3D=$Model/B_Frame
    if four_frame.mesh.has_meta("flag_photo"):
        var front=preload("res://FourFront.glb").instantiate()
        front.name="FourFrontPhoto"
        add_child(front)
        var reflection=four_frame.mesh.surface_find_by_name("FacadeGlass0")
        for slot in four_frame.mesh.get_surface_count():
            if four_frame.mesh.surface_get_material(slot).resource_name=="FacadeGlass0":
                reflection=slot
                break
        for part in front.find_children("*","MeshInstance3D",true,false):
            part.gi_mode=GeometryInstance3D.GI_MODE_DISABLED
            for slot in part.mesh.get_surface_count():
                match part.mesh.surface_get_material(slot).resource_name:
                    "Glazing":part.set_surface_override_material(slot,pane)
                    "Reflection":
                        if reflection>=0:part.set_surface_override_material(slot,four_frame.get_active_material(reflection))
                    "Terracotta":part.set_surface_override_material(slot,interior.powder("bc6642"))
    _south_gate_mounts()
    var south_display=preload("res://gate_display.gd").new()
    south_display.name="SouthGateDisplay"
    add_child(south_display)
    _stone_book_ink()
    print("HUAXIAN rooms=",room_count," door_panels=",doors.size()," toilets=",wc_count," static_shapes=",shape_count," fitouts=",fitouts," groves=",grove_count)

func closest_door(p: Vector3) -> Node3D:
    var result: Node3D = null
    var best := 2.3*2.3
    for d:Node3D in nearby(door_cells,doors,p):
        if absf(d.global_position.y - p.y)>1.6:
            continue
        var delta := p.distance_squared_to(d.to_global(Vector3(0.61,1,0)))
        if delta < best:
            result = d
            best = delta
    return result

func toggle(d: Node3D) -> void:
    if d==null or d.get_meta("busy",false):
        return
    if d.has_meta("swing"):
        var key := String(d.name)
        var partner:Node3D=d.get_parent().get_node(key.left(-1)+("R" if key.ends_with("L") else "L"))
        if partner.get_meta("busy",false):return
        _swing(partner)
    _swing(d)

func _swing(d:Node3D) -> void:
    var was_open: bool = d.get_meta("open")
    var a: float = d.get_meta("closed_angle")
    d.set_meta("busy",true)
    d.set_meta("open",not was_open)
    # Don't push a player standing by the latch when the leaf sweeps outward.
    var panel:StaticBody3D = d.get_node("Panel")
    panel.collision_layer=0
    var t := create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
    t.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
    t.tween_property(d,"rotation:y",a if was_open else a+PI*0.5*float(d.get_meta("swing",1.)),0.34)
    t.tween_callback(func():
        panel.collision_layer=1
        d.set_meta("busy",false)
    )

# Replace the two legacy vertical inscriptions only. Other signs share
# individual glyphs, so check all three coordinates before hiding anything.
func _south_gate_mounts():
    var letters:Dictionary={}
    const TITLE="河南省滑县一中"
    for part in $Model.get_children():
        if not part is MeshInstance3D:continue
        var at:Vector3=part.position
        if absf(absf(at.x)-13.45)>.01 or absf(at.z-3.043)>.01:continue
        var row:=TITLE.find(String(part.name).get_slice("_",0).get_slice(".",0))
        if row<0 or absf(at.y-(7.86-.946*row))>.01:continue
        letters[row+(7 if at.x>0. else 0)]=part
    if letters.size()!=14:
        push_warning("South gate changed. Keeping original inscription.")
        return
    var kit=preload("res://SouthMounts.glb").instantiate()
    kit.name="SouthPlaqueDetail"
    for part in kit.find_children("*","MeshInstance3D",true,false):
        part.gi_mode=GeometryInstance3D.GI_MODE_DISABLED
        part.visibility_range_end=112.
        part.visibility_range_end_margin=4.
    add_child(kit)
    for part in letters.values():part.hide()

# The central stone book in 05_Details.py has 24 facets per leaf.
# Conform the existing inscription to the same slopes without moving its centre.
func _stone_book_ink():
    var red:=StandardMaterial3D.new()
    red.albedo_color=Color("ab342d")
    red.roughness=.70
    for part in $Model.get_children():
        if not part is MeshInstance3D:continue
        var mount:Vector3=part.position
        if absf(mount.z+114.)>.001 or absf(absf(mount.x)-1.50)>.001 or absf(mount.y-1.93)>.001:continue
        if part.mesh.get_surface_count()!=1 or part.mesh.surface_get_material(0).resource_name!="644531":continue
        var a:Array=part.mesh.surface_get_arrays(0)
        var verts:PackedVector3Array=a[Mesh.ARRAY_VERTEX]
        var low:float=part.mesh.get_aabb().position.y
        for i in verts.size():
            var v:Vector3=part.transform*verts[i]
            var t:=clampf((absf(v.x)-.014)/2.92,0.,1.)
            var q:=floorf(24.*t)/24.
            var ripple:=lerpf(sin(q*PI*.95),sin((q+1./24.)*PI*.95),24.*(t-q))
            var level:=1.736+.203*ripple-.058*t-(v.z+114.)*.088
            v.y=level+.002+(verts[i].y-low)*.24
            verts[i]=part.transform.affine_inverse()*v
        a[Mesh.ARRAY_VERTEX]=verts
        var curved:=ArrayMesh.new()
        curved.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,a)
        curved.surface_set_material(0,red)
        part.mesh=curved
        part.set_meta("book_ink",true)
