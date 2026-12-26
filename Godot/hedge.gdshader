shader_type spatial;
render_mode cull_disabled, diffuse_burley;
uniform sampler2D spray : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D ground : filter_nearest, repeat_disable;
uniform vec4 season=vec4(0.,1.,0.,0.);
uniform float snow_cover;
uniform float rain;
uniform float detail_range=34.;
uniform bool fine;
varying vec3 tint;
varying float cutoff;
varying float frost;
varying float tip;

void vertex(){
    vec3 root=MODEL_MATRIX[3].xyz;
    float metres=distance(root,MAIN_CAM_INV_VIEW_MATRIX[3].xyz);
    float far_mix=smoothstep(detail_range*.65,detail_range,metres);
    tip=smoothstep(.06,1.,VERTEX.y);
    vec4 seed=INSTANCE_CUSTOM;
    float variation=.7*seed.z+.3*sin(dot(root.xz,vec2(.53,.27)));
    tint=mix(vec3(.59,.73,.76),vec3(.98,1.02,.82),variation*.7+.27);
    tint*=mix(.42,1.06,tip)*(fine?1.09:.90);
    // Collapse complete cards only, including wind offset. Far tips cannot
    // leave a residual moving line after the transition.
    float growth=fine?1.-far_mix:1.;
    if(far_mix<1.){
        float phase=dot(root.xz,vec2(.37,.19));
        float wave=sin(TIME*1.68+phase)+.43*sin(TIME*3.28+phase*1.68);
        float wind=wave*.021+.008*sin(TIME*4.72+seed.x*TAU+VERTEX.y*4.);
        VERTEX.xz+=vec2(.927,.375)*wind*tip*(1.+rain)*(1.-far_mix);
        VERTEX.y-=rain*.025*tip;
    }
    VERTEX*=growth;
    // A shared, outward-pointing crown normal avoids flat crossed-card lighting.
    NORMAL=normalize(vec3(VERTEX.x,VERTEX.y*.84+.19,VERTEX.z)+NORMAL*.10);
    cutoff=mix(.41,.26,smoothstep(9.,58.,metres));
    frost=0.;
    if(snow_cover>.001){
        vec3 pos=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
        float cover=textureLod(ground,(pos.xz+vec2(560.,464.))/vec2(1024.,512.),0.).r*63.75;
        frost=snow_cover*step(cover,pos.y+.34)*(.76+.24*seed.w);
    }
}
void fragment(){
    vec4 tex=texture(spray,UV);
    ALPHA=tex.a;
    ALPHA_SCISSOR_THRESHOLD=cutoff;
    float value=dot(tex.rgb,vec3(.24,.65,.11));
    vec3 leaf=tex.rgb*mix(vec3(.91,.87,.95),vec3(1.18,1.09,.79),season.x*tip);
    leaf=mix(leaf,value*vec3(1.65,1.06,.31),season.z*(.3+.27*tip));
    leaf=mix(leaf,value*vec3(.73,.94,.61),season.w*.48);
    float dust=smoothstep(.21,.68,frost*(tip+.29*value));
    leaf*=tint*(1.-.21*rain);
    ALBEDO=mix(leaf,vec3(.69,.76,.84)*(.84+.3*value),dust);
    BACKLIGHT=leaf*vec3(.45,.51,.26)*(1.-dust);
    ROUGHNESS=mix(.76-.34*rain,.87,dust);
    SPECULAR=mix(.20+.13*rain,.18,dust);
}
