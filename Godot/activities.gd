extends Node
# Measurements in Class mesh coordinates. The bay transform handles both
# wings and the reduced X scale of the teaching blocks.
const Board=preload("res://teaching_board.gd")
const Layout=preload("res://study_layout.gd")
const PANES=[-4.815,-.535,3.745]
var p
var room:MeshInstance3D
var target:=""
var point:=Vector3.ZERO
var middle_seat:=Vector3.ZERO
var slot:=0
var tip:Label
var editor=preload("res://chalkboard.gd").new()
var court=preload("res://playground.gd").new()
var sitting:=false
var stand_up:=false
var seat_time:=0.
var glance:=Vector2.ZERO
var seat_world:=Vector3.ZERO
var seat_yaw:=0.
var start_yaw:=0.
var start_pitch:=0.
var entry_yaw:=0.
var switches:Mesh
var sash:Mesh
var dark:=StandardMaterial3D.new()
var busy:={}
var gap:={}
var power:={}
var hint:=""
var message:=""
var life:=0.

func setup(player):
    p=player
    dark.albedo_color=Color("8d9496")
    var layer:=CanvasLayer.new()
    layer.layer=14
    add_child(layer)
    layer.add_child(editor)
    tip=Label.new()
    p.get_node("HUD").add_child(tip)
    tip.set_anchors_preset(Control.PRESET_TOP_LEFT)
    tip.grow_horizontal=Control.GROW_DIRECTION_BOTH
    tip.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
    tip.add_theme_font_override("font",editor.font)
    tip.add_theme_font_size_override("font_size",18)
    tip.add_theme_color_override("font_color",Color("fff2cf"))
    var panel:=StyleBoxFlat.new()
    panel.bg_color=Color(.06,.13,.15,.94)
    panel.set_corner_radius_all(9)
    panel.content_margin_left=18
    panel.content_margin_right=18
    panel.content_margin_top=10
    panel.content_margin_bottom=10
    tip.add_theme_stylebox_override("normal",panel)
    tip.hide()
    add_child(court)
    court.setup(p)
    var parts=[]
    for k in [-1,1]:
        parts.append([Vector3(4.10*k,1.19,-3.881),Vector3(.178,.203,.046),Color("dce2df")])
        parts.append([Vector3(4.10*k,1.19,-3.85),Vector3(.127,.138,.028),Color("acb8b7")])
        parts.append([Vector3(4.10*k,1.225,-3.833),Vector3(.048,.012,.009),Color("328879")])
    switches=kit(parts)
    parts=[]
    for k in [-1,1]:
        parts.append([Vector3(k*.492,0,0),Vector3(.047,1.52,.048),Color("526878")])
        parts.append([Vector3(0,k*.733,0),Vector3(.958,.047,.048),Color("526878")])
    parts.append([Vector3(-.444,-.12,-.042),Vector3(.032,.238,.066),Color("d2d8d6")])
    sash=kit(parts)
    for lamp in p.campus.room_lamps:
        var host=lamp.get_parent()
        detail(host,switches,Vector3.ZERO,"LightSwitches")
        for i in PANES.size():detail(host,sash,Vector3(PANES[i],1.796,7.82),"Sash"+str(i))
    p.get_window().focus_exited.connect(cancel)

func kit(parts:Array)->Mesh:
    var st:=SurfaceTool.new()
    st.begin(Mesh.PRIMITIVE_TRIANGLES)
    var unit:=BoxMesh.new().get_mesh_arrays()
    for item in parts:
        for i in unit[Mesh.ARRAY_INDEX]:
            st.set_color(item[2])
            st.set_normal(unit[Mesh.ARRAY_NORMAL][i])
            st.add_vertex(item[0]+unit[Mesh.ARRAY_VERTEX][i]*item[1])
    var mat:=StandardMaterial3D.new()
    mat.vertex_color_use_as_albedo=true
    mat.roughness=.45
    st.set_material(mat)
    return st.commit()

func detail(host:Node3D,mesh:Mesh,where:Vector3,label:String):
    var part:=MeshInstance3D.new()
    part.name=label
    part.mesh=mesh
    part.position=where
    part.visibility_range_end=19.
    part.visibility_range_end_margin=2.
    part.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    host.add_child(part)

func available()->bool:
    return not (p.fly or p.jet or p.swimming or p.low or p.action!="" or p.jump_load>0. or p.immersion>.01) and p.is_on_floor()

