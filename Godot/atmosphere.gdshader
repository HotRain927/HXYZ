shader_type sky;

// Hemispherical transport in linear data channels, baked in Bake/clouds.cpp.
// R opacity, G sunlit fraction and B altitude, both premultiplied.
uniform highp sampler2D clouds : repeat_enable, filter_linear_mipmap;
uniform highp sampler2D nimbus : repeat_enable, filter_linear_mipmap;
uniform highp sampler2D field : repeat_enable, filter_linear_mipmap;
uniform float storm;
uniform vec4 season=vec4(0.,1.,0.,0.);
uniform float drift;
uniform vec3 period=vec3(0.);

vec3 transport(vec3 ray) {
    vec2 wind=vec2(sin(TAU*drift),.57*(cos(TAU*drift)-1.))*.30;
    vec3 d=normalize(ray+vec3(wind.x,0.,wind.y)*max(ray.y,0.));
    highp float azimuth=atan(d.z,abs(d.x)<.000001 ? .000001 : d.x)/TAU+.5;
    float elevation=asin(clamp(d.y,.00072,.999999))*(2./PI);
    float lod=AT_CUBEMAP_PASS ? 1.8 : smoothstep(.77,1.,d.y)*1.1;
    vec2 uv=vec2(azimuth,clamp(elevation,.001,.998));
    vec3 sunlit=textureLod(clouds,uv,lod).rgb;
    if(storm<.001) return sunlit;
    vec3 bank=textureLod(nimbus,uv,lod).rgb;
    return mix(sunlit,bank,smoothstep(.0,.75,storm));
}

