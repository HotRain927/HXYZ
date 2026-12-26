shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
uniform sampler2D pigment : source_color, filter_linear_mipmap_anisotropic;
uniform sampler2D wax : filter_linear_mipmap_anisotropic;
uniform float rain;
uniform vec4 season=vec4(0.,1.,0.,0.);
uniform vec4 swimmer=vec4(0.);
void vertex(){
    float seed=fract(dot(MODEL_MATRIX[3].xz,vec2(17.31,5.77)));
    VERTEX*=dot(season,vec4(.54+.37*seed,1.,.64+.28*seed,.0));
    vec2 gap=MODEL_MATRIX[3].xz-swimmer.xy;
    float r=length(gap);
    float push=swimmer.z*(1.-smoothstep(.0,1.2,r));
    VERTEX+=inverse(mat3(MODEL_MATRIX))*vec3(gap.x,0.,gap.y)*push*.76;
    VERTEX.y-=push*(.24+.12*swimmer.w);
    float w=dot(MODEL_MATRIX[3].xz,vec2(.84,.33));
    float breeze=sin(TIME*1.8+w)+.35*sin(TIME*3.13-w);
    VERTEX.y+=dot(VERTEX.xz,VERTEX.xz)*(.022+.025*rain)*breeze;
}
void fragment(){
    vec3 shade=texture(pigment,UV).rgb*COLOR.rgb;
    vec4 n=texture(wax,UV);
    float closeup=1.-smoothstep(4.,16.,length(VERTEX));
    float value=dot(shade,vec3(.22,.7,.08));
    shade=mix(shade,vec3(1.6,.93,.24)*value,season.z*.84);
    shade*=vec3(1.)+vec3(.1,.18,-.08)*season.x;
    ALBEDO=shade*(1.-.15*rain);
    NORMAL_MAP=vec3(mix(vec2(.5),n.xy,.52*closeup),1.);
    BACKLIGHT=shade*.30;
    ROUGHNESS=mix(.54,n.a,closeup)-rain*.16;
    SPECULAR=.26;
    AO=mix(.94,n.b,.28);
}
