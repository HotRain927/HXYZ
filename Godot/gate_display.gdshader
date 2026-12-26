shader_type spatial;
render_mode cull_back;
// Unlit LED cabinets have tinted charcoal masks and a faint cover reflection.
// Fade out the individual dots before they become smaller than a screen pixel.
void fragment() {
    vec2 cells=UV*vec2(512.0,288.0);
    vec2 fw=fwidth(cells);
    float detail=1.0-smoothstep(0.22,0.66,max(fw.x,fw.y));
    float dot_mask=1.0-smoothstep(0.25,0.46,length(fract(cells)-0.5));
    float angle=1.0-clamp(dot(NORMAL,VIEW),0.0,1.0);
    ALBEDO=vec3(0.205,0.197,0.188)*(1.0+detail*0.15*(dot_mask-0.4));
    ROUGHNESS=0.39;
    SPECULAR=0.19+0.12*angle*angle;
}

