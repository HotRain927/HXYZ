shader_type spatial;
varying vec3 unit;
void vertex(){unit=VERTEX/.12;}
void fragment(){
    vec3 n=normalize(unit);
    float seam=min(min(abs(n.x),abs(n.z)),abs(abs(n.y)-.64+.30*n.x*n.x));
    float f=max(.006,fwidth(seam));
    float band=smoothstep(.013-f,.013+f,seam);
    float dimple=sin(UV.x*804.25)*cos(UV.y*402.12);
    ALBEDO=mix(vec3(.021,.012,.009),vec3(.74,.166,.029)*(1.+.077*dimple),band);
    ROUGHNESS=.69+.06*dimple;
}
