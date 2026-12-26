// Short dispersing ring packets with independent birth times per cell.
vec2 impact(vec2 p){
    vec2 cell=floor(p);
    vec3 h=fract(cell.xyx*vec3(.1031,.1030,.0973));
    h+=dot(h,h.yzx+33.33);
    vec2 seed=fract((h.xx+h.yz)*h.zy);
    vec2 v=fract(p)-.35-.30*seed;
    float t=fract(TIME*(1.1+.64*seed.y)+seed.x*8.);
    float r=length(v);
    float wave=r-.31*sqrt(t);
    return v/max(r,.001)*sin(wave*145.)*exp(-abs(wave)*25.)*(1.-t)*smoothstep(.0,.09,t)*smoothstep(.0,.065,.35-r);
}
