extends RefCounted

# One projector per actual contact. The pool stays empty outside winter.
const MAX_PRINTS := 96
const RANGE_M := [12.,18.,24.,32.]
const PAD := [preload("res://Baked/SnowPadL.png"),preload("res://Baked/SnowPadR.png")]
const SLOPE := [preload("res://Baked/SnowSlopeL.png"),preload("res://Baked/SnowSlopeR.png")]
var reach := 24.
var marks:Array[Decal] = []
var buried := PackedFloat32Array()
var pressure := PackedFloat32Array()
var cursor := 0
var active := 0

func quality(level:int):
    reach=RANGE_M[level]
    for mark in marks:
        mark.distance_fade_begin=reach*.75
        mark.distance_fade_length=reach*.25

func stamp(w,at:Vector3,forward:Vector3,side:float,force:float)->bool:
    if w.seasons.snow<=.16 or not w.exposed(at) or w.surface_at(at)=="water":return false
    # The skeleton marker is the ankle. Project midway between it and the toes.
    var center:=at+forward*.098+forward.cross(Vector3.UP)*(-side*.055)
    var query:=PhysicsRayQueryParameters3D.create(center+Vector3.UP*.20,center-Vector3.UP*.24)
    query.exclude=[w.player.get_rid()]
    var hit:Dictionary=w.player.get_world_3d().direct_space_state.intersect_ray(query)
    if hit.is_empty() or hit.normal.y<.8:return false
    var pos:Vector3=hit.position
    if not w.exposed(pos) or w.surface_at(pos)=="water":return false
    if cursor==marks.size():
        var node:=Decal.new()
        node.size=Vector3(.288,.19,.384)
        node.cull_mask=1
        node.normal_fade=.8
        node.distance_fade_enabled=true
        node.distance_fade_begin=reach*.75
        node.distance_fade_length=reach*.25
        w.add_child(node)
        marks.append(node)
        buried.append(1.)
        pressure.append(0.)
    var mark:=marks[cursor]
    var idx:=0 if side>0. else 1
    mark.texture_albedo=PAD[idx]
    mark.texture_normal=SLOPE[idx]
    mark.global_transform=Transform3D(Basis.looking_at(forward.slide(hit.normal),hit.normal),pos)
    if buried[cursor]>=1.:active+=1
    buried[cursor]=0.
    pressure[cursor]=clampf(.78+.21*force,.78,1.)
    show_mark(cursor,w.player.eye.global_position,w.seasons.snow)
    cursor=(cursor+1)%MAX_PRINTS
    return true

func show_mark(i:int,eye:Vector3,snow:float):
    var mark:=marks[i]
    mark.visible=eye.distance_squared_to(mark.global_position)<reach*reach
    if mark.visible:
        mark.modulate.a=pressure[i]*smoothstep(.16,.47,snow)*(1.-smoothstep(.12,1.,buried[i]))

func advance(dt:float,eye:Vector3,snow:float,flakes:float):
    if active==0:return
    var fill:=dt*(1./90.+flakes*.078)
    for i in marks.size():
        if buried[i]>=1.:continue
        buried[i]+=fill
        if snow<=.16 or buried[i]>=1.:
            marks[i].visible=false
            buried[i]=1.
            active-=1
        else:
            show_mark(i,eye,snow)

