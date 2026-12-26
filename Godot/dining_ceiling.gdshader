shader_type spatial;
render_mode cull_disabled;
varying vec3 world;
uniform float daylight = 1.;
void vertex(){ world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz; }
void fragment(){
    float north=-world.z;
    float x=abs(world.x);
    vec2 uv=(vec2(x,north)-vec2(27.,283.))/.15;
    vec2 fw=max(fwidth(uv),vec2(.001));
    vec2 edge=abs(fract(uv+.5)-.5);
    vec2 lin=1.-smoothstep(.045-fw*.51,.045+fw*.51,edge);
    float joint=mix(max(lin.x,lin.y),.172,smoothstep(.25,1.,max(fw.x,fw.y)));
    float glass=x<34.?287.72:286.73;
    float indoor=smoothstep(glass-.1,glass+.1,north);
    float beam=min(abs(north-290.5),abs(north-299.));
    float contact=mix(.65,1.,smoothstep(.19,.71,beam));
    // Approximate reflected fill from the bright floor, strongest near the windows.
    float window=1.-smoothstep(glass,glass+12.,north);
    float fill=(.058+daylight*(.088+.092*window))*indoor;
    ALBEDO=mix(vec3(.79,.8,.77),vec3(.39,.4,.38),indoor*joint)*contact;
    EMISSION=ALBEDO*fill;
    ROUGHNESS=.79;
}