void sky(){
    vec3 d=EYEDIR;
    float y=max(d.y,0.);
    highp float mu=clamp(dot(d,LIGHT0_DIRECTION),-1.,1.);
    float forward=max(mu,0.);

    // Optical depth grows gradually towards the horizon.
    float path=1./sqrt(.012+y*y);
    vec3 depth=vec3(.132,.216,.342)*path;
    vec3 haze=(1.-exp(-depth))*(.92+.08*mu*mu);
    vec3 air=mix(vec3(.028,.105,.252),vec3(.97,1.02,1.08),haze*haze);
    float aureole=.011/pow(1.014-mu,1.13);
    air+=vec3(1.,.91,.78)*(aureole+.17*pow(forward,9.));
    vec2 plane=d.xz/(y+.105);
    vec2 cirrus=mat2(vec2(.072,.055),vec2(-.114,.138))*plane;
    vec2 advect=vec2(drift,0.);
    vec2 curl=texture(field,plane*.078+advect).rg-.5;
    float high=texture(field,cirrus+curl*.052+advect).r;
    high=.71*high+.29*texture(field,cirrus*3.1+advect+curl*.075).g;
    float veil=smoothstep(.47,.86,high)*smoothstep(.025,.29,y);
    air=mix(air,vec3(1.14,1.26,1.47),.105*veil);
    vec3 c=transport(d);
    // The cloud base receives blue skylight. Sunlit tops and the silver
    // lining contribute separately, so dense undersides retain their shape.
    float clarity=smoothstep(.015,.345,y);
    vec3 light=vec3(.228,.294,.402)*c.r+vec3(.91,.861,.79)*c.g+vec3(.52,.50,.47)*c.b;
    float rim=pow(forward,26.)*c.g*(1.-.67*c.r);
    light+=vec3(1.,.94,.82)*(2.4*rim+.10*c.g);
    float opacity=smoothstep(.017,.14,y)*mix(.54,1.,clarity);
    light=mix(vec3(.76,.858,.97)*c.r,light,.12+.88*clarity);
    // Increase the visible cloud bank before the stratus closes in.
    float build=storm*(1.-storm);
    opacity*=1.+build*.62*(1.-c.r);
    air=air*(1.-opacity*c.r)+opacity*light;
    air*=1.-.55*build*c.r;
    // The direct disc fades behind thick stratus before the broad halo.
    float opaque=smoothstep(.18,.96,storm);
    highp float disk=smoothstep(.999976,.999997,mu)*(1.-opaque);
    air+=vec3(.084,.079,.068)*rim*(1.-opaque)*clarity;
    air+=vec3(1.,.95,.86)*(19.*disk+1.45*pow(forward,2110.))*(1.-c.r*.995)*(1.-veil*.5);
    if(storm>.0001){
        vec2 low=plane*.106+advect+curl*.046;
        float stratus=.59*texture(field,low).r+.27*texture(field,low*2.84).g+.14*texture(field,low*7.2).r;
        vec3 rain=mix(vec3(.62,.68,.755),vec3(.14,.179,.232),smoothstep(.0,.55,y));
        float underside=clamp(c.r-c.g,.0,1.)*clarity;
        rain*=1.42-.94*stratus+.25*(c.g-.61*c.r)*clarity;
        rain*=mix(vec3(1.),vec3(.875,.903,.951),underside);
        rain+=vec3(.128,.132,.138)*pow(forward,6.)*(1.-.86*c.r);
        rain*=clamp(1.09+.48*c.g+.22*c.b-.5*c.r,.58,1.28);
        air=mix(air,rain,smoothstep(.12,.96,storm));
    }
    vec3 ground=mix(vec3(.108,.119,.103),vec3(.069,.083,.088),storm);
    float low=period.x+period.y;
    if(low>.0){
        float horizon=exp(-4.6*y);
        vec3 amber=mix(vec3(1.36,.66,.31),vec3(1.46,.38,.14),period.y/low);
        vec3 twilight=mix(vec3(.035,.078,.194),vec3(.42,.26,.32),horizon);
        twilight+=amber*(.38+1.28*pow(forward,5.))*horizon;
        vec3 sunset_cloud=vec3(.11,.087,.135)*c.r+amber*(.15+.86*forward)*(.54*c.g+.39*c.b);
        twilight=twilight*(1.-opacity*c.r)+opacity*sunset_cloud;
        twilight+=amber*(18.*disk+1.55*pow(forward,420.)+.64*pow(forward,45.))*(1.-c.r);
        // West field at dusk: low amber light on cloud edges underneath cooler banks.
        float dusk=period.y/max(low,.0001);
        float facing=.18+.82*pow(forward,2.8);
        float belt=exp(-pow(abs(y-.094)/.154,2.));
        float ripples=texture(field,vec2(plane.x*.14,plane.y*.21)+advect).g;
        float warm_edge=clamp(c.g+.7*c.b+.25*ripples,0.,1.);
        vec3 afterglow=vec3(1.72,.34,.072)*belt*(.28+warm_edge);
        afterglow+=vec3(.54,.082,.13)*exp(-pow(abs(y-.243)/.155,2.))*warm_edge;
        twilight*=mix(vec3(1.),vec3(.73,.64,.95),dusk*smoothstep(.16,.51,y));
        twilight+=dusk*facing*afterglow*(1.-.52*c.r);
        air=mix(air,mix(twilight,air*.59,storm),low);
        ground*=1.-.48*low;
    }
    if(period.z>.0){
        vec3 dark=mix(vec3(.036,.061,.114),vec3(.0024,.006,.024),smoothstep(.0,.58,y));
        vec2 uv=d.xz/(1.+y)*330.;
        vec2 cell=floor(uv);
        vec3 hash=fract(cell.xyx*vec3(.113,.127,.1031));
        hash+=dot(hash,hash.yzx+33.33);
        hash=fract((hash.xxy+hash.yzz)*hash.zyx);
        float stars=smoothstep(.983,1.,hash.z)*(1.-smoothstep(.0,.22,length(fract(uv)-.19-.62*hash.xy)));
        float moon=smoothstep(.99988,.99993,mu);
        dark+=(vec3(.72,.82,1.)*(.54*stars*smoothstep(.09,.53,y)+moon*3.6+.28*pow(forward,390.)+.075*pow(forward,38.)))*(1.-storm);
        float veil_n=clamp(opacity*c.r+storm*.7,0.,1.);
        dark=mix(dark,vec3(.018,.031,.056)*(.56+.78*c.g+.27*c.b),veil_n);
        air=mix(air,dark*1.26,period.z);
        ground=mix(ground,vec3(.006,.011,.019),period.z);
    }
    vec3 grade=vec3(1.)+season.x*vec3(.022,.047,.014)+season.z*vec3(.12,.02,-.08)+season.w*vec3(-.046,.012,.11);
    COLOR=mix(ground,air,smoothstep(-.085,.008,d.y))*mix(grade,vec3(1.),period.z);
}
