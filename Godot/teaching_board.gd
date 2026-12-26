extends RefCounted
# In the front photograph x=349,441,623,714 are the outside and split lines.
# Retain the model's 86 inch active glass. The photo shows about 178 px
# of glass inside the 182 px module, with a narrow border on each side.
const CLOCK:=Vector2(1.78,2.512) # room Z, Y
const CLOCK_SCALE:=.59
const CENTER:=2.
const HEIGHT:=1.71
const WIDTH:=3.90
const FRAME_HEIGHT:=1.18
const HALF_SCREEN:=WIDTH*.25
const BEZEL_HEIGHT:=1.138
const TRAY_Y:=HEIGHT-FRAME_HEIGHT*.5
const WRITE_OFFSET:=(HALF_SCREEN+WIDTH*.5-.032)*.5
const WRITE_HEIGHT:=1.112
const WRITE_WIDTH:=WRITE_HEIGHT*520./640.
const GRID_START:=CENTER-WIDTH*.5+.05
const GRID_WIDTH:=WIDTH*.05

static func side(z:float)->int:
    var d:=z-CENTER
    if absf(d)<=HALF_SCREEN or absf(d)>WIDTH*.5:return 0
    return 1 if d>0 else -1

static func fit(room:ArrayMesh):
    # The source mesh also contains the rear blackboard, the corridor cable
    # tray and the wall clock. Transform only the front wall components.
    for i in range(room.get_surface_count()-1,-1,-1):
        var mat:=room.surface_get_material(i)
        var name:=mat.resource_name
        if name=="779288":
            room.surface_remove(i)
            continue
        if name not in ["DarkBrick","254b44","9da4a7","Plaster","Slate","292d36"]:continue
        var data:=room.surface_get_arrays(i)
        var v:PackedVector3Array=data[Mesh.ARRAY_VERTEX]
        var changed:=false
        for j in v.size():
            var p:=v[j]
            if p.x> -5.995:continue
            if p.z> -2.78 and p.z< -2.16 and p.y>2.62 and p.y<3.24 and name in ["DarkBrick","Plaster","Slate"]:
                p.z=CLOCK.x+(p.z+2.47)*CLOCK_SCALE
                p.y=CLOCK.y+(p.y-2.93)*CLOCK_SCALE
            elif p.z>= -1.72 and p.z<=5.72 and p.y>.8 and p.y<2.60:
                match name:
                    "292d36":
                        # Original frame is a rectangular backing behind the glass.
                        p.z=CENTER+signf(p.z-CENTER)*HALF_SCREEN
                        p.y=HEIGHT+signf(p.y-HEIGHT)*BEZEL_HEIGHT*.5
                    "DarkBrick":
                        p.z=CENTER+(p.z-CENTER)*WIDTH/7.29
                        p.y=HEIGHT+(p.y-1.7)*FRAME_HEIGHT/1.76
                    "254b44":
                        p.z=CENTER+(p.z-CENTER)*(WIDTH-.062)/7.13
                        p.y=HEIGHT+(p.y-HEIGHT)*(FRAME_HEIGHT-.048)/1.6
                    "9da4a7":
                        p.z=CENTER+(p.z-CENTER)*(WIDTH+.04)/7.41
                        p.y+=TRAY_Y-.88
                    _:continue
            else:continue
            changed=true
            v[j]=p
        if changed:
            data[Mesh.ARRAY_VERTEX]=v
            room.surface_remove(i)
            room.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,data)
            room.surface_set_material(room.get_surface_count()-1,mat)

static func move_chalk(data:Array,key:String):
    if key not in ["fff4e0","ccecec","efc2cb","3a5262"]:return
    var v:PackedVector3Array=data[Mesh.ARRAY_VERTEX]
    for j in v.size():
        var p:=v[j]
        if p.x> -6. or p.y>1.02:continue
        p.z+=1.33 if p.z<CENTER else -1.25
        p.y+=TRAY_Y-.88
        v[j]=p
    data[Mesh.ARRAY_VERTEX]=v
