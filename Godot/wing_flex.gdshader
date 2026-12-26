shader_type spatial;
uniform float phase;
uniform float flex;
void vertex(){
    // The root stays fixed. Bend only the outer vane, a little later
    // than its shaft, and carry the normal along the displaced surface.
    float t=UV.x;
    float lag=phase-1.42-UV.y*.69-t*.74;
    float amount=flex*(.158-.049*UV.y);
    float dy=amount*t*t*sin(lag);
    float dz=.45*amount*t*t*cos(lag);
    NORMAL.x-=dot(NORMAL.yz,vec2(3.*dy-.74*t*dz/.45,3.*dz+.74*t*dy*.45));
    NORMAL=normalize(NORMAL);
    VERTEX.yz+=VERTEX.x*vec2(dy,dz);
}
void fragment(){
    ALBEDO=COLOR.rgb;
    ROUGHNESS=.76;
    SPECULAR=.32;
}
