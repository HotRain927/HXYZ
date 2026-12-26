shader_type spatial;
render_mode diffuse_burley;
uniform sampler2D field : repeat_enable, filter_linear_mipmap;
uniform vec4 season=vec4(0.,1.,0.,0.);
uniform float snow_cover;
uniform sampler2D ground: filter_nearest, repeat_disable;
uniform float rain;
varying vec3 world;
void vertex(){
    vec3 local=VERTEX;
    vec3 centre=MODEL_MATRIX[3].xyz;
    float phase=dot(centre.xz,vec2(.27,.82));
    float warp=.076*sin(local.y*6.+phase)*cos(local.z*4.)+.043*sin(local.x*7.+phase)*sin(local.z*4.);
    VERTEX=sign(local)*pow(abs(local),vec3(.8))*(1.+warp);
    VERTEX.x+=.13*local.y;
    world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
}
void fragment(){
    vec3 w=abs(mat3(INV_VIEW_MATRIX)*NORMAL);
    w*=w;
    vec3 p=world*.62;
    vec3 fine=texture(field,2.7*p.zy).rgb*w.x+texture(field,2.7*p.xz).rgb*w.y+texture(field,2.7*p.xy).rgb*w.z;
    float bands=sin(47.*(p.y+.19*p.x+.07*p.z)+6.*fine.r);
    vec3 mineral=vec3(.171,.163,.147)*(.72+.37*fine.b+.17*fine.g+.047*bands)+.036*smoothstep(.69,.89,fine.b);
    vec3 grain=texture(field,p.xy+p.zy*.52).rgb;
    float waterline=1.-smoothstep(.048,.185,world.y+.07*grain.r-.05);
    float wet=max(waterline,rain);
    ALBEDO=mineral*COLOR.rgb*(.66+.42*grain.r+.23*grain.b)*(1.-.48*wet);
    ALBEDO=mix(ALBEDO,vec3(.046,.064,.022),waterline*smoothstep(.38,.69,grain.g)*.49);
    ROUGHNESS=.84-.51*wet+.09*(grain.b-.5);
    SPECULAR=.28+.14*wet;
    float up=(mat3(INV_VIEW_MATRIX)*NORMAL).y;
    float rime=season.w*waterline*smoothstep(.055,.12,world.y)*smoothstep(.31,.72,fine.r);
    float frost=0.;
    if(snow_cover>0.){
        float roof=texture(ground,(world.xz+vec2(560.,464.))/vec2(1024.,512.)).r*63.75;
        frost=step(roof,world.y+.33)*smoothstep(.29,.83,up)*smoothstep(.1,.94,snow_cover+.27*(grain.g-.5));
    }
    ALBEDO=mix(ALBEDO,vec3(.67,.75,.83)*(.79+.33*fine.r),max(frost,.49*rime));
    ROUGHNESS=mix(ROUGHNESS,.85,frost);
    NORMAL_MAP=vec3(.5+.08*(grain.gb-.5),1.);
}