func scan():
    target=""
    room=null
    if not available():return
    var here:Vector3=p.global_position
    p.campus.set_player_room(here,false)
    var lamp=p.campus.active_lamp
    if not lamp:
        if court.find_line(here):target="shot"
        return
    room=lamp.get_parent()
    var at:=room.to_local(here)
    if absf(at.y)>.21 or at.z< -3.92 or at.z>7.85:return
    if at.z< -2.55 and absf(absf(at.x)-4.10)<1.16:
        target="lamp"
        return
    if at.x< -4.12 and Board.side(at.z)!=0:
        slot=Board.side(at.z)
        target="board"
        return
    if at.z>6.49 and -p.global_basis.z.dot(room.global_basis.z)>-.28:
        for i in PANES.size():
            if absf(at.x-PANES[i]-.39)<1.42:
                target="window"
                slot=i
                return
    var best:=1.32
    var look:Vector3=-p.global_basis.z
    for j in Layout.config.columns.size():
        # Select the aisle seat on the near edge of a group. The middle
        # stool is reachable from either edge via the sprint modifier.
        if j%3==1:continue
        var z:float=Layout.config.columns[j]
        if absf(at.z-z)>1.23:continue
        if (j%3==0 and at.z<z) or (j%3==2 and at.z>z):continue
        for i in int(Layout.config.rows):
            var local:=Layout.seat(i,j)
            # Do not sit through a desktop from the row in front.
            if at.x<local.x-.42:continue
            var to:Vector3=room.to_global(local)-here
            to.y=0.
            var d:=to.length()
            if d>1.23:continue
            var score:=d-.27*look.dot(to.normalized())
            if score<best:
                best=score
                point=local
                middle_seat=Layout.seat(i,j-j%3+1)
                target="seat"

func window_id()->String:return str(room.name)+"/"+str(slot)

func toggle_lamp():
    var lamp=p.campus.active_lamp
    var on:bool=not power.get(room.name,true)
    power[room.name]=on
    lamp.visible=on
    room.get_node("BoardLamp").visible=on
    var desks:MeshInstance3D=p.campus.get_node("Model/Fitout_"+str(room.name).trim_prefix("Room_"))
    desks.set_instance_shader_parameter("classroom_power",1. if on else 0.)
    var equipment:MeshInstance3D=room.get_node("ClassEquipment")
    for i in equipment.mesh.get_surface_count():
        var finish:=equipment.mesh.surface_get_material(i) as StandardMaterial3D
        if finish and finish.emission_enabled:
            equipment.set_surface_override_material(i,null if on else dark)
    tell("教室灯已打开" if on else "教室灯已关闭")

func slide():
    var id:=window_id()
    if busy.has(id):return
    var glass:ShaderMaterial
    for i in room.mesh.get_surface_count():
        if room.mesh.surface_get_material(i).resource_name.begins_with("aec3c7"):
            glass=room.get_surface_override_material(i)
            if not room.has_meta("sliders"):
                glass=glass.duplicate(false)
                p.campus.glazing.surfaces.append(glass)
                glass.set_shader_parameter("open_width",Vector3.ZERO)
                room.set_surface_override_material(i,glass)
                room.set_meta("sliders",true)
            break
    if not glass:return
    var index:=slot
    var curtain_host:=room
    var knob:Node3D=room.get_node("Sash"+str(index))
    var opened:bool=not gap.get(id,false)
    gap[id]=opened
    busy[id]=true
    var anim=create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
    anim.tween_method(func(value:float):
        knob.position.x=PANES[index]+value
        var widths:Vector3=glass.get_shader_parameter("open_width")
        widths[index]=value
        glass.set_shader_parameter("open_width",widths)
        curtain_host.set_instance_shader_parameter("classroom_windows",widths)
    ,0. if opened else 1.028,1.028 if opened else 0.,.52)
    anim.tween_callback(func():busy.erase(id))
    tell("已推开窗扇" if opened else "已关窗")

func enter_seat():
    sitting=true
    stand_up=false
    seat_time=0.
    glance=Vector2.ZERO
    start_yaw=p.rotation.y
    start_pitch=p.eye.rotation.x
    entry_yaw=p.avatar.facing
    seat_yaw=room.global_rotation.y+PI*.5
    seat_world=room.to_global(point+Vector3(.10,0,0))
    seat_world.y=p.global_position.y
    p.velocity=Vector3.ZERO
    p.cancel_action()
    p.shoes.stop()
    p.last_space=-1000
    p.contact.visible=false
    p.marker.hide()
    p.hud.hide()
    life=0.

