shader_type spatial;
uniform sampler2D pressing : hint_normal, filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D grain : repeat_enable, filter_linear_mipmap_anisotropic;
varying vec3 local;
void vertex() { local = VERTEX; }
void fragment() {
    float brush = texture(grain, local.xz * vec2(.87, 3.45)).r;
    float dist_to_post = length(vec2(abs(local.x) - .087, local.z));
    float occlusion = 1.0 - .38 * (1.0 - smoothstep(.014, .052, dist_to_post)) * (1.0 - smoothstep(.02,.05,local.y));
    ALBEDO = vec3(.56,.555,.54);
    METALLIC = .92;
    AO = occlusion;
    AO_LIGHT_AFFECT = .55;
    ROUGHNESS = clamp(.315 + .115 * (brush - .5), .24, .39);
    NORMAL_MAP = texture(pressing, UV).rgb;
    NORMAL_MAP_DEPTH = 1.0 - smoothstep(6.,19.,length(VERTEX));
    ANISOTROPY = .36;
    ANISOTROPY_FLOW = vec2(1.,0.);
}
