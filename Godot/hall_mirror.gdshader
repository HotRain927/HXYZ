shader_type spatial;
render_mode unshaded, fog_disabled, shadows_disabled;
uniform sampler2D reflection:source_color,filter_linear,repeat_disable;
uniform sampler2D film:repeat_enable,filter_linear_mipmap;
void fragment(){
    // Exposed 2.64 x 2.04 m. The silver remains clean behind the cover glass.
    vec2 m=UV*vec2(2.64,2.04);
    vec2 edge=min(m,vec2(2.64,2.04)-m);
    float d=min(edge.x,edge.y);
    float aa=clamp(fwidth(d),.0003,.006);
    float bevel=1.-smoothstep(.003-aa,.003+aa,d);
    vec4 marks=texture(film,m/vec2(.61,.46));
    float rim=1.-smoothstep(.012,.104,d+.024*(marks.r-.5));
    float wipe=rim*(marks.a-.5);
    float glancing=pow(1.-clamp(abs(dot(NORMAL,VIEW)),0.,1.),5.);
    vec2 p=vec2(1.-UV.x,UV.y);
    vec2 step_uv=1./vec2(textureSize(reflection,0));
    vec3 reflected=texture(reflection,p).rgb;
    if(rim>.001){
        vec3 blur=.5*(texture(reflection,p+step_uv).rgb+texture(reflection,p-step_uv).rgb);
        reflected=mix(reflected,blur,rim*(.13+.15*marks.a));
    }
    vec3 silver=mix(vec3(.82,.86,.86),vec3(.98),glancing);
    ALBEDO=reflected*silver*(1.-.036*wipe-.012*rim)+vec3(.002+.074*bevel);
}
