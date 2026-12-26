extends SceneTree

var errors:=0
var checks:=0

func _initialize():
    run.call_deferred()

func expect(pass_test:bool,label):
    checks+=1
    if not pass_test:
        errors+=1
        if errors<10:print("FAIL ",label)

func run():
    var game=load("res://Tour.tscn").instantiate()
    var p=game.get_node("Visitor")
    p.set_meta("click_to_play",true)
    root.add_child(game)
    p.set_physics_process(false)
    await physics_frame
    await physics_frame
    var campus=game.get_node("Campus")
    var counts={}
    var halls={}
    var words={}
    for letter in campus.get_node("Model").get_children():
        if not letter is MeshInstance3D or not letter.mesh:continue
        var key=str(letter.name).get_slice("_",0)
        if key not in ["东","西","餐","厅"]:continue
        for slot in letter.mesh.get_surface_count():
            if letter.mesh.surface_get_material(slot).resource_name!="c87b4d":continue
            var mat=letter.get_active_material(slot)
            expect(mat.albedo_color.to_html(false)=="c57b4e" and mat.metallic>.6,"sign "+key)
            words[key]=words.get(key,0)+1
    expect(words=={"东":1,"西":1,"餐":2,"厅":2},"upright names")
    print("Sign characters ",words)
    var panels=0
    var cycles=0
    for child in campus.get_children():
        if child.get_script() and child.get_script().resource_path=="res://day_cycle.gd":
            cycles+=1
            expect(child.dining_soffits.size()==2,"ceiling count")
            for m in child.dining_soffits:
                var daylight=m.get_shader_parameter("daylight")
                expect(daylight!=null and daylight>0,"indirect fill")
        if child.has_meta("column_faces"):
            panels+=child.get_meta("column_faces")
            expect(child.material_override.albedo_texture.get_width()==768,"ink atlas")
            expect(child.mesh.surface_get_arrays(0)[Mesh.ARRAY_INDEX].size()==104*12,"column triangles")
        if not child.has_meta("dining_part"):continue
        var tag=child.get_meta("dining_part")
        var mm=child.multimesh
        counts[tag]=counts.get(tag,0)+mm.instance_count
        if tag=="lids":
            expect(child.material_override.get_shader_parameter("pressing").get_width()==512,"normal map")
            expect(mm.mesh.surface_get_arrays(0)[Mesh.ARRAY_TANGENT]!=null,"tangent data")
        for i in mm.instance_count:
            var v=child.get_meta("source_centres")[i] if child.has_meta("source_centres") else mm.get_instance_transform(i).origin

            var two=v.y>4
            var top=5.2825 if two else 1.213
            var bottom=v.y+mm.mesh.get_aabb().position.y
            if tag=="lids":
                var hall=Vector2i(signi(roundi(v.x)),int(two))
                halls[hall]=halls.get(hall,0)+1
                expect(abs(bottom-(5.42 if two else 1.2805))<.0003,"tin seating")
                expect(-v.z-mm.mesh.get_aabb().size.z*.5>305.665,"screen gap")
            if tag=="bowls":
                expect(abs(bottom-top-stack_rise(bottom-top))<.0003 and bottom>=top-.0003,"ceramic seating")
            if tag=="feet":expect(abs(bottom-top)<.0003,"shoe seating")
    expect(panels==416,"four faces of each dining pillar")
    var steel=load("res://dining_Brushed.res")
    var pts=steel.surface_get_arrays(0)[0]
    expect(steel.surface_get_arrays(0)[Mesh.ARRAY_TEX_UV2]!=null,"baked UV")
    for u in [-.75,0.,.75]:
        for z in [-.792,.792]:
            var edges=0
            for pt in pts:
                if pt.y>.438 and pt.y<.46 and abs(Vector2(pt.x-u,pt.z-z).length()-.165)<.004:edges+=1
            expect(edges>=24,"rolled rim")
    print("Column panels ",panels," tables ",counts.get("seats",0))
    expect(cycles==1,"time control")
    for key in halls:expect(halls[key]==75,"15 counters")
    expect(halls.size()==4,"both floors, both buildings")
    for pair in [["seats",352],["caps",352],["lattice",28],["pan_rim",150],["feet",300],["lids",300],["rails",120],["clips",600],["shield",240],["bowls",324]]:
        expect(counts.get(pair[0],0)==pair[1],pair[0])
    print("DiningFinish ",counts," checks=",checks," errors=",errors)
    quit(errors)

func stack_rise(h):
    return round(h/.026)*.026




