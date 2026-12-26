extends SceneTree
var errors:=0
var checks:=0

func ck(ok:bool,label:String):
    checks+=1
    if not ok:
        errors+=1
        print("FAIL ",label)

func _initialize():run.call_deferred()

func run():
    var game=load("res://Tour.tscn").instantiate()
    var p=game.get_node("Visitor")
    p.set_meta("click_to_play",true)
    root.add_child(game)
    p.set_physics_process(false)
    await physics_frame
    var model=p.campus.get_node("Model")
    var prototype:Mesh=model.get_node("Fitout_A_S101").mesh
    var n:=0
    var sets:={}
    for obj in model.get_children():
        if not obj is MeshInstance3D or not str(obj.name).begins_with("Room_"):continue
        n+=1
        var fit=model.get_node("Fitout_"+str(obj.name).trim_prefix("Room_"))
        ck(fit.mesh==prototype and fit.get_active_material(prototype.get_surface_count()-1).shader==preload("res://ceiling_fan.gdshader"),"fixture "+str(obj.name))
        var count:=0
        for i in obj.mesh.get_surface_count():
            var mat=obj.get_active_material(i)
            if mat is ShaderMaterial and mat.shader==preload("res://curtain.gdshader"):
                count+=1
                if not sets.has(obj.mesh):
                    var panel=obj.mesh.surface_get_arrays(i)
                    var v:PackedVector3Array=panel[Mesh.ARRAY_VERTEX]
                    ck(v.size()>500 and panel[Mesh.ARRAY_INDEX].size()>=1536,"folds")
                    var across:={}
                    var inside:=true
                    for point in v:
                        inside=inside and point.z>7.50 and point.z<7.70 and point.y<3.43 and point.y>.71
                        var anchor:=signf(point.x)*(6.02 if absf(point.x)>4. else 2.61)
                        inside=inside and absf(point.x-anchor)<.282
                        across[anchor]=true
                    ck(inside and across.size()==4,"four panels")
        sets[obj.mesh]=true
        ck(count==2,"hem "+str(obj.name))
    ck(n==160,"rooms")
    var arrays=prototype.surface_get_arrays(prototype.get_surface_count()-1)
    for k in prototype.get_surface_count()-1:
        ck(prototype.surface_get_material(k).resource_name not in ["dfd3b7","Plaster","fffde9"],"legacy fixture")
    var src=preload("res://Baked/ClassCeiling.res")
    var vertices=arrays[Mesh.ARRAY_VERTEX]
    var colors=arrays[Mesh.ARRAY_COLOR]
    for indices in [arrays[Mesh.ARRAY_INDEX],src.get_meta("proxy")]:
        var fans:={}
        var lamps:={}
        var safe:=true
        for index in indices:
            var pt:Vector3=vertices[index]
            var tag:float=colors[index].a
            if tag>.65:lamps[Vector2i(roundi(pt.x/4.),roundi((pt.z-2.)/3.7))]=true
            elif tag>.25:
                var axis:=Vector2(2. if pt.x>0. else -2.,4.1 if pt.z>2. else -.1)
                fans[axis]=true
                safe=safe and ((Vector2(pt.x,pt.z)-axis)*Vector2(11.9/13.,1.)).length()<.99 and pt.y>2.87 and pt.y<3.17
        ck(fans.size()==4 and lamps.size()==9 and safe,"hardware "+str([fans.size(),lamps.size(),safe]))
    var room=model.get_node("Room_A_S101")
    var other=model.get_node("Room_D_N405")
    var a=p.activities
    a.room=room
    p.campus.active_lamp=p.campus.room_lamps.filter(func(l):return l.get_parent()==room)[0]
    var board=room.get_node("ClassEquipment")
    var slot:=-1
    for i in board.mesh.get_surface_count():
        if board.mesh.surface_get_material(i).emission_enabled:slot=i
    ck(slot>=0,"board tubes")
    var fit=model.get_node("Fitout_A_S101")
    for on in [false,true]:
        a.toggle_lamp()
        ck(board.get_active_material(slot).emission_enabled==on and other.get_node("ClassEquipment").get_active_material(slot).emission_enabled,"independent switches")
        ck(fit.get_instance_shader_parameter("classroom_power")==float(on),"ceiling power")
        for i in room.mesh.get_surface_count():
            if room.mesh.surface_get_material(i).resource_name=="fffde9":ck(room.get_surface_override_material(i)!=a.dark,"corridor lamp")
    for i in [0,2,1,2,1,0]:
        a.room=room
        a.slot=i
        a.slide()
        a.room=other
        for j in 39:await process_frame
        var control=room.get_instance_shader_parameter("classroom_windows")
        var sash:=Vector3.ZERO
        for j in 3:sash[j]=room.get_node("Sash"+str(j)).position.x-a.PANES[j]
        ck(control is Vector3 and (control-sash).length()<.002,"window "+str(control)+" "+str(sash))
    ck(other.get_instance_shader_parameter("classroom_windows") in [null,Vector3.ZERO],"adjacent room")
    print("ClassCeiling rooms=",n," sets=",sets.size()," checks=",checks," errors=",errors)
    quit(errors)
