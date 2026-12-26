shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled;
uniform float strength;
varying float fade;
void vertex(){
    float d=distance(CAMERA_POSITION_WORLD,MODEL_MATRIX[3].xyz);
    fade=1.-smoothstep(95.,235.,d);
    MODELVIEW_MATRIX=VIEW_MATRIX*mat4(INV_VIEW_MATRIX[0],INV_VIEW_MATRIX[1],INV_VIEW_MATRIX[2],MODEL_MATRIX[3]);
    VERTEX.xy*=2.9+.011*d;
}
void fragment(){
    vec2 p=(UV-.5)*2.;
    float halo=pow(max(0.,1.-length(p)),4.);
    float core=1.-smoothstep(.73,1.,length(p*vec2(5.2,23.)));
    ALBEDO=vec3(1.,.61,.26)*(.64*halo+5.6*core);
    ALPHA=fade*strength;
}
