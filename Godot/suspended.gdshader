shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
uniform float clarity;
varying float visibility;

void vertex(){
    vec3 seed=INSTANCE_CUSTOM.xyz;
    vec2 flow=vec2(sin(TIME*.33+seed.x*27.),cos(TIME*.57+seed.y*35.))*.12;
    vec2 relative=mod(seed.xz*14.+flow-CAMERA_POSITION_WORLD.xz+7.,14.)-7.;
    float level=mod(seed.y*3.5+TIME*(.018+.05*seed.z),3.5)-3.54;
    vec3 pos=vec3(relative.x,level-CAMERA_POSITION_WORLD.y,relative.y);
    float d=length(pos);
    visibility=smoothstep(.32,1.3,d)*(1.-smoothstep(2.,6.95,d))*smoothstep(.04,.33,-level);
    float scale=(.005+.013*INSTANCE_CUSTOM.w)*(.75+.15*d);
    vec4 local=VIEW_MATRIX*vec4(CAMERA_POSITION_WORLD+pos,1.);
    local.xy+=VERTEX.xy*scale;
    POSITION=PROJECTION_MATRIX*local;
}
void fragment(){
    float lum=1.-smoothstep(.0,.48,distance(UV,vec2(.5)));
    ALBEDO=vec3(.72,.94,.80);
    ALPHA=lum*visibility*.36*clarity;
}