func seated(dt:float):
    # Keep the capsule at the verified aisle position while the visual
    # skeleton sits on the stool. No collision disabling or blind teleport.
    seat_time=move_toward(seat_time,0. if stand_up else 1.,dt/.39)
    var u:=smoothstep(0.,1.,seat_time)
    p.rotation.y=lerp_angle(start_yaw,seat_yaw+glance.x,u)
    p.eye.rotation.x=lerpf(start_pitch,-.065+glance.y,u)
    var av=p.avatar
    av.facing=lerp_angle(entry_yaw,seat_yaw+PI,u)
    av.step(dt,Vector3.ZERO,true,0.,false,false,"",0.,1.)
    av.sit(u)
    av.pose("Head",-.5*glance.y*u,glance.x*.49*u)
    av.position+=p.global_basis.inverse()*(seat_world-p.global_position)*u
    p.update_view_for_seat(u,seat_world)
    if stand_up and seat_time==0.:
        sitting=false
        p.last_space=-1000
        p.contact.visible=true
        p.hud.show()
        p.update_view(0.)

func cancel():
    if editor.visible:editor.finish()
    if sitting:stand_up=true
    court.cancel()

func consume(e:InputEvent)->bool:
    if editor.visible:return true
    if e is InputEventMouseMotion and (sitting or court.charging):
        if sitting:
            glance-=e.relative*float(p.keys.options.sensitivity)*.000023
            glance=glance.clamp(Vector2(-1.38,-.88),Vector2(1.38,.85))
        return true
    if not (e is InputEventKey or e is InputEventMouseButton):return false
    var id:int=p.keys.action(e)
    if sitting:
        if e.pressed and not e.is_echo():
            if id in [KEY_F,KEY_ESCAPE,KEY_SPACE,KEY_W,KEY_S,KEY_A,KEY_D]:stand_up=true
            if id==KEY_V:
                p.third_person=not p.third_person
                p.eye.fov=63. if p.third_person else 72.
        return true
    if court.charging:
        if not e.pressed and id==KEY_F:court.release()
        elif e.pressed and id==KEY_ESCAPE:court.cancel()
        return true
    if id!=KEY_F:return false
    if not e.pressed or e.is_echo():return true
    scan()
    match target:
        "lamp":toggle_lamp()
        "window":slide()
        "board":
            p.velocity=Vector3.ZERO
            p.last_space=-1000
            editor.begin(p,room,slot)
        "seat":
            if p.keys.down(KEY_SHIFT) or (e.shift_pressed and p.keys.bindings[KEY_SHIFT]==KEY_SHIFT):
                point=middle_seat
            enter_seat()
        "shot":court.start()
    return true

func tell(s:String):
    message=s
    life=.85

func tick(dt:float)->bool:
    life-=dt
    if editor.visible:return true
    court.step(dt)
    if sitting:
        seated(dt)
    if Engine.get_physics_frames()%6==0 and not sitting:scan()
    var action:=""
    if sitting:action="起立   ·   Esc 返回"
    elif court.charging:action="松开投篮   ·   Esc 取消"
    elif target=="shot" and not court.flying:action="按住蓄力投篮   ·   命中 %d / %d"%[court.made,court.attempts]
    elif target=="lamp":action="关灯" if power.get(room.name,true) else "开灯"
    elif target=="window":action="关窗" if gap.get(window_id(),false) else "推窗"
    elif target=="board":action="黑板书写"
    elif target=="seat":action="坐下    "+p.keys.title(KEY_SHIFT)+"+"+p.keys.title(KEY_F)+"   坐中间"
    var next:String=p.keys.title(KEY_F)+"   "+action if action!="" else ""
    if life>0.:next=message
    if court.result_time>0.:next=court.result
    if next!=hint or (tip.visible and absf(tip.position.y-p.get_viewport().get_visible_rect().size.y+177.)>.5):
        hint=next
        tip.text=next
        tip.reset_size()
        tip.position=Vector2((p.get_viewport().get_visible_rect().size.x-tip.size.x)*.5,p.get_viewport().get_visible_rect().size.y-177.)
        tip.visible=not next.is_empty()
    return sitting or court.charging
