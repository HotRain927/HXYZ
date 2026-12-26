shader_type spatial;
render_mode cull_disabled, diffuse_burley;
uniform sampler2D ground: filter_nearest, repeat_disable;
uniform sampler2D terrain: filter_nearest, repeat_disable;
uniform vec4 season;
varying vec3 hue;
varying float visibility;
void vertex(){
    vec3 origin=MODEL_MATRIX[3].xyz;
    vec4 seed=INSTANCE_CUSTOM;
    float autumn=season.z/max(.001,season.x+season.z);
    float age=fract(seed.x+TIME*(.105+.078*seed.y));
    float fall=min(1.,age/mix(.87,.72,autumn));
    float turn=TAU*(seed.z+fall*mix(2.6,1.55,autumn));
    float phase=dot(origin.xz,vec2(.37,.19));
    vec2 sway=vec2(.55*sin(turn+phase),.43*cos(turn*1.5));
    vec2 p=origin.xz+fall*vec2(1.9,.76)+sway*mix(1.16,.81,autumn);
    vec2 map_uv=(p+vec2(560.,464.))/vec2(1024.,512.);
    vec2 shelter=textureLod(ground,map_uv,0.).rg;
    float floor_y=shelter.r*63.75;
    float height=textureLod(terrain,map_uv,0.).r;
    float rest_y=height>.001?(height*255.-1.)*.004+.011:.073;
    float resting=smoothstep(.89,1.,fall);
    float float_up=sin(phase+fall*TAU*4.)*.085*sin(PI*fall);
    vec3 pos=vec3(p.x,mix(origin.y,rest_y,fall)+float_up,p.y);
    float d=distance(pos,MAIN_CAM_INV_VIEW_MATRIX[3].xyz);
    visibility=(season.x+season.z)*step(floor_y,pos.y)*(1.-step(.79,shelter.g)*resting)*smoothstep(0.,.13,age)*(1.-smoothstep(.86,1.,age))*(1.-smoothstep(12.,31.,d));
    float size=mix(.041,.099,autumn)*(.77+.46*seed.w);
    float a=turn+.54*sin(TIME*2.+phase)*(1.-resting);
    vec2 xy=mat2(vec2(cos(a),sin(a)),vec2(-sin(a),cos(a)))*vec2(VERTEX.x*(.34+.41*abs(sin(turn*2.))),VERTEX.y);
    vec3 airborne=mat3(INV_VIEW_MATRIX)*vec3(xy,0.);
    VERTEX=pos-origin+mix(airborne,vec3(xy.x,0.,xy.y),resting)*size*visibility;
    NORMAL=normalize(mix(INV_VIEW_MATRIX[2].xyz,vec3(0.,1.,0.),resting)+vec3(.001,0.,0.));
    hue=mix(vec3(.94,.54,.61),mix(vec3(.54,.074,.012),vec3(.92,.5,.037),seed.w),autumn);
}
void fragment(){
    vec2 p=2.*UV-1.;
    float autumn=season.z/max(.001,season.x+season.z);
    float petal=(1.-p.y*p.y)*(.83-.38*p.y);
    float blade=.79*(1.-abs(p.y)*(.73+.27*abs(p.y)));
    float split_tip=(1.-autumn)*.24*(1.-smoothstep(0.,.28,abs(p.x)));
    if(visibility<.01 || abs(p.x)>mix(petal,blade,autumn) || p.y<(-1.+split_tip))discard;
    float spine=1.-smoothstep(.018,.071,abs(p.x+.053*sin(PI*p.y)));
    ALBEDO=hue*(.76+.22*UV.x+.22*spine*autumn+.19*(1.-autumn)*(1.-UV.y));
    ROUGHNESS=.8;
    BACKLIGHT=hue*.39;
}
