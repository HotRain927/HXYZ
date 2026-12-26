shader_type spatial;
varying vec3 world;
uniform sampler2D masks : repeat_enable, filter_linear_mipmap_anisotropic;
void vertex(){world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment(){
    vec2 uv=(world.xz-vec2(27.,-287.))/.8;
    vec2 aa=max(fwidth(uv),vec2(.0001));
    vec2 edge=abs(fract(uv+.5)-.5);
    vec2 grout=(1.-smoothstep(vec2(.001),aa+.002,edge))*min(vec2(1.),.004/aa);
    float seam=max(grout.x,grout.y);
    float tone=fract(sin(dot(floor(uv),vec2(13.1,47.2)))*172.5);
    float wipe=texture(masks,world.xz*.68).b;
    ALBEDO=mix(vec3(.405,.423,.45),vec3(.453,.462,.455)*(.945+.06*tone)*(1.-.46*seam),step(286.8,-world.z));
    ROUGHNESS=.245+.09*wipe+.35*seam;
    // Contact falloff follows the four rubber feet, including the empty entry bays.
    float x=abs(world.x)-27.;
    float bay=floor(x/7.);
    float u=abs(mod(x,7.)-3.5)-1.54;
    float v=min(abs(world.z+(bay==0. ? 290.15 : 289.12)),abs(clamp(round((-world.z-293.)/4.),0.,2.)*4.+293.+world.z));
    if (bay!=1. && bay!=2. && bay!=7. && bay!=12. && world.z< -287.6 && world.z> -302.6){
        float foot=length(vec2(abs(u)-.938,v-.792));
        float shade=.24*(1.-smoothstep(.32,1.54,length(vec2(u,v))))+.54*(1.-smoothstep(.012,.117,foot));
        ALBEDO*=1.-shade;
    }
}
