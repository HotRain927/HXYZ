shader_type spatial;
render_mode cull_disabled, diffuse_burley;
uniform sampler2D foliage : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform vec4 season=vec4(0.,1.,0.,0.);
uniform float snow_cover;
uniform float rain;
varying vec3 phenology;
uniform float wind_range=58.;
varying vec3 light_tint;
varying float leaf_cutoff;

void vertex(){
    vec3 pos=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
    vec3 crown=VERTEX-vec3(0.,4.1,0.);
    float height=smoothstep(.18,6.5,pos.y);
    phenology=vec3(0.);
    float sway=1.;
    float phase_offset=0.;
    float rim=smoothstep(.6,2.45,length(crown.xz));
    light_tint=vec3(.55+.38*height+.12*rim);
    // Keep hedge vertices in their original world-space beds. For instanced
    // trees the translation is the same for every leaf and every shadow pass.
    if(length(crown.xz)<4.5 && VERTEX.y>1.25){
        vec3 v=fract(MODEL_MATRIX[3].xzx*vec3(.1031,.11369,.13787));
        v+=dot(v,v.yzx+19.19);
        vec3 seed=fract((v.xxy+v.yzz)*v.zyx)-.5;
        float lobe=sin(dot(crown,vec3(1.86,1.47,-1.32))+seed.z*6.);
        float top=smoothstep(3.,7.4,VERTEX.y);
        // Shape broad and upright crowns differently. Keep the inner
        // branch attachments fixed; the silhouette persists in the distance.
        float habit=seed.x-seed.z;
        phenology=vec3(.5+seed.z,.5+.23*lobe+.27*top,.5+seed.x);
        float shoulder=1.-smoothstep(.55,3.4,abs(crown.y));
        vec2 spread=vec2(.12*habit*shoulder-.085*habit*top);
        VERTEX.xz*=1.+(.21*seed.xy+.071*lobe+spread)*rim;
        VERTEX.y-=habit*.33*top;
        sway=.86+.36*seed.y;
        phase_offset=seed.x*2.6;
        VERTEX.xz+=seed.yz*.65*top;
        VERTEX.y+=top*seed.z*1.14+.14*lobe*rim;
        vec3 outward=normalize(crown+vec3(0.,.22,0.));
        float lower=smoothstep(-2.4,.94,crown.y);
        light_tint*=mix(vec3(.77,.84,.83),vec3(1.07,1.04,.97),lower);
        NORMAL=normalize(mix(NORMAL,outward*sign(dot(NORMAL,outward)),.56));
        light_tint*=vec3(1.+.56*seed.x,1.+.24*seed.y,1.-.28*seed.x)*(.94+.12*top+.07*lobe);
    }
    float metres=distance(pos,MAIN_CAM_INV_VIEW_MATRIX[3].xyz);
    leaf_cutoff=.39-.052*smoothstep(15.,66.,metres);
    float distant=smoothstep(wind_range*.48,wind_range,metres);
    if(distant<1.){
        float phase=dot(pos.xz,vec2(.37,.19))+phase_offset;
        float gust=sin(1.68*TIME+phase)+.38*sin(3.28*TIME+phase*1.68);
        float weight=height*(.012+.027*UV.y)+.006;
        float flutter=sin(TIME*5.7+UV.x*3.1+phase*2.84)*.009*UV.y;
        float motion=(gust*weight*sway+flutter*(1.-distant))*(1.+rain)*(1.-distant);
        vec3 offset=vec3(.927*motion,-rain*weight*.39*(1.-distant),.375*motion);
        VERTEX+=inverse(mat3(MODEL_MATRIX))*offset;
    }
}
void fragment(){
    vec4 c=texture(foliage,UV);
    ALPHA=c.a;
    // Mip coverage follows physical distance, independently of wind quality.
    float tree=step(.01,phenology.y);
    float bare=tree*season.w;
    ALPHA_SCISSOR_THRESHOLD=leaf_cutoff+bare*(.28+.29*phenology.x);
    vec3 pigment=mix(c.rgb,vec3(dot(c.rgb,vec3(.23,.67,.10))),.11);
    float value=dot(pigment,vec3(.25,.64,.11));
    float flush=smoothstep(.69,.92,phenology.x)*smoothstep(.41,.89,phenology.y);
    vec3 young=mix(pigment*vec3(1.19,1.24,.77),value*vec3(3.,1.56,1.73),flush);
    vec3 bronze=mix(vec3(2.45,1.19,.19),vec3(2.06,.36,.11),smoothstep(.27,.86,phenology.z));
    float turning=tree*smoothstep(.07,.85,phenology.y+.37*phenology.x);
    vec3 autumn=mix(pigment*vec3(1.18,.91,.77),value*bronze,turning);
    vec3 dormant=mix(pigment*vec3(.81,.74,.84),value*vec3(.82,.64,.46),tree);
    // Sunlit tips stay yellow-green while shaded parts of the same crown deepen.
    float tip=smoothstep(.61,1.02,light_tint.g);
    vec3 summer=pigment*mix(vec3(.81,.92,.92),vec3(1.11,1.045,.92),tip);
    pigment=season.x*young+season.y*summer+season.z*autumn+season.w*dormant;
    float skyward=abs((mat3(INV_VIEW_MATRIX)*NORMAL).y);
    float dust=snow_cover*smoothstep(.45,.94,skyward)*(.37+.56*phenology.y);
    pigment=mix(pigment,vec3(.65,.73,.82),dust);
    ALBEDO=pigment*light_tint*vec3(.88,.86,.91)*(1.-.22*rain);
    BACKLIGHT=pigment*vec3(.48,.58,.31)*(1.+.18*season.y*tip)*(1.-.56*dust);
    ROUGHNESS=.77-.29*rain;
    SPECULAR=.18+.11*rain;
}
