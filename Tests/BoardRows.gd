extends SceneTree
const Layout=preload("res://study_layout.gd")
const Board=preload("res://teaching_board.gd")
var errors:=0
var checks:=0

func ck(test:bool,what:String):
    checks+=1
    if not test:
        errors+=1
        print("FAIL ",what)

func width(mesh:Mesh,key:String)->Vector2:
    var lo:=Vector2(INF,INF)
    var hi:=-lo
    for i in mesh.get_surface_count():
        if mesh.surface_get_material(i).resource_name!=key:continue
        var data=mesh.surface_get_arrays(i)
        for j in data[Mesh.ARRAY_INDEX]:
            var p:Vector3=data[Mesh.ARRAY_VERTEX][j]
            if p.x> -5.98 or p.y<1. or p.y>2.34 or p.z< -.1 or p.z>4.1:continue
            # Clock rim and backplate share DarkBrick. Only the backplate
            # has corners embedded at x=-6.3635 in the front wall.
            if key=="DarkBrick" and p.x> -6.35:continue
            lo=lo.min(Vector2(p.z,p.y))
            hi=hi.max(Vector2(p.z,p.y))
    return hi-lo

# Check artwork separately. The frame and editable canvas can be correct
# while the printed panels still project onto the surrounding wall.
func check_art():
    var mesh:Mesh=preload("res://class_print.gd").build()
    var points:=0
    for vertex in mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
        if absf(vertex.x+6.161)>.001:continue
        points+=1
        var offset:float=vertex.z-Board.CENTER
        ck(offset>Board.HALF_SCREEN and offset<Board.WIDTH*.5 and absf(vertex.y-Board.HEIGHT)<Board.FRAME_HEIGHT*.5,"printed chalk inside left leaf")
    ck(points==6,"one printed leaf with right grid unobstructed")
    var dial:=AABB()
    var count:=0
    for vertex in mesh.surface_get_arrays(1)[Mesh.ARRAY_VERTEX]:
        if absf(vertex.x+6.171)>.001:continue
        dial=AABB(vertex,Vector3.ZERO) if count==0 else dial.expand(vertex)
        count+=1
    ck(count>0 and dial.get_center().distance_to(Vector3(-6.171,2.512,1.78))<.002 and absf(dial.size.y-.29736)<.002,"clock face aligned with clock and hands")

func _initialize():run.call_deferred()
func run():
    var game=load("res://Tour.tscn").instantiate()
    var p=game.get_node("Visitor")
    p.set_meta("click_to_play",true)
    root.add_child(game)
    p.set_physics_process(false)
    await physics_frame
    var model=p.campus.get_node("Model")
    var editor=p.activities.editor
    var groups=model.find_children("PupilDesks","MultiMeshInstance3D",true,false)
    var rooms=model.find_children("Room_*","MeshInstance3D",true,false)
    ck(rooms.size()==160,"room count")
    check_art()
    var measured={}
    for each in rooms:
        if not measured.has(each.mesh):
            measured[each.mesh]=[width(each.mesh,"DarkBrick"),width(each.mesh,"1b3037"),width(each.mesh,"292d36")]
        var sizes=measured[each.mesh]
        ck(sizes[0].distance_to(Vector2(3.9,1.18))<.001 and sizes[1].distance_to(Vector2(1.904,1.071))<.001 and sizes[2].distance_to(Vector2(1.95,1.138))<.001,"assembled board "+str(each.name))
    print("Front boards ",rooms.size()," distinct room meshes ",measured.size())
    ck(groups.size()==160,"one desk set per classroom")
    for group in groups:
        ck(group.multimesh.instance_count==7*9,"63 desk and stool sets in "+str(group.get_parent().name))
    print("Classrooms ",groups.size()," rows ",Layout.config.rows," columns ",Layout.config.columns)
    for label in ["A_S101","D_N405"]:
        var room=model.get_node("Room_"+label)
        var mesh=room.mesh
        var outer:=width(mesh,"DarkBrick")
        var glass:=width(mesh,"1b3037")
        var frame:=width(mesh,"292d36")
        print(label," overall ",outer," screen ",glass," bezel ",frame)
        ck(absf(frame.x/outer.x-182./365.)<.01,"photographic width")
        ck(absf(glass.x/outer.x-178./365.)<.003,"active display share")
        ck(absf(frame.x/outer.x-.5)<.001,"quarter / half / quarter")
        ck(frame.x-glass.x>.04 and frame.x-glass.x<.05,"slim bezels")
        ck(frame.y>glass.y and frame.y<outer.y and Board.TRAY_Y+.034<Board.HEIGHT-glass.y*.5,"tray clearance")
        ck(Board.GRID_START>Board.CENTER-outer.x*.5 and Board.GRID_START+Board.GRID_WIDTH<Board.CENTER-frame.x*.5,"grid inside leaf")
        # New 382 px front view: splits at x=114,149,221,257, with a slight tilt.
        ck(absf(frame.x/outer.x-72./143.)<.012,"display share of photographed board")
        ck(absf(outer.x/outer.y-365./110.)<.04,"front aspect")
        ck(absf(glass.x/glass.y-16./9.)<.003 and absf(glass.length()/.0254-86.)<.1,"display")
        ck(Board.side(2.)==0 and Board.side(-.55)==0,"no writing on screen or wall")
        for sign_side in [-1,1]:
            editor.begin(p,room,sign_side)
            var panel=editor.surface
            var start=absf(panel.position.z-2.)-panel.mesh.size.x*.5
            var end=start+panel.mesh.size.x
            ck(start>frame.x*.5 and end<outer.x*.5 and panel.mesh.size.y<outer.y,"chalk bounds")
            ck(absf(panel.mesh.size.aspect()-editor.area.size.aspect())<.003,"editor aspect")
            ck(Board.side(panel.position.z)==sign_side,"interactive")
            editor.finish()
        var desks=model.get_node("Fitout_"+label+"/PupilDesks").multimesh
        ck(desks.instance_count==63,"desk total")
        for i in 7:
            for j in 8:
                var gap=Layout.center(i,j).z-Layout.center(i,j+1).z-.68
                if j%3==2:ck(gap>.88 and gap<.96,"through aisle")
                else:ck(gap>=0 and gap<.02,"joined tops")
    print("BoardRows checks=",checks," errors=",errors)
    quit(errors)
