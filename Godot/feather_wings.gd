extends Node3D
# A pair of folding fans. Coordinates are in the unposed skeleton's +Z forward space.
const ROOT := Vector3(.125,1.096,-.225)
const SAMPLES := 28
const AROUND := 14
var spread := 0.0
var beat := 0.0
var roots: Array[Node3D] = []
var fans: Array[Array] = []
var ivory := ShaderMaterial.new()

func _ready() -> void:
    ivory.shader=preload("res://wing_flex.gdshader")
    # Each pair shares one lofted mesh. Points describe the scalloped trailing edge.
    var tips: Array[Vector2] = [
        Vector2(1.03,.55),Vector2(1.01,.40),Vector2(.955,.252),
        Vector2(.87,.105),Vector2(.769,-.023),Vector2(.647,-.124),
        Vector2(.525,-.205),Vector2(.408,-.263),Vector2(.301,-.282)]
    for side in [-1,1]:
        var mount:=Node3D.new()
        mount.name="Left" if side>0 else "Right"
        add_child(mount)
        roots.append(mount)
        fans.append([])
    for j in tips.size():
        var u:=j/8.0
        var origin:=Vector2(.23-.158*u,.19-.233*u)
        pair(origin,tips[j]*Vector2(1.075,.95),.091-.028*u,.043-.009*u,-.025*u,-.062+.067*u,u)
    # Overlapping short coverts lift away from both faces of the primaries.
    for face in [-1,1]:
        for j in range(7):
            var u:=j/6.0
            var origin:=Vector2(.08-.05*u,.092-.15*u)
            var tip:=Vector2(.632-.426*pow(u,1.45),.307-.50*u)
            pair(origin,tip,.083-.028*u,.046,face*.049,-.025+.05*u,u)
    pair(Vector2(-.059,-.043),Vector2(.56,.304),.126,.081,.0,.037,.15)
    reset()

func pair(start:Vector2,tip:Vector2,r:float,d:float,z:float,curve:float,order:float) -> void:
    var axis:=tip-start
    var length:=axis.length()
    var surface:=SurfaceTool.new()
    surface.begin(Mesh.PRIMITIVE_TRIANGLES)
    surface.set_material(ivory)
    for i in SAMPLES+1:
        var t:=.5-.5*cos(PI*i/SAMPLES)
        var bulge:=pow(maxf(.00001,4*t*(1-t)),.45)*(.78+.39*t)
        var depth:=-.105*pow(start.x+axis.x*t,2)
        for j in AROUND:
            var a:=TAU*j/AROUND
            var v:=r*bulge*cos(a)
            var shade:=smoothstep(.0,.86,t)*.62+.31*absf(sin(a))+.07*cos(a)
            surface.set_color(Color("cbbda8").lerp(Color("fffef6"),clampf(shade,0,1)))
            surface.set_uv(Vector2(t,order))
            surface.add_vertex(Vector3(length*t,v+4*curve*t*(1-t),depth+d*bulge*sin(a)-.09*v))
            if i<SAMPLES:
                var k:=i*AROUND+j
                var m:=i*AROUND+(j+1)%AROUND
                for index in [k,k+AROUND,m,m,k+AROUND,m+AROUND]:
                    surface.add_index(index)
    surface.generate_normals()
    var mesh:=surface.commit()
    for b in 2:
        var feather:=MeshInstance3D.new()
        feather.mesh=mesh
        roots[b].add_child(feather)
        feather.position=Vector3(start.x,start.y,z)
        fans[b].append([feather,axis.angle(),order])

func reset() -> void:
    visible=false
    spread=0.0
    beat=0.0

func animate(dt:float,active:bool,speed:float,chest:Transform3D,spiral:=0.0,hover:=0.0) -> void:
    if not active and spread<=0.0:
        return
    spread=move_toward(spread,1.0 if active else 0.0,dt/(.54 if active else .38))
    if spread<=0:
        reset()
        return
    visible=true
    transform=chest
    var open:=smoothstep(0.0,1.0,spread)
    var cruise:=smoothstep(12.0,32.0,speed)
    beat=fmod(beat+TAU*dt*lerpf(1.32,1.88,cruise),TAU)
    ivory.set_shader_parameter("phase",beat)
    ivory.set_shader_parameter("flex",open*(1.-.68*hover)*(1.-.61*cruise)*(1.-.75*sin(PI*spiral)))
    var flap:=(.26-.12*cruise)*sin(beat-.44)
    for b in 2:
        var side:=1.0 if b==1 else -1.0
        var mount:=roots[b]
        var swivel:=lerpf(1.04,.13+.51*cruise+.11*sin(beat),open)
        var lift:=lerpf(-1.17,-.063+flap,open)+.21*sin(PI*open)
        # Let the leading wing dip first. The outer feathers follow the shoulder.
        var fold:=smoothstep(.03+.013*side,.17,spiral)*(1.0-smoothstep(.56,.94+.022*side,spiral))
        swivel=lerpf(swivel,1.055,fold)
        lift=lerpf(lift,-.43+.12*side,fold)+.19*sin(PI*smoothstep(.65,.991,spiral))
        lift=lerpf(lift,.42+.075*sin(beat),hover)
        var orient:=Basis(Vector3.UP,side*swivel)*Basis(Vector3.BACK,side*lift)
        var size:=maxf(.001,smoothstep(.0,.83,spread))
        var at:=Vector3(ROOT.x*side,ROOT.y,ROOT.z-.045*open)
        mount.transform=Transform3D(orient*Basis.from_scale(Vector3(side,1,1)*size),at)
        for data in fans[b]:
            var order:float=data[2]
            var f:MeshInstance3D=data[0]
            var fan:=smoothstep(.08+order*.24,.88+order*.12,spread)
            fan*=1.0-.31*fold
            var lag:=beat-1.14-order*.51
            var swing:=open*(1.-.62*hover)*(1.-.52*fold)
            f.rotation=Vector3(.093*swing*cos(lag-.4),.077*swing*cos(beat-order*1.14),
                lerpf(.18,data[1],fan)+.08*swing*sin(lag))

