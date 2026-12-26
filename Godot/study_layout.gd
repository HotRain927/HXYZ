extends RefCounted
# One room-local grid shared by rendering, physics and interactions.
static var config:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://desk_layout.json"))

static func center(row:int,col:int)->Vector3:
    return Vector3(config.row0+row*config.pitch,0,config.columns[col])

static func seat(row:int,col:int)->Vector3:
    return center(row,col)+Vector3(config.seat/config.scale,.464,0.)

static func crate(row:int,col:int)->Vector3:
    return center(row,col)+Vector3(0,.135,.51 if col==0 else -.51)

# A continuous row of side-by-side desks has no passage between the tops.
# Each pair of aisles serves all three positions, including the middle stool.
static func outer(col:int)->bool:
    return col==0 or col==config.columns.size()-1

static func collisions(model:Node3D,shapes:Array)->Array:
    var rebuilt=shapes.filter(func(a):return not (is_equal_approx(a[3],.833) and is_equal_approx(a[4],.8) and is_equal_approx(a[5],.827)))
    var initial:int=rebuilt.size()
    var room_count=0
    var count:int=config.columns.size()
    assert(count%3==0)
    for host in model.get_children():
        if not String(host.name).begins_with("Fitout_"):continue
        room_count+=1
        for i in int(config.rows):
            for j in range(0,count,3):
                var first:=center(i,j)
                var last:=center(i,j+2)
                var at:Vector3=host.transform*((first+last)*.5+Vector3(.193/config.scale,.39,0.))
                rebuilt.append([at.x,at.y,at.z,.847,.78,first.z-last.z+.678,0.,0.])
            if i%2==0:
                for j in [0,count-1]:
                    var bin_pos:Vector3=host.transform*crate(i,j)
                    rebuilt.append([bin_pos.x,bin_pos.y,bin_pos.z,.375,.27,.242,0.,0.])
    var per_room:=int(config.rows)*int(count/3)+2*ceili(config.rows*.5)
    assert(room_count==160 and rebuilt.size()==initial+room_count*per_room)
    return rebuilt
