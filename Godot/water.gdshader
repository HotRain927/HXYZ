shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
#include "res://ripples.gdshaderinc"
#include "res://basin.gdshaderinc"
uniform sampler2D scene:hint_screen_texture,filter_linear,repeat_disable;
uniform sampler2D zbuffer:hint_depth_texture,filter_nearest,repeat_disable;
uniform float bend=.009;
uniform sampler2D field: repeat_enable, filter_linear_mipmap;
uniform sampler2D shore: repeat_disable, filter_linear;
uniform sampler2D ground: repeat_disable, filter_nearest;
uniform float rain;
uniform vec4 season=vec4(0.,1.,0.,0.);
uniform vec3 absorption=vec3(1.18,.59,.77);
uniform float smooth_roughness=.085;
uniform float water_specular=.255;
uniform vec4 swimmer=vec4(0.);
uniform vec2 direction;
uniform float entry_age=10.;
varying vec3 world;
void vertex(){
    world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
}
vec2 wave(vec2 p,vec2 dir,float k,float speed,float phase){
    return dir*cos(dot(p,dir)*k-TIME*speed+phase);
}
void fragment(){
    vec2 p=world.xz;
    bool canal=p.x>-52.;
    bool lake=p.x<-400.;
    if(world.y<(canal?.064:(lake?.041:.032)))discard;
    float depth=texture(shore,shore_coord(p)).r;
    float near=1.-smoothstep(6.,28.,length(VERTEX));
    vec2 wind=vec2(.927,.375);
    vec2 crosswind=vec2(-.375,.927);
    vec2 st=vec2(dot(p,wind),dot(p,crosswind));
    vec2 ripple=texture(field,st*vec2(.075,.023)-vec2(.018,.001)*TIME).rg-.5;
    vec2 chop=texture(field,st*vec2(.24,.069)-vec2(.045,-.004)*TIME).gb-.5;
    float phase=4.5*ripple.y;
    vec2 slope=.012*wave(p,wind,7.9,8.8,phase)+.011*wave(p,vec2(.27,.963),14.,11.7,-phase)
              +.008*wave(p,vec2(.971,-.24),31.7,17.6,phase+1.6);
    slope+=.094*ripple+.044*chop*(.32+.68*near);
    slope*=mix(.48,1.,smoothstep(.0,.45,depth))*(canal?.58:(lake?1.12:.82))*(1.+.52*rain);
    slope*=dot(season,vec4(.94,1.,1.17,.62));
    float foam=0.;
    vec2 jet=p+vec2(96.,249.);
    float radial=length(jet);
    if(radial<7.){
        float d=min(abs(radial-2.05),abs(radial-.93));
        float rim=1.-smoothstep(.016,.32,d+.4*chop.x+.21*ripple.x);
        foam+=rim*(.105+.19*chop.y+.074*ripple.y);
        slope+=jet/max(.01,radial)*cos(21.*d-12.*TIME+phase)*.087*(1.-smoothstep(.16,3.9,d));
    }
    if(rain>.001 && near>.0){
        float roof=texture(ground,(p+vec2(560.,464.))/vec2(1024.,512.)).r*63.75;
        vec2 rings=impact(p*2.04)+impact(p.yx*2.71+5.1).yx;
        float exposed=step(roof,.4);
        slope+=rings*rain*near*.23*exposed;
        foam+=length(rings)*near*rain*.053*exposed;
    }
    if(swimmer.z>.001){
        vec2 q=p-swimmer.xy;
        float r=length(q);
        float along=-dot(q,direction);
        float side=dot(q,vec2(-direction.y,direction.x));
        float trail=abs(side)-.30-.39*along+.12*ripple.x;
        float wake=exp(-abs(trail)*4.8-max(along,0.)*.81)*smoothstep(-.32,.26,along)*swimmer.w;
        float spread=r-entry_age*1.72;
        float hit=exp(-abs(spread)*5.-entry_age*1.5);
        float body=exp(-abs(r-.49)*2.65);
        float bow=body*(.031+.048*swimmer.w)*sin(r*26.-TIME*9.);
        slope+=q/max(r,.01)*(bow+.135*wake*cos(22.*trail+TIME*2.)+.22*hit*sin(26.*spread))*swimmer.z;
        foam+=((.024+.09*chop.g)*wake+.009*body+.1*hit)*swimmer.z;
    }
    vec3 n=normalize(vec3(slope.x,1.,slope.y));
    bool below=CAMERA_POSITION_WORLD.y<world.y;
    NORMAL=normalize(mat3(VIEW_MATRIX)*(below?-n:n));
    float fresnel=pow(1.-clamp(dot(VIEW,NORMAL),0.,1.),5.);
    float grain=texture(field,p*.57+slope*.09).b;
    vec3 bed=mix(vec3(.088,.083,.046),vec3(.142,.121,.071),grain);
    vec3 deep=lake?vec3(.014,.056,.061):vec3(.012,.052,.036);
    float turbidity=texture(field,p*.045).r;
    deep*=vec3(1.)+season.x*vec3(.13,.12,.1)+season.z*vec3(.57,-.02,-.26)+season.w*vec3(.16,.04,.48);
    vec3 tint=deep*(.66+.65*turbidity);
    float thickness=basin_depth(depth);
    vec3 color=mix(bed,tint,smoothstep(.0,canal?.56:.45,depth+.037*ripple.x));
    vec2 distort=(mat3(VIEW_MATRIX)*vec3(slope.x,0.,slope.y)).xy;
    vec2 margin=min(SCREEN_UV,vec2(1.)-SCREEN_UV);
    float edge=smoothstep(.0,.018,min(margin.x,margin.y))*smoothstep(.0,.11,depth);
    vec2 refracted=SCREEN_UV+distort*bend*near*edge*min(3.4,thickness*3.);
    // Reject samples from a nearer bank, lotus leaf, or the swimmer's head.
    float sampled_z=textureLod(zbuffer,refracted,0.).r;
    if(sampled_z>FRAGCOORD.z || any(lessThan(refracted,vec2(0.))) || any(greaterThan(refracted,vec2(1.)))){
        refracted=SCREEN_UV;
        sampled_z=textureLod(zbuffer,refracted,0.).r;
    }
    vec4 back=INV_PROJECTION_MATRIX*vec4(refracted*2.-1.,sampled_z,1.);
    float ray_z=max(.18,abs(VIEW.z));
    float path=clamp((VERTEX.z-back.z/max(back.w,.00001))/ray_z,.0,thickness*2.3);
    vec3 through=textureLod(scene,refracted,0.).rgb;
    vec3 transmit=exp(-absorption*path)*(1.-.86*fresnel);
    if(below){
        float window=smoothstep(.60,.71,dot(VIEW,NORMAL));
        transmit=vec3(.70,.85,.82)*window;
        color=vec3(.036,.121,.112);
    }
    EMISSION=through*transmit;
    ALBEDO=color*(1.-transmit)*(1.-.57*fresnel)+vec3(foam);
    SPECULAR=water_specular;
    ROUGHNESS=smooth_roughness+.043*rain+.05*(1.-near)+.032*grain;
}
