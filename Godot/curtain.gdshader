shader_type spatial;
render_mode cull_disabled,diffuse_burley,specular_schlick_ggx;
uniform sampler2D micro: repeat_enable,filter_linear_mipmap_anisotropic;
uniform vec4 cloth : source_color;
instance uniform vec3 classroom_windows=vec3(0.);
varying vec3 rest;

void vertex(){
    rest=VERTEX;
    // The two inner curtains overlap the middle window's air stream.
    float middle=1.-smoothstep(2.6,5.4,abs(rest.x));
    float air=clamp((rest.x<0.?classroom_windows.x:classroom_windows.z)
                    *.81+middle*classroom_windows.y,0.,1.);
    float seed=dot(MODEL_MATRIX[3].xyz,vec3(.91,1.5,.13));
    float fall=smoothstep(.07,2.70,3.45-rest.y);
    float sway=sin(TIME*1.5707963+seed+rest.x*.43);
    float gust=sin(TIME*2.513274+seed*1.7+rest.y*1.21+rest.x*.64);
    float ripple=sin(TIME*3.14159265+seed+rest.x*8.1-rest.y*1.08);
    VERTEX.x+=fall*(.014*sway+air*(.038*gust+.016*ripple));
    VERTEX.z-=fall*(.016+.011*sway+air*(.097+.052*gust+.021*ripple));
    VERTEX.y+=fall*(.004*ripple+.019*air*(1.+gust));
}

void fragment(){
    float seam=min(abs(rest.y-.809),abs(rest.y-3.346));
    float aa=max(.0006,fwidth(rest.y));
    float thread=(1.-smoothstep(.001,.0021+aa,seam))*min(1.,.0025/aa);
    float weave=texture(micro,rest.xy*vec2(19.,25.)).g-.5;
    float yarn=texture(micro,rest.xy*vec2(3.1,.43)).r-.5;
    float valley=smoothstep(7.575,7.68,rest.z);
    ALBEDO=cloth.rgb*(1.+.29*weave+.088*yarn-.15*thread-.10*valley);
    AO=1.-.18*valley;
    NORMAL=FRONT_FACING?NORMAL:-NORMAL;
    ROUGHNESS=clamp(.86+.11*weave,.70,.96);
    RIM=.18;
    RIM_TINT=.82;
    BACKLIGHT=cloth.rgb*.13;
}
