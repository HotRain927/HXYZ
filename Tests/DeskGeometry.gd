extends SceneTree
# Inspect the final packed triangles, including the side profiles and apertures.
var errors=0
var faces:PackedVector3Array
func _initialize():
    run.call_deferred()

func cast(a:Vector3,b:Vector3)->float:
    var dist=INF
    for i in range(0,faces.size(),3):
        var hit=Geometry3D.segment_intersects_triangle(a,b,faces[i],faces[i+1],faces[i+2])
        if hit!=null:dist=minf(dist,a.distance_to(hit))
    return dist

func check(ok:bool,label:String):
    if not ok:
        print("FAIL ",label)
        errors+=1

func run():
    var mesh=preload("res://Baked/PupilDesk.res")
    faces=mesh.get_faces()
    var heights=[]
    var depths=[]
    for y in [.670,.501]:
        var center=Vector3(.016,y,.073)
        var h=cast(center,center+Vector3.UP*.14)+cast(center,center+Vector3.DOWN*.14)
        var back=cast(center,center+Vector3.LEFT*.3)-center.x
        var front=.27-cast(Vector3(.27,y,.307),Vector3(.0,y,.307))
        heights.append(h)
        depths.append(back+front)
    print("Openings m ",heights," usable depths m ",depths)
    check(absf(heights[0]-heights[1])<.001 and absf(heights[0]-.156)<.001,"equal clear height")
    check(absf(depths[0]-.394)<.002 and absf(depths[1]-.288)<.002,"setback")
    for k in [-1,1]:
        var start=Vector3(.005,.102,k*.36)
        check(cast(start,start-Vector3(0,0,k*.14))<.10,"solid desk pedestal")
        start=Vector3(.458,.102,k*.231)
        check(is_inf(cast(start,start-Vector3(0,0,k*.18))),"stool opening")
        for delta in [-.065,.065]:
            var tube=start+Vector3.RIGHT*delta
            check(cast(tube,tube-Vector3(0,0,k*.18))<.12,"stool post")
            var rail=Vector3(.458+delta,.146,.012)
            check(absf(cast(rail+Vector3.UP*.045,rail-Vector3.UP*.045)-.0245)<.001,"stool ties")
    print("Desk triangles=",faces.size()/3," errors=",errors)
    quit(errors)
