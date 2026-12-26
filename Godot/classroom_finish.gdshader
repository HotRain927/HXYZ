shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
uniform sampler2D finish_map:source_color,repeat_enable,filter_linear_mipmap_anisotropic;
uniform sampler2D detail:repeat_enable,filter_linear_mipmap_anisotropic;
uniform sampler2D micro:repeat_enable,filter_linear_mipmap;
uniform vec4 tint:source_color;
uniform sampler2D bake_map:repeat_disable,filter_linear_mipmap_anisotropic;
uniform bool maple=false;
varying vec3 local;
varying vec3 axis;
varying float scale_x;
varying mat3 basis_view;
// Local offsets to a desk or its stool, clamped at both aisles and the last row.
vec2 desk_offset(vec2 p, float seat){
    vec2 q=p-vec2(-3.22+.495*seat,5.99);
    float aisle=1.-step(1.99,p.y);
    q.y+=aisle;
    vec2 cell=clamp(round(q/vec2(1.32,-1.4)),vec2(0.,3.*aisle),vec2(6.,2.+3.*aisle));
    return q-cell*vec2(1.32,-1.4);
}
void vertex(){
    local=VERTEX;
    axis=NORMAL;
    scale_x=length(MODEL_MATRIX[0].xyz);
    basis_view=mat3(normalize(MODELVIEW_MATRIX[0].xyz),normalize(MODELVIEW_MATRIX[1].xyz),normalize(MODELVIEW_MATRIX[2].xyz));
}
void fragment(){
    if(maple){
        // Coordinates follow the 7 x 6 desks in 03_School.py. Offset seats separately.
        float seat=1.-step(.6,local.y);
        vec2 q=desk_offset(local.xz,seat);
        vec2 radius=mix(vec2(.2795,.4375),vec2(.178,.217),seat);
        vec2 d=(radius-abs(q))*vec2(scale_x,1.);
        float edge=min(d.x,d.y);
        float id=dot(round((local.xz-q)*10.),vec2(.29,.87))+dot(MODEL_MATRIX[3].xyz,vec3(.79,.36,.15));
        vec2 jitter=fract(id*vec2(.618034,.414214));
        vec2 tex=vec2(q.x*scale_x,q.y)+vec2(axis.x,axis.z)*local.y;
        vec4 grain=texture(detail,tex/1.5+jitter);
        float value=grain.r-.5;
        float fade=1.-smoothstep(3.,11.,length(VERTEX));
        float contact=smoothstep(.05,.26,q.x)*(1.-smoothstep(.18,.38,abs(q.y)));
        float worn=(1.-smoothstep(.002,.016,edge))*max(axis.y,0.)*fade;
        float band=1.-smoothstep(.003,.006,abs(local.y-mix(.755,.425,seat)));
        float side=1.-abs(axis.y);
        ALBEDO=tint.rgb*(1.+.64*value+.078*(jitter.x-.5)+.06*worn)*(1.-.20*side-.19*band*side-.065*seat);
        ROUGHNESS=clamp(grain.g+.07*side-.052*contact+.055*worn,.28,.68);
        SPECULAR=.41;
        // Cycles tangent XY for the desktop (RG) and stool (BA). V runs along -Z.
        vec4 folds=texture(bake_map,q/(2.*radius)+.5);
        vec2 roll=(mix(folds.rg,folds.ba,seat)-.502)*vec2(1.65,-1.65)*fade;
        vec2 tilt=roll+(grain.ba-.5)*vec2(.67,-.67);
        NORMAL=normalize(NORMAL+basis_view*vec3(tilt.x,0.,tilt.y)*max(axis.y,0.));
    }else{
        vec3 base=texture(finish_map,UV).rgb;
        vec4 nr=texture(detail,UV);
        vec4 fine=texture(micro,local.xz*vec2(.92,1.));
        float wipe=fine.a-.072;
        float edge=1.-smoothstep(.002,.011,min(abs(fract(UV.x*3.+.5)-.5),abs(fract(UV.y*3.+.5)-.5)));
        float joint=edge*(1.-smoothstep(.002,.009,max(fwidth(UV).x,fwidth(UV).y)));
        ALBEDO=tint.rgb*(.79+.56*base.g-.06*joint+.025*(fine.r-.5));
        ROUGHNESS=clamp(.36+.21*(nr.a-.5)+.14*wipe+.18*joint,.25,.76);
        NORMAL_MAP=vec3(nr.rg,1.);
        NORMAL_MAP_DEPTH=.38;
        float ambient=texture(bake_map,local.xz/vec2(13.,16.)+.5).r;
        AO=nr.b*mix(1.,ambient,.70);
        AO_LIGHT_AFFECT=.55;
    }
}
