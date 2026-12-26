shader_type spatial;
render_mode cull_disabled, diffuse_burley;
#include "res://basin.gdshaderinc"
uniform sampler2D shore: repeat_disable, filter_linear;
uniform sampler2D field: repeat_enable, filter_linear_mipmap;
uniform float daylight=1.;
uniform vec3 absorption=vec3(1.18,.59,.77);
varying vec3 world;

void vertex(){
    world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
    vec3 coast=textureLod(shore,shore_coord(world.xz),0.).rgb;
    VERTEX.y-=basin_depth(coast.r)*coast.b;
    world.y+=VERTEX.y;
}
void fragment(){
    vec2 p=world.xz;
    vec3 coast=texture(shore,shore_coord(p)).rgb;
    if(coast.b<.44 || !in_basin(p))discard;
    vec3 axis=normalize(cross(dFdx(VERTEX),dFdy(VERTEX)));
    NORMAL=axis*sign(dot(axis,VIEW));
    float deep=smoothstep(.05,2.9,-world.y);
    vec2 uv=p+vec2(.061,.036)*world.y;
    vec3 sediment=texture(field,uv*.082).rgb;
    float silt=texture(field,uv*.47).b;
    vec2 q=uv*7.3+sediment.gb*.7;
    vec3 h=fract(floor(q).xyx*vec3(.1071,.103,.096));
    h+=dot(h,h.zyx+33.33);
    h=fract((h.yxx+h.xzy)*h.zyx);
    vec2 rel=fract(q)-.5+.37*(h.xy-.5);
    float chips=1.-smoothstep(.08,.13+.21*h.z,length(rel*vec2(1.,1.31)));
    vec3 mineral=mix(vec3(.26,.192,.11),vec3(.105,.147,.086),sediment.r);
    mineral*=.60+.39*silt+.25*sediment.g+chips*(.22+.7*h.x);
    vec2 bands=texture(field,uv*.025+TIME*vec2(.002,.001)).rg;
    vec2 drift=texture(field,uv*.036-TIME*vec2(.002,.003)).gr;
    vec2 lines=abs(bands+.56*drift-.78);
    float sun=pow(max(0.,1.-6.8*min(lines.x,lines.y)),3.);
    // The surface handles the return path. Only modulate incoming light here.
    vec3 filter_color=exp(-absorption*deep*.78);
    ALBEDO=mineral*filter_color*(.94+1.18*sun*daylight*(1.-.69*deep));
    ROUGHNESS=.92;
    SPECULAR=.1;
}
