shader_type spatial;
render_mode diffuse_burley,specular_schlick_ggx;
// One surface for all four pressed-steel rotors and nine twin tube fittings.
// COLOR.a contains part IDs, UV stores roughness and metalness.
uniform sampler2D micro : repeat_enable, filter_linear_mipmap;
instance uniform float classroom_power=1.;
const float bay=11.9/13.;
varying vec3 rest;

void vertex(){
    rest=VERTEX;
    if(COLOR.a>.25 && COLOR.a<.60){
        vec2 hub=vec2(VERTEX.x<0.?-2.:2.,VERTEX.z<2.?-.1:4.1);
        vec2 seed_scale=vec2(bay,1.);
        float seed=dot(MODEL_MATRIX[3].xyz,vec3(.037,.21,.13))+dot(hub,vec2(1.2,.7));
        // Integer revolutions over the default TIME rollover period.
        float hz=(18.+floor(fract(sin(seed)*431.)*9.))/30.;
        float a=TIME*TAU*hz+seed;
        mat2 turn=mat2(vec2(cos(a),sin(a)),vec2(-sin(a),cos(a)));
        VERTEX.xz=hub+turn*((VERTEX.xz-hub)*seed_scale)/seed_scale;
        NORMAL.xz=(turn*(NORMAL.xz/seed_scale))*seed_scale;
        NORMAL=normalize(NORMAL);
    }
}
void fragment(){
    vec2 grain=texture(micro,(rest.xz+vec2(.4,.9)*rest.y)*1.7).ra-.5;
    ALBEDO=COLOR.rgb;
    METALLIC=UV.y;
    ROUGHNESS=clamp(UV.x+.047*grain.x+.024*grain.y,.18,.72);
    if(COLOR.a>.65){
        ALBEDO=mix(vec3(.39,.408,.40),COLOR.rgb,classroom_power);
        EMISSION=vec3(1.,.981,.91)*1.29*classroom_power;
    }
}
