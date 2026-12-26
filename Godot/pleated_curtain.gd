extends RefCounted

const STEPS:=32
const ROWS:=[.75,.815,1.13,1.46,1.80,2.12,2.46,2.80,3.10,3.34,3.417]
const CENTRES:=[-6.02,-2.61,2.61,6.02]

static func point(x:float,u:float,y:float)->Vector3:
    var drop:float=(ROWS[-1]-y)/(ROWS[-1]-ROWS[0])
    var phase:=TAU*4.*u+drop*.43*sin(u*TAU+x)
    var width:=.436+drop*.098
    return Vector3(x+(u-.5)*width+drop*.009*sin(y*2.7+x),
        y+drop*drop*(.008*cos(phase)+.006*sin(TAU*u+x)),
        7.604+(.046+.011*drop)*cos(phase)+.008*sin(phase*2.))

static func dress(original:ArrayMesh)->ArrayMesh:
    # Replace only the old curtain boxes. Keep the window glazing, wall
    # surfaces and collision model shared between all rooms.
    var out:ArrayMesh=original.duplicate()
    out.shadow_mesh=null
    for slot in range(out.get_surface_count()-1,-1,-1):
        var fabric:=out.surface_get_material(slot)
        if fabric.resource_name not in ["b1ab9f","d7cfc2"]:continue
        var hem:=fabric.resource_name=="d7cfc2"
        var vertices:=PackedVector3Array()
        var normals:=PackedVector3Array()
        var indices:=PackedInt32Array()
        var distant:=PackedInt32Array()
        for centre in CENTRES:
            for r in ROWS.size():
                if hem and r>1 and r<ROWS.size()-2:continue
                if not hem and (r==0 or r==ROWS.size()-1):continue
                var first:=vertices.size()
                var y:float=ROWS[r]
                for j in STEPS+1:
                    var u:=float(j)/STEPS
                    vertices.append(point(centre,u,y))
                    var across:=point(centre,u+.001,y)-point(centre,u-.001,y)
                    var down:=point(centre,u,y-.001)-point(centre,u,y+.001)
                    normals.append(across.cross(down).normalized())
                if hem and r!=0 and r!=ROWS.size()-2:continue
                if not hem and r==ROWS.size()-2:continue
                for step in [1,4]:
                    var dst:=indices if step==1 else distant
                    for j in range(0,STEPS,step):
                        var a:=first+j
                        var b:=a+STEPS+1
                        dst.append_array(PackedInt32Array([a,a+step,b,a+step,b+step,b]))
        var arrays:=[]
        arrays.resize(Mesh.ARRAY_MAX)
        arrays[Mesh.ARRAY_VERTEX]=vertices
        arrays[Mesh.ARRAY_NORMAL]=normals
        arrays[Mesh.ARRAY_INDEX]=indices
        out.surface_remove(slot)
        out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays,[],{.014:distant})
        out.surface_set_material(out.get_surface_count()-1,fabric)
    return out
