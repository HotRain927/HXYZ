shader_type spatial;
varying vec3 world;
uniform vec3 tint : source_color=vec3(.91,.90,.86);
void vertex(){world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment(){
    vec2 uv=vec2((world.x+world.z)/.30,(world.y-.07)/.15);
    vec2 fw=max(fwidth(uv),vec2(.0001));
    vec2 d=abs(fract(uv+.5)-.5);
    vec2 lines=(1.-smoothstep(vec2(.001),fw+.003,d))*min(vec2(1.),.008/fw);
    float joint=max(lines.x,lines.y);
    ALBEDO=tint*(1.-.32*joint);
    ROUGHNESS=.32+.32*joint;
}
