shader_type spatial;
render_mode cull_disabled,depth_draw_never,shadows_disabled,specular_disabled;
varying float glint;
varying float strength;
void vertex(){
    float a=INSTANCE_CUSTOM.x;
    float radius=INSTANCE_CUSTOM.y;
    float h=INSTANCE_CUSTOM.z;
    float t=fract(TIME*sqrt(9.81/(8.*h))+INSTANCE_CUSTOM.w);
    float salt=fract(sin(float(INSTANCE_ID)*14.391)*7354.01);
    float variation=fract(salt*51.73)-.5;
    bool outer=radius>1.;
    vec2 dir=vec2(cos(a),sin(a));
    float travel=(outer?-2.35:.64)+variation*(outer?.38:1.);
    float spray=(salt-.5)*(outer?.22:.95)*t;
    vec2 p=dir*(radius+travel*t)+vec2(-dir.y,dir.x)*spray;
    vec3 center=vec3(p.x,.142*(1.-t)+4.*h*t*(1.-t)*(1.+variation*(outer?.024:.09)),p.y);
    vec3 tangent=normalize(vec3(dir.x*travel,4.*h*(1.-2.*t)-.142,dir.y*travel));
    vec3 eye=normalize(CAMERA_POSITION_WORLD-MODEL_MATRIX[3].xyz-center);
    vec3 across=normalize(cross(eye,tangent)+vec3(.0001));
    float width=mix(.032,.068,t)*(.76+.59*salt);
    VERTEX=center+across*VERTEX.x*width+tangent*VERTEX.y*mix(outer?.195:.25,.093,t);
    glint=.49+.67*salt;
    strength=(.58-.33*t)*(1.-smoothstep(108.,140.,distance(CAMERA_POSITION_WORLD,MODEL_MATRIX[3].xyz)));
    NORMAL=eye;
}
void fragment(){
    float shape=1.-smoothstep(.18,1.,length(2.*UV-1.));
    ALBEDO=vec3(.76,.89,.97)*glint;
    EMISSION=vec3(.038,.051,.064)*glint;
    ALPHA=shape*strength;
}
