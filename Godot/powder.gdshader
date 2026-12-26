shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
uniform vec4 tint:source_color;
uniform sampler2D panel:repeat_disable,filter_linear_mipmap_anisotropic;
uniform sampler2D micro:repeat_enable,filter_linear_mipmap;
uniform bool insert=false;
varying vec3 pos;
varying vec3 axis;
varying vec3 across;
varying vec3 up;
void vertex(){
    pos=VERTEX;
    axis=NORMAL;
    across=normalize(MODELVIEW_MATRIX[0].xyz);
    up=normalize(MODELVIEW_MATRIX[1].xyz);
}
void fragment(){
    vec2 plane=axis.y*axis.y>.5?pos.xz:(abs(axis.x)>.5?pos.zy:pos.xy);
    vec4 fine=texture(micro,plane/.35);
    float grain=fine.r-.5;
    float r=.46;
    float occlusion=1.;
    if(insert && abs(axis.z)>.95){
        vec2 uv=(pos.xy-vec2(.0445,.0695))/vec2(1.135,2.187);
        vec3 bake=texture(panel,vec2(uv.x,1.-uv.y)).rgb;
        float touch=1.-smoothstep(.04,.24,length((pos.xy-vec2(1.025,1.07))*vec2(.94,1.3)));
        float fade=1.-smoothstep(3.,10.,length(VERTEX));
        r=bake.b+touch*(.09*fine.a-.055);
        vec2 slope=(bake.rg-vec2(.502))*(1.35*fade);
        NORMAL=normalize(NORMAL+across*slope.x+up*slope.y);
        vec2 gap=abs(pos.xy-vec2(1.093,1.029))-vec2(.043,.124);
        occlusion-=.39*(1.-smoothstep(.0,.024,length(max(gap,vec2(0.)))));
    }
    ALBEDO=tint.rgb*(1.+grain*.043);
    AO=occlusion;
    SPECULAR=.42;
    ROUGHNESS=clamp(r+.09*grain+.042*fine.a,.29,.67);
}
