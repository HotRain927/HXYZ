shader_type spatial;
render_mode cull_disabled, specular_schlick_ggx;
uniform vec4 base : source_color;
uniform int kind;
uniform sampler2D stone : source_color,repeat_enable,filter_linear_mipmap_anisotropic;
varying vec3 face;
varying vec3 local;

void vertex(){
    face=NORMAL;
    local=(MODEL_MATRIX * vec4(VERTEX,1.)).xyz-vec3(-308.5,4.4,-36.3);
}

float hash(vec2 p){
    vec3 a=fract(p.xyx*vec3(.1031,.103,.0973));
    a+=dot(a,a.yzx+33.33);
    return fract((a.x+a.y)*a.z);
}

void fragment(){
    vec3 c=base.rgb;
    if(kind==0){
        // Fine-grained sport finish, with a soft contact band at the bleachers.
        vec2 p=local.xz;
        float grain=hash(floor(p*155.))-.5;
        float edge=smoothstep(9.,11.1,abs(p.y));
        float shadow=1.-.25*edge-.18*smoothstep(25.,27.6,abs(p.x));
        float seam=1.-smoothstep(.0,max(.003,fwidth(p.y)*.69),abs(fract(p.y*.69)-.5));
        // Keep the saturated sports coating under the six overlapping fixtures.
        float fade=1.-smoothstep(.002,.024,length(fwidth(p)));
        ALBEDO=c*shadow*(.69+.027*grain*fade-.028*seam);
        SPECULAR=.31;
        ROUGHNESS=.36+grain*.052*fade;
    } else if(kind==3 || kind==4){
        float start=kind==3 ? 1.93 : (local.y>4.24 ? 4.26 : 2.755);
        float height=kind==3 ? 6.62 : (local.y>4.24 ? 1.02 : 1.47);
        float u=kind==3 ? (mod(abs(local.x)-15.005+1.655,3.31)-1.655)*.49 : local.x/9.06;
        float v=(local.y-start)/height;
        float fold=sin(local.x*12.2+.42*sin(local.y*6.))*.036+sin(local.y*17.+u)*.018;
        float d=v-.055-(kind==3 ? .57 : .28)*u*u;
        float glow=.50*exp(-abs(d)*51.)+.23*exp(-abs(d-.048)*37.);
        float dust=step(.977,hash(floor(vec2(local.x,local.y)*110.)))*exp(-abs(d)*21.);
        ALBEDO=mix(c,vec3(1.,.52,.08),glow+dust*.62)*(1.+fold+.12*v);
        EMISSION=ALBEDO*.28;
        ROUGHNESS=.54+fold;
    } else if(kind==5){
        // Injection-moulded seating. Rib detail fades to a smooth finish at distance.
        float rib=cos(local.y*184.)*(1.-smoothstep(.005,.024,fwidth(local.y)));
        ALBEDO=c*(.96+.035*rib);
        ROUGHNESS=.32+.037*rib;
        SPECULAR=.44;
        CLEARCOAT=.17;
        CLEARCOAT_ROUGHNESS=.28;
    } else if(kind==6){
        // Matte stone on the shared landing and aisle, pale plaster below.
        vec2 p=local.xz;
        vec3 grain=texture(stone,p*.39).rgb;
        float edge=min(24.40-abs(p.y),34.62-p.x);
        ALBEDO=c*(.58+grain*.67);
        ROUGHNESS=.43;
        SPECULAR=.29;
        if(face.y>.9){
            AO=mix(.56,1.,smoothstep(0.,.34,edge));
        } else if(face.y<-.9){
            ALBEDO=c;
            EMISSION=c*.075;
        }
    } else {
        vec2 uv=vec2(local.z/15.,(local.y-7.44)/8.5);
        float band=uv.y+.29+.08*sin(uv.x*6.);
        vec3 led=c+vec3(.035,.13,.24)*exp(-abs(band)*10.);
        EMISSION=led;
        ALBEDO=led;
        ROUGHNESS=.46;
    }
}
