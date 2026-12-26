extends SceneTree
var errors=0
func check(ok,label):
    if not ok:errors+=1;print("FAIL ",label)
func _initialize():run.call_deferred()
func run():
    var game=load("res://Tour.tscn").instantiate()
    var player=game.get_node("Visitor")
    player.set_meta("click_to_play",true)
    root.add_child(game)
    player.set_physics_process(false)
    await physics_frame
    var c=player.campus
    var model=c.get_node("Model")
    for key in ["A","B","C","D"]:
        var frame=model.get_node(key+"_Frame")
        check(frame.mesh.has_meta("flag_photo")==(key=="B"),"only southeast frame")
    check(model.get_node("B_Frame").mesh.shadow_mesh==null,"no grille proxy")
    var front=c.get_node("FourFrontPhoto")
    var columns={}
    var upper={}
    for child in front.find_children("*","MeshInstance3D",true,false):
        for i in child.mesh.get_surface_count():
            var name=child.mesh.surface_get_material(i).resource_name
            var mat=child.get_active_material(i)
            if name not in ["Glazing","Reflection"]:continue
            var a=child.mesh.surface_get_arrays(i)
            var vertices:PackedVector3Array=child.global_transform*a[0]
            var uv:PackedVector2Array=a[Mesh.ARRAY_TEX_UV]
            if name=="Glazing":check(mat is ShaderMaterial,"clear lobby")
            else:check(mat.resource_name=="FacadeGlass0","upper facade material")
            for id in vertices.size():
                var p=vertices[id]
                var col=roundi((p.z+78.5)/2.19)
                var level=floori(p.y/4.)
                if name=="Glazing":columns[col]=true
                else:
                    upper[Vector2i(col,level)]=true
                    if absf(a[Mesh.ARRAY_NORMAL][id].x)>.99:check(absf(uv[id].y-(1.-p.y/4.))<.003,"upward glass UV")
    var letters=0
    for node in model.get_children():
        if node is MeshInstance3D and absf(node.position.x-50.51)<.002 and absf(node.position.z+78.5)<5.:
            var col=roundi((node.position.z+78.5)/2.19)
            var level=roundi(node.position.y/4.)
            if level not in [2,3]:continue
            check(upper.has(Vector2i(col,level)) and columns.has(col),"same bay")
            check(str(node.name).begins_with(("写好规范字" if level==2 else "说好普通话")[col+2]),"letter order")
            letters+=1
    check(columns.size()==5 and upper.size()==10 and letters==10,"five bays")
    print("FourFront clear=",columns.size()," upper=",upper.size()," letters=",letters," errors=",errors)
    quit(errors)

