extends RefCounted
const ORIGIN=Vector3(-96.,.035,-249.)
const RADIUS=4.4
const OUTER=40
const CORE=12

static func install(campus:Node3D):
    var assembly:=Node3D.new()
    assembly.name="PondFountain"
    assembly.position=ORIGIN
    campus.add_child(assembly)
    var steel:=StandardMaterial3D.new()
    steel.albedo_color=Color("7f837f")
    steel.metallic=.68
    steel.roughness=.32
    var jets:=MultiMesh.new()
    jets.transform_format=MultiMesh.TRANSFORM_3D
    jets.use_custom_data=true
    jets.mesh=QuadMesh.new()
    jets.instance_count=OUTER*80+CORE*180
    var nozzle:=CylinderMesh.new()
    nozzle.radial_segments=8
    nozzle.top_radius=.034
    nozzle.bottom_radius=.049
    nozzle.height=.17
    nozzle.material=steel
    var bases:=MultiMesh.new()
    bases.transform_format=MultiMesh.TRANSFORM_3D
    bases.mesh=nozzle
    bases.instance_count=OUTER+CORE
    var rng:=RandomNumberGenerator.new()
    rng.seed=7391
    var id:=0
    for i in OUTER+CORE:
        var outer:=i<OUTER
        var angle:=TAU*i/OUTER if outer else TAU*(i-OUTER)/CORE
        var radius:=RADIUS if outer else .29
        var pos:=Vector3(cos(angle)*radius,.064,sin(angle)*radius)
        bases.set_instance_transform(i,Transform3D(Basis.IDENTITY,pos))
        var amount:=80 if outer else 180
        var height:=rng.randf_range(1.72,1.92) if outer else rng.randf_range(4.2,5.1)
        for j in amount:
            jets.set_instance_transform(id,Transform3D.IDENTITY)
            jets.set_instance_custom_data(id,Color(angle,radius,height,(j+rng.randf())/amount))
            id+=1
    for batch in [bases,jets]:
        var part:=MultiMeshInstance3D.new()
        part.multimesh=batch
        part.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        if batch==jets:
            var spray:=ShaderMaterial.new()
            spray.shader=preload("res://spray.gdshader")
            # Water samples the screen and is drawn in the transparent pass.
            # Sort the entire jet batch after it, including from high angles.
            spray.render_priority=10
            part.material_override=spray
            part.custom_aabb=AABB(Vector3(-6,-1,-6),Vector3(12,8,12))
        part.visibility_range_end=143. if batch==jets else 57.
        part.visibility_range_end_margin=6.
        assembly.add_child(part)

