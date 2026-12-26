extends "res://visit.gd"
# Camera and collision fixtures live only in the test project.
var last := 1

var positions := [
    [Vector3(-96,106,-77), -1.64, -1.52, "教学楼俯视"],
    [Vector3(-5.3,0.13,20), -0.149, -0.059, "正门"],
    [Vector3(4,0.13,-66), 0.029, 0.079, "中心广场"],
    [Vector3(-84.14,0.13,-57.67), PI, -0.124, "A 楼 · 一层走廊"],
    # A_S101 rear aisle, centred on the board behind the seventh row.
    [Vector3(-74.60,0.13,-50), PI/2, -0.07, "A 楼 · 教室"],
    [Vector3(-106,0.16,-236), -PI/2, -0.158, "荷塘 · 折桥"],
    [Vector3(-319,0.16,-199), -2.71, 0.055, "看台与文体馆"],
    [Vector3(314,0.15,-90), 0.18, 0.008, "东操场"],
    [Vector3(-139.42,4.13,-63.03), PI/2, -0.21, "A 楼 · 二层楼梯平台　靠走廊上楼，靠外墙下楼",82.0],
    [Vector3(-62.5,739,18), 0.0, -1.276, "校园鸟瞰", 42.4],
    [Vector3(18.34,2.86,15.51), 0.531800, 0.043267, "校门 · 格栅与校牌", 44.096],
    [Vector3(-8.32,0.46,-7.98), -0.699432, -0.041215, "入口 · 景石", 53.702],
    [Vector3(11,1.01,-148), 0.386876, 0.304420, "主楼 · 电子屏", 47.520],
    [Vector3(6.1,3.89,-105), 0.595656, -0.376617, "中心广场 · 石书", 29.839],
    [Vector3(-63.7,4.01,-55.12), -2.806788, -0.466531, "A 楼 · 楼梯间", 58.716],
    [Vector3(-57.55,0.14,-55), -2.114766, -0.058587, "A 楼 · 电话角", 53.702],
    [Vector3(0,16.19,-0.16), 0.0, -0.39, "中轴航拍 · 校门至主楼", 60.0],
    [Vector3(-86.12,0.11,-58.77), -1.74127, -0.0043, "A 楼 · 窗廊", 56.10],
    [Vector3(0,4.14,-185), PI, -0.12, "主楼二层"],
    [Vector3(-43,4.14,-223), 0.0, -0.12, "西连廊"],
    [Vector3(43,4.14,-223), 0.0, -0.12, "东连廊"],
    [Vector3(0,204,-137), 0.0, -1.06, "二楼连廊与餐厅", 63.0],
    [Vector3(33.25,4.14,-174.15), 0.0, -0.14, "主楼正面东侧平台"],
    [Vector3(76.36,4.12,-58.16), -PI/2+.019, -.068, "B 楼 · 二层窗廊",58.0],
    [Vector3(-168,64,-271),-1.908,-.325,"餐厅 · 荷塘 · 主楼",51.0],
    [Vector3(-127,40,-292),-2.81,-.39,"餐厅侧外廊",48.0],
    [Vector3(-209,.12,-70),1.69,.074,"西操场 · 文体馆",63.0],
    [Vector3(-160,12.39,-26),PI/2,-.078,"文体馆 · 树阵步道",44.0],
    [Vector3(-216,.12,-26),PI/2,.126,"文体馆 · 正门",49.0],
    [Vector3(-86,5.19,-78.5),PI/2,-.061,"教学楼 · 内院与柱架",50.0],
    [Vector3(-135.5,.12,-86.58),PI/2,-.04,"内院 · 中间桥洞通往操场",67.0],
    [Vector3(-69,4.12,-117),0.0,-.045,"A 楼至 C 楼 · 出口上方连廊",66.0],
    [Vector3(-115.15,4.12,-61.96),-PI/2+.094,-.07,"二楼 · 敞开外廊",67.0],
    [Vector3(-106,.12,-61.42),0.0,-.048,"一楼 · 外廊中段",70.0],
    [Vector3(-141,.12,-256.92),-1.69,.038,"清水园 · 题名石",65.0],
    [Vector3(-94,72,-247),PI/2,-1.553,"清水园 · 折桥俯视",64.0],
    [Vector3(-117,.12,-78.5),-PI/2,.121,"内院 · 横楼外廊",58.0],
    [Vector3(-93,.12,-222.12),.132,-.029,"西餐厅 · 一楼外廊看荷塘",40.0],
    [Vector3(-27.9,.12,-276),-.617,.359,"会议厅 · 主楼背面",62.0],
    [Vector3(-136.25,.12,-62.15),0,.03,"一楼楼梯间 · 会议室入口",69.0],
    [Vector3(-466,.14,-218),0.,-.24,"西侧水池 · 游泳"],
    [Vector3(-97,.14,-244),-1.28,-.25,"荷塘 · 游泳"],
    [Vector3(-48.75,.14,-176),0.,-.24,"主楼水渠 · 游泳"]
]

func go(i: int) -> void:
    clear_swim()
    notice=""
    if i>=40:third_person=true
    cancel_action()
    fall_time=0.
    shoes.stop()
    jet=false
    last_space=-1000
    clear_boost()
    last = i
    var here: Array = positions[i]
    global_position = here[0]
    rotation.y = here[1]
    eye.rotation.x = here[2]
    if i in [8,23,26,28,30,31,32,33,34,36,37,38,39]:
        third_person=false
    fly = i in [24,25,27,29,35] or i==0 or (i>=9 and i<=17) or i==21
    eye.fov = here[4] if here.size()>4 else (56.0 if i==4 else 72.0)
    velocity = Vector3.ZERO
    avatar.reset_face(rotation.y if i==1 else rotation.y+PI)
    follow_length=orbit_distance
    if not fly and third_person and i!=1:
        eye.rotation.x=-0.16
    eye.position=Vector3(0,1.61,0)
    avatar.visible=not fly
    avatar.show_body(third_person)
    contact.visible=not fly and immersion<.1
    campus.set_player_room(global_position,fly)
    if third_person and not fly:
        eye.fov=63.0
        eye.position=Vector3(0,1.34,0)+eye.basis.z*follow_length
    marker.text = str(here[3])
    display_time = 2.2
    near_door = null


# Substitute the test visitor before any nodes are constructed.
static func create(fixture):
    var scene:PackedScene=load("res://Tour.tscn").duplicate()
    var data:=scene._bundled
    var idx:int=data.variants.find(load("res://visit.gd"))
    assert(idx>=0)
    data.variants[idx]=fixture
    scene._bundled=data
    return scene.instantiate()
