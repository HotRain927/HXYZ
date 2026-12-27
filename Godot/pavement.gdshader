shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
uniform sampler2D base_tex: source_color, hint_default_white, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D relief: hint_default_white, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D field: repeat_enable, filter_linear_mipmap;
uniform sampler2D ground: repeat_disable, filter_nearest;
uniform sampler2D terrain: repeat_disable, filter_linear;
uniform vec3 courses=vec3(0.);
uniform sampler2D fine_map:repeat_enable,filter_linear_mipmap;
uniform bool brick=false;
uniform bool masonry=false;
uniform bool lawn=false;
#include "res://basin.gdshaderinc"
uniform bool soil_layer=false;
uniform sampler2D shore: repeat_disable, filter_linear;
uniform float detail_range=19.;
uniform vec4 tint:source_color=vec4(1.);
uniform float grain=.6;
uniform float dry_roughness=.77;
uniform float retention=1.;
uniform float saturation=0.;
uniform float rain=0.;

uniform bool stone=false;
uniform float joint_uv=0.;
#include "res://meadow.gdshaderinc"
uniform bool baked=false;
uniform bool arcade=false;
#if CURRENT_RENDERER == RENDERER_MOBILE
uniform bool room_plaster=false;
varying vec3 room_pos;
#endif
varying vec3 world;
varying float upward;
void vertex(){
    #if CURRENT_RENDERER == RENDERER_MOBILE
    room_pos=VERTEX;
    #endif
    world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
    upward=(MODEL_NORMAL_MATRIX*NORMAL).y;
}
#include "res://ripples.gdshaderinc"
void fragment(){
    vec2 p=world.xz;
    if(soil_layer && world.y<=.001 && in_basin(p) && textureLod(shore,shore_coord(p),0.).b>.49)discard;
    // Sample wall grain in the vertical plane, avoiding streaks on brick.
    vec2 plane=mix(vec2(p.x+p.y,world.y),p,smoothstep(.25,.82,abs(upward)));
    vec3 vari=texture(field,plane*.039).rgb;
    float micro=texture(field,plane*.25).b;
    vec2 coord=arcade && upward>.7?p/2.7:UV;
    vec3 paint=texture(base_tex,coord).rgb*tint.rgb;
    if(stone){
        // Only joint-free materials can safely rotate a second sample.
        vec3 fine=texture(base_tex,coord.yx*1.87+vec2(.22,.51)).rgb*tint.rgb;
        paint=mix(paint,fine,.35);
    }
    float close_up=1.-smoothstep(detail_range*.36,detail_range,length(VERTEX));
    float abrasion=0.;
    vec2 bevel=vec2(0.);
    if(lawn){
        vec4 meadow_data=textureLod(terrain,(p+vec2(560.,464.))/vec2(1024.,512.),0.);
        vec2 meadow=meadow_patch(meadow_data);
        meadow=mix(meadow,vec2(.5,.19),smoothstep(.38,1.45,length(fwidth(p))));
        paint*=mix(vec3(.99,.89,.72),vec3(.68,.86,.87),meadow.x);
        paint*=mix(vec3(1.),vec3(1.17,1.024,.82),meadow.y);
        paint=seasonal_grass(paint);
        float edge=meadow_data.g;
        paint*=1.-.12*(1.-smoothstep(.06,.5,edge))*close_up;
    }
    if(courses.x>0. && (!arcade || upward>.7)){
        // Same UV orientation and stagger as Bake/surfaces.py. Filter the
        // narrowest joints by pixel footprint before the oblique view aliases.
        vec2 tile=vec2(coord.x,1.-coord.y)*courses.xy;
        vec2 footprint=max(fwidth(coord),vec2(.00003));
        tile.x+=.5*courses.z*mod(floor(tile.y),2.);
        vec2 local=(fract(tile+.5)-.5)/courses.xy;
        vec2 dist=abs(local);
        float reveal=close_up*(1.-smoothstep(.002,.012,max(footprint.x,footprint.y)));
        float width=(joint_uv>0. ? joint_uv : .00225)*(.78+.44*micro);
        vec2 joint=1.-smoothstep(vec2(width)-footprint,width+footprint,dist);
        float line=max(joint.x,joint.y)*reveal;
        vec2 id=floor(tile);
        vec3 hash=fract(id.xyx*vec3(.1031,.103,.0973));
        hash+=dot(hash,hash.yzx+33.33);
        vec3 randoms=fract((hash.xxy+hash.yzz)*hash.zyx);
        float shade=randoms.x-.5;
        float resolved=1.-smoothstep(.18,.82,max(footprint.x*courses.x,footprint.y*courses.y));
        if(joint_uv>0.){
            // Use the original block layout. Tint remains visible at middle
            // distances but filters away once neighbouring courses share a pixel.
            float tint_shift=(randoms.y-.5)*resolved;
            paint*=vec3(1.+.043*tint_shift,1.,1.-.055*tint_shift);
            abrasion+=.072*shade*resolved;
            float inner=min(dist.x,dist.y);
            float gravel=smoothstep(.53,.88,.49*micro+.51*vari.g);
            float wear=(1.-smoothstep(width,width*4.7,inner))*reveal*gravel;
            paint*=1.+.12*wear;
            abrasion+=.108*wear;
        }
        float weathering=texture(field,plane*mat2(vec2(.0067,.0029),vec2(-.0029,.0067))).r-.5;
        paint*=1.+(brick ? .06 : .116)*shade*resolved-(brick ? .08 : .28)*line+.23*weathering;
        abrasion+=.16*line;
        bevel=vec2(-1.,1.)*sign(local)*joint*(1.-joint)*.31*reveal;
        if(brick){
            // Keep the masonry stagger aligned with the baked joints at every mip.
            float visible=1.-smoothstep(.24,.9,length(footprint*courses.xy));
            float mortar=(1.-smoothstep(width*.49,width*1.81,min(dist.x,dist.y)))*visible;
            paint*=vec3(.85,.93,1.025)*(1.+.034*shade*visible);
            paint=mix(paint,vec3(.074,.081,.087),.41*mortar);
        }
    }
    if(masonry || arcade){
        // Local pores and thin mineral variation. Fade high frequencies before the next LOD.
        vec4 surface=texture(fine_map,plane/.35);
        float tooth=(surface.r-.5)*close_up;
        float pore=surface.b*close_up;
        abrasion+=.16*tooth+.12*pore;
        paint*=1.+.105*tooth-.20*pore;
    }
    if(masonry && abs(upward)<.35 && close_up>0.){
        float edge=textureLod(terrain,(p+vec2(560.,464.))/vec2(1024.,512.),0.).b;
        float low=1.-smoothstep(.09,.6+.32*(vari.r-.5),world.y);
        float chip=smoothstep(.52,.80,.51*vari.g+.49*micro);
        // Actual corners from landscape.py, with broken edge exposure
        // concentrated around shoe, wheel and hand height.
        float reach=1.-smoothstep(.76,1.94,world.y);
        float breakage=smoothstep(.38,.73,micro*.39+vari.b*.61);
        float scuff=smoothstep(.39,.86,edge)*(.16+.84*chip)*(.26+.74*reach);
        float lip=smoothstep(.60,.86,edge)*breakage*reach*close_up;
        paint=mix(paint,paint*.81+vec3(.082,.067,.048),lip*.52);
        float dirt=low*(.13+.48*vari.r+.44*chip);
        abrasion+=(scuff+dirt)*close_up*.22+lip*.07;
        paint=mix(paint,vec3(.21,.204,.184),scuff*close_up*.17);
        paint*=1.-dirt*close_up*vec3(.33,.38,.44);
    }
    float horizontal=smoothstep(.50,.94,upward);
    float damp=0.;
    float water=0.;
    float exposed=0.;
    // Weather parameters are uniform across the draw. Dry frames skip three reads.
    if(saturation>0. || rain>0. || snow_cover>0.){
        float roof=texture(ground,(p+vec2(560.,464.))/vec2(1024.,512.)).r*63.75;
        exposed=horizontal*step(roof,world.y+.33);
        float amount=exposed*saturation;
        float basins=.60*vari.r+.23*texture(field,p*.139).r+.13*vari.g+.04*micro;
        float bead=texture(field,p*.72).b;
        float patches=smoothstep(bead-.09,bead+.09,amount*2.65+(.5-basins)*.42-.07);
        water=exposed*smoothstep(basins-.049,basins+.048,amount*.68*retention);
        damp=clamp(3.2*amount,0.,1.)*(.45+.20*vari.g+.35*patches);
    }
    float near_detail=1.-smoothstep(5.,17.,length(VERTEX));
    vec2 disturbance=vec2(0.);
    if(rain>.001 && exposed>.1 && near_detail>0.){
        vec2 rings=impact(p*2.04)+impact(p.yx*2.71+5.1).yx;
        // Strong summer showers kick up a second, shorter ripple in puddles.
        if(season.y*water*rain>.06)rings+=impact(p*3.59+vec2(1.4,7.8))*.58*season.y*water*rain;
        disturbance+=rings*rain*near_detail*(.032+.17*water);
        paint+=vec3(.086)*length(rings)*near_detail*rain*(.2+.8*water);
        vec2 flow=texture(field,p*vec2(.153,.069)-TIME*vec2(.024,.006)).rg-.5;
        disturbance+=flow*.032*rain*water;
    }
    ALBEDO=paint*(.90+.17*vari.r+.09*(micro-.5))*(1.-.30*damp-.15*water);
    #if CURRENT_RENDERER == RENDERER_MOBILE
    if(room_plaster && room_pos.z> -3.94){
        // Distance to the second nearest plane darkens only intersections.
        // The board occupies 3.90 x 1.18 m on the front wall, centred at z=2.
        vec3 gap=abs(vec3(6.36,1.91,5.86)-abs(room_pos-vec3(0.,1.91,1.96)));
        float corner=min(max(gap.x,gap.y),max(min(gap.x,gap.y),gap.z));
        vec2 edge=max(abs(room_pos.zy-vec2(2.,1.71))-vec2(1.95,.59),vec2(0.));
        float board=max(abs(room_pos.x+6.36),length(edge));
        float contact=.26*(1.-smoothstep(.0,.52,corner))+.32*(1.-smoothstep(.0,.17,board));
        ALBEDO*=1.-contact*close_up;
    }
    #endif
    vec4 details=texture(relief,coord);
    float relief_roughness=(baked?(details.a-.5)*.43:0.)+abrasion;
    AO=baked?mix(details.b,1.,water):1.;
    AO_LIGHT_AFFECT=.35;
    ROUGHNESS=mix(clamp(dry_roughness+relief_roughness+.15*(vari.g-.5)+.12*(micro-.5)-.28*damp,.19,.98), .105,water);
    SPECULAR=mix(.33,.48,water);
    vec2 b=(details.xy-.5)*grain*(brick?.76:1.)+bevel;
    b*=1.-.87*water;
    // Screen-space normal variance widens narrow highlights at grazing angles.
    float frost=0.;
    if(snow_cover>0. && exposed>.01){
        float drift=.52*vari.g+.30*micro+.18*vari.r;
        // A continuous old layer receives prints. Fresh snow fills the
        // wind-scoured patches and softens the paving joints underneath.
        float deposit=smoothstep(drift-.21,drift+.18,snow_cover*(lawn?1.35:1.14));
        float base_layer=.82*smoothstep(.015,.42,snow_cover);
        frost=exposed*mix(base_layer,1.,deposit*smoothstep(0.,.30,snow_cover));
        vec2 crystals=vec2(0.);
        if(close_up>0.)crystals=(texture(field,p*1.72).gb-.5)*close_up;
        vec3 powder=mix(vec3(.61,.68,.75),vec3(.79,.84,.88),deposit);
        ALBEDO=mix(ALBEDO,powder*(.96+.08*micro+.104*crystals.y),frost);
        ROUGHNESS=mix(ROUGHNESS,.83+.12*crystals.x+.04*deposit,frost);
        SPECULAR=mix(SPECULAR,.23,frost);
        AO=mix(AO,1.,frost*.88);
        b+=crystals*.096*frost;
        disturbance*=1.-frost;
    }
    vec2 slope=(b+disturbance)*(1.-.69*frost);
    vec2 dx=dFdx(slope),dy=dFdy(slope);
    float variance=min(.055,.55*(dot(dx,dx)+dot(dy,dy)));
    ROUGHNESS=sqrt(min(1.,ROUGHNESS*ROUGHNESS+variance));
    NORMAL_MAP=vec3(.5+slope*inversesqrt(max(1.,4.1*dot(slope,slope))),1.);
    NORMAL_MAP_DEPTH=1.;
}
