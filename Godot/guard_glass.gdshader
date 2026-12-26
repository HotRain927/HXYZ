shader_type spatial;
#include "res://pane_weather.gdshaderinc"
uniform sampler2D facade : source_color,repeat_enable,filter_linear_mipmap_anisotropic;
uniform vec3 tint=vec3(.39,.54,.63);
void vertex(){world_point=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
    world_face=normalize(mat3(MODEL_MATRIX)*NORMAL);}
void fragment(){
    vec4 drops=rain_detail(length(VERTEX),.68,TIME);
    float rim=pow(1.-clamp(abs(dot(NORMAL,VIEW)),0.,1.),5.);
    vec3 reflection=texture(facade,UV).rgb;
    ALBEDO=reflection*mix(vec3(1.),tint,.29)+vec3(.053,.068,.081)*rim;
    NORMAL=normalize(NORMAL+vec3(drops.xy*.53,0.));
    ROUGHNESS=clamp(dry_roughness+.06*pane_water.x-.085*drops.b-.05*drops.a,.065,.31);
    METALLIC=0.;
    SPECULAR=dielectric_specular();
}