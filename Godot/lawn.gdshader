shader_type spatial;
render_mode cull_disabled, diffuse_burley;
uniform sampler2D terrain : filter_nearest, repeat_disable;
#include "res://meadow.gdshaderinc"
uniform float spacing;
uniform int side;
uniform float radius;
uniform bool tall;
uniform float rain;
uniform sampler2D ground: filter_nearest, repeat_disable;
varying vec3 pigment;

vec3 random_cell(vec2 p) {
    vec3 v=fract(p.xyx*vec3(.1031,.1030,.0973));
    v+=dot(v,v.yxz+33.33);
    return fract((v.xxy+v.yzz)*v.zyx);
}
void vertex(){
    vec2 origin=round(MODEL_MATRIX[3].xz/spacing);
    vec2 cell=origin+vec2(float(INSTANCE_ID%side),float(INSTANCE_ID/side));
    vec3 n=random_cell(cell+(tall?vec2(61.,7.):vec2(97.,53.)));
    vec2 p=(cell+.04+.92*n.xy)*spacing;
    vec4 data=textureLod(terrain,(p+vec2(560.,464.))/vec2(1024.,512.),0.);
    float y=(data.r*255.-1.)*.004;
    float d=distance(CAMERA_POSITION_WORLD,vec3(p.x,y,p.y));
    float fade=1.-smoothstep(radius*(.54+.14*n.y),radius,d);
    pigment=vec3(0.);
    if(data.r<.001 || fade<.003){
        VERTEX=vec3(0.);
    } else {
        vec2 patch_data=meadow_patch(data);
        float growth=patch_data.x;
        float edge=smoothstep(.12,.52,data.g);
        float size=(.64+.54*n.z)*(.62+.64*growth)*mix(.53,1.,edge);
        if(tall)size*=smoothstep(.21,.62,growth+.33*(n.x-.5))*edge;
        float snow=0.;
        if(snow_cover>0.){
            float roof=textureLod(ground,(p+vec2(560.,464.))/vec2(1024.,512.),0.).r*63.75;
            snow=snow_cover*step(roof,y+.33);
        }
        size*=dot(season,vec4(.85,1.,.87,.55))*(1.-.58*snow);
        float theta=TAU*fract(n.x+.47*n.z);
        vec2 axis=vec2(cos(theta),sin(theta));
        mat2 turn=mat2(axis,vec2(-axis.y,axis.x));
        // Scale the whole tuft at the root. Keep a little extra blade width
        // through the transition so that tapered tips do not sparkle.
        float width=mix(.48,1.,edge)*mix(.77,1.,growth);
        vec2 offset=turn*VERTEX.xz*width;
        float flex=UV.y*UV.y;
        float gust=sin(1.68*TIME+dot(p,vec2(.37,.19)))+.45*sin(3.23*TIME+dot(p,vec2(1.5,.4)));
        offset+=vec2(.015,.006)*flex*(gust*(1.+rain)+rain*.58);
        float bend=1.-rain*flex*(tall ? .14 : .065);
        float alive=tall?smoothstep(0.,.18,size):1.;
        offset*=alive*sqrt(fade);
        VERTEX=vec3(p.x+offset.x,y-.006+VERTEX.y*size*bend*fade,p.y+offset.y)-MODEL_MATRIX[3].xyz;
        NORMAL.xz=turn*NORMAL.xz;
        vec3 leaf=mix(vec3(.061,.14,.025),vec3(.205,.31,.068),n.y*.61+.39*UV.x);
        float straw=smoothstep(.54,.94,patch_data.y*.68+.32*n.z);
        leaf=mix(leaf,vec3(.36,.318,.109),straw*UV.y*(tall ? .86 : .49));
        leaf=mix(seasonal_grass(leaf),vec3(.68,.76,.84),smoothstep(.07,.84,snow*(UV.y+.24)));
        pigment=leaf*mix(.34,1.24,UV.y)*(.81+.34*growth);
    }
}
void fragment(){
    if(!FRONT_FACING)NORMAL=-NORMAL;
    ALBEDO=pigment*(1.-.26*rain);
    BACKLIGHT=pigment*.36;
    ROUGHNESS=.86-.28*rain;
    SPECULAR=.15+.09*rain;
}