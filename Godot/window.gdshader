shader_type spatial;
render_mode cull_disabled, depth_draw_never, specular_schlick_ggx;
// Each classroom can slide three lower sashes without changing the
// common hallway glass or the solid protection at the sill.
#include "res://pane_weather.gdshaderinc"
uniform vec3 tint=vec3(.86,.927,.953);
uniform vec3 open_width=vec3(0.);
varying vec3 pane_local;
void vertex(){pane_local=VERTEX;
    world_point=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
    world_face=normalize(mat3(MODEL_MATRIX)*NORMAL);}
void fragment(){
    if(pane_local.y>1.035 && pane_local.y<2.55 && pane_local.z>7.8){
        vec3 x=vec3(pane_local.x)-vec3(-5.323,-1.043,3.237);
        if(any(bvec3(x.x>0. && x.x<open_width.x,x.y>0. && x.y<open_width.y,x.z>0. && x.z<open_width.z)))discard;
    }
    float cosine=clamp(abs(dot(NORMAL,VIEW)),0.,1.);
    float rim=pow(1.-cosine,5.);
    vec4 drops=rain_detail(length(VERTEX),1.,TIME);
    float lens=clamp(drops.b+drops.a*.55,0.,1.);
    NORMAL=normalize(NORMAL+vec3(drops.xy*.61,0.));
    ALBEDO=vec3(.125,.244,.32)*tint+vec3(.079,.093,.103)*lens;
    SPECULAR=dielectric_specular();
    ROUGHNESS=clamp(dry_roughness+.058*pane_water.x-.076*lens,.048,.22);
    ALPHA=clamp(.068+.395*rim+.018*pane_water.x+.094*lens,.06,.52);
}
