shader_type spatial;
render_mode cull_disabled, diffuse_burley;
uniform vec4 season=vec4(0.,1.,0.,0.);
uniform vec4 tint:source_color;
uniform bool reeds;
uniform bool bloom;
uniform float rain;
uniform float snow_cover;
varying float tip;
void vertex(){
    tip=smoothstep(.035,.48,VERTEX.y);
    if(reeds){
        VERTEX.y*=1.-.36*season.w;
        VERTEX.xz+=vec2(.037,.014)*tip*sin(1.68*TIME+dot(VERTEX.xz,vec2(.37,.19)));
    }else{
        // The petal, centre and flower stem all share one emergence curve.
        float emerging=bloom?season.y+.37*season.x+.18*season.z:1.-season.w;
        VERTEX.y-=.94*(1.-emerging);
    }
}
void fragment(){
    if(!reeds && season.w>.999)discard;
    float value=dot(tint.rgb,vec3(.24,.66,.1));
    vec3 straw=value*vec3(1.36,.97,.43);
    vec3 leaf=mix(tint.rgb,straw,season.z*.72+season.w);
    if(reeds)leaf=mix(leaf,vec3(.62,.72,.81),snow_cover*tip*.8);
    ALBEDO=leaf*(1.-rain*.19);
    ROUGHNESS=.71-.21*rain;
    SPECULAR=.22;
}
