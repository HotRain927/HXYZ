shader_type spatial;
render_mode diffuse_burley,specular_schlick_ggx;
uniform vec3 pigment;
uniform float polish;
uniform bool dado;
uniform bool lobby;
uniform sampler2D mineral: repeat_enable,filter_linear_mipmap_anisotropic;
uniform sampler2D field: repeat_enable,filter_linear_mipmap;
varying vec3 world;
varying vec3 surface_normal;
void vertex(){
    surface_normal=MODEL_NORMAL_MATRIX*NORMAL;
    world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
}
void fragment(){
    vec2 p=world.xz;
    float horizontal=abs(surface_normal.x)>.5?world.z:world.x;
    vec2 uv=dado?vec2(horizontal,mod(world.y-.07,4.)):p;
    vec2 size=dado?vec2(.80,.443):vec2(.80);
    vec2 index=floor(uv/size);
    vec2 edge=abs(fract(uv/size+.5)-.5)*size;
    float dist=min(edge.x,edge.y);
    float aa=min(.035,max(.0005,.52*fwidth(dist)));
    float seam=(1.-smoothstep(.00125-aa,.00125+aa,dist))*min(1.,.0026/aa);
    float seed=fract(sin(dot(index,vec2(7.348,17.731)))*871.45);
    vec3 shade=texture(field,uv*.147).rgb-.5;
    vec4 grit=texture(mineral,uv/.89)-.5;
    vec4 speckle=texture(mineral,uv.yx/.53)-.5;
    float chips=grit.r+.46*speckle.r;
    float micro=grit.a+.44*speckle.a;
    if(dado){
        float glaze=1.-smoothstep(1.324,1.332,uv.y);
        float base=1.-smoothstep(.083,.09,uv.y);
        vec3 paint=vec3(.795,.785,.747)*(.99+.04*shade.g);
        vec3 clay=pigment*(1.+.036*shade.r+.024*(seed-.5)-.26*seam);
        ALBEDO=mix(paint,mix(clay,vec3(.215,.226,.229),base),glaze);
        ROUGHNESS=mix(.83,polish+.09*micro+.38*seam,glaze);
        CLEARCOAT=.31*glaze*(1.-seam);
        CLEARCOAT_ROUGHNESS=.18;
        NORMAL_MAP=vec3(vec2(.5)+.013*shade.rg*glaze,1.);
        AO=mix(.65,1.,smoothstep(.0,.19,uv.y));
    }else{
        float mottled=1.+.94*chips+.115*shade.g+.064*(seed-.5);
        float row=world.z< -138.?156.:52.;
        float track=1.-smoothstep(.3,1.65,abs(mod(-world.z-row,53.)-6.));
        float wear=(lobby?.68:track)*(.56+.4*shade.b);
        ALBEDO=pigment*max(.36,mottled)*(1.-.48*seam);
        ROUGHNESS=clamp(polish+.14*micro+.068*shade.r-.036*wear+.32*seam,.16,.76);
        NORMAL_MAP=vec3(vec2(.5)+.036*(grit.gb+.39*speckle.gb)+.009*shade.rg,1.);
        CLEARCOAT=.20*(1.-seam);
        CLEARCOAT_ROUGHNESS=.23;
        SPECULAR=.47;
    }
}
