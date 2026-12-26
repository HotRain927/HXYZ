extends SceneTree
var errors:=0
func check(ok:bool, label:String):
    if not ok:
        print("FAIL ",label)
        errors+=1
func _initialize():run.call_deferred()
func run():
    var game=load("res://Tour.tscn").instantiate()
    var p=game.get_node("Visitor")
    p.set_meta("click_to_play",true)
    root.add_child(game)
    p.set_physics_process(false)
    await physics_frame
    await physics_frame
    var model=p.campus.get_node("Model")
    var kit=p.campus.get_node_or_null("SouthPlaqueDetail")
    check(kit!=null,"mounted")
    if not kit:quit(1);return
    var pages:=0
    for obj in model.get_children():
        if not obj.has_meta("book_ink"):continue
        pages+=1
        var points:PackedVector3Array=obj.transform*obj.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
        var ink:Color=obj.mesh.surface_get_material(0).albedo_color
        check(ink.r>ink.g*2.,"red engraving")
        for pt in points:
            var u:float=(absf(pt.x)-.014)/2.92
            var top:=1.736+.203*sin(u*PI*.95)-.058*u-(pt.z+114.)*.088
            if u<0. or u>1. or absf(pt.z+114.)>1.84 or pt.y<top or pt.y>top+.022:
                check(false,"ink page contact "+str(pt))
                break
    check(pages==2,"two stone leaves")
    print("book panels ",pages)
    var replaced:=0
    for obj in model.get_children():
        if absf(absf(obj.position.x)-13.45)<.01 and absf(obj.position.z-3.043)<.015 and not obj.visible:replaced+=1
    check(replaced==14,"14 old glyphs hidden")
    var axes:={}
    for part in kit.find_children("*","MeshInstance3D",true,false):
        for i in part.mesh.get_surface_count():
            if not part.mesh.surface_get_material(i).resource_name.begins_with("Ink"):continue
            var pigment=part.mesh.surface_get_material(i).albedo_color
            check(maxf(pigment.r,maxf(pigment.g,pigment.b))<.22,"ink contrast")
            var pts:PackedVector3Array=part.global_transform*part.mesh.surface_get_arrays(i)[Mesh.ARRAY_VERTEX]
            for pt in pts:
                var row:=roundi((7.86-pt.y)/.946)
                if (absf(absf(pt.x)-13.45)>.467 or pt.z<3.026 or pt.z>3.068 or row<0 or row>6):
                    check(false,"out of bounds "+str(pt))
                    break
                axes[(7 if pt.x>0 else 0)+row]=true
    check(axes.size()==14,"seven per side")
    var bank=preload("res://basins.gd").new()
    bank.mask=bank.SHORE.get_image()
    # The headless renderer returns identity for MultiMesh transforms.
    # Recreate the pond on a private model and inspect positions before upload.
    var copy=load("res://Huaxian.glb").instantiate()
    var roots:Array[Vector3]=[]
    var lotus=preload("res://lotus.gd")
    lotus.install(copy,bank,func(pos):roots.append(pos))
    var dry:=0
    for point in roots:
        if bank.sample_water(point).g<.5:dry+=1
    var pond:=roots.size()
    var count:=0
    for obj in model.get_children():
        if obj.name.begins_with("WaterLilies_"):count+=obj.multimesh.instance_count
    var canal:=count-pond
    var mesh=copy.get_node("LotusMarginals").mesh
    var stems:=0
    for i in mesh.get_surface_count():
        if mesh.surface_get_material(i).resource_name!="43733e":continue
        var a=mesh.surface_get_arrays(i)
        var indices=a[Mesh.ARRAY_INDEX]
        var v=a[Mesh.ARRAY_VERTEX]
        for j in range(0,indices.size(),48):
            var bounds:=AABB(v[indices[j]],Vector3.ZERO)
            for n in range(j,j+48):bounds=bounds.expand(v[indices[n]])
            check(bank.sample_water(bounds.get_center()).g>=.5,"whole wet stem")
            stems+=1
    check(stems>200 and pond>4000 and dry==0 and canal==78,"wet roots, intact canal")
    print("South gate axes=",axes.size()," replaces=",replaced," pads=",pond," dry=",dry," stems=",stems," canal=",canal)
    copy.free()
    bank.particles.free()
    print("PositionEvidence errors=",errors)
    quit(errors)
