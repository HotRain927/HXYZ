shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
uniform bool flask=false;
varying vec3 p;
varying float side;
void vertex(){
    p=VERTEX;
    side=1.-abs(NORMAL.y);
}
void fragment(){
    if(flask){
        float band=1.-smoothstep(.008,.011,abs(p.y-1.029));
        float base=1.-smoothstep(.816,.819,p.y);
        float grip=smoothstep(.85,.856,p.y)*(1.-smoothstep(.945,.951,p.y));
        vec3 enamel=mix(vec3(.19,.46,.43),vec3(.04,.19,.18),grip);
        float steel=max(base,band);
        ALBEDO=mix(enamel,vec3(.62,.65,.63),steel);
        METALLIC=.14+.68*steel;
        ROUGHNESS=.24+.45*grip;
        CLEARCOAT=.4*(1.-grip);
        CLEARCOAT_ROUGHNESS=.18;
    }else{
        float t=p.y*TAU/.0035;
        float pages=sin(t)*(1.-smoothstep(.45,3.,fwidth(t)));
        float cover=abs(fract((p.y-.82)/.04)-.5);
        ALBEDO=vec3(.89,.805,.637)*(1.-side*(.09+.085*pages+.15*(1.-smoothstep(.055,.16,cover))));
        ROUGHNESS=.89;
        AO=.93;
    }
}
