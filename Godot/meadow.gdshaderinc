uniform vec4 season=vec4(0.,1.,0.,0.);
uniform float snow_cover;
vec3 seasonal_grass(vec3 leaf){
    float value=dot(leaf,vec3(.24,.66,.10));
    vec3 spring=leaf*vec3(1.12,1.16,.88);
    vec3 fall=mix(leaf,value*vec3(1.45,1.04,.39),.76);
    vec3 dry=value*vec3(1.32,1.15,.77);
    return season.x*spring+season.y*leaf+season.z*fall+season.w*dry;
}
// Shared by instanced tufts and the underlying grass surface.
// Alpha 1..255 is the baked growth field. G is clearance from the edge.
vec2 meadow_patch(vec4 terrain_value){
    float growth=clamp((terrain_value.a*255.-1.)/254.,0.,1.);
    float straw=1.-smoothstep(.08,.63,growth+.08*terrain_value.g);
    return vec2(growth,straw);
}
