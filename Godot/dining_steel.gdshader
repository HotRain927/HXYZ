shader_type spatial;
uniform sampler2D masks : repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D response : repeat_disable, filter_linear_mipmap_anisotropic;
void fragment(){
    vec3 wear=texture(masks,UV).rgb;
    vec2 baked=texture(response,UV2).rg;
    float r=clamp(baked.g,.23,.41);
    ALBEDO=vec3(.57,.561,.538);
    AO=mix(.26,1.,baked.r);
    AO_LIGHT_AFFECT=.66;
    METALLIC=.94;
    ROUGHNESS=clamp(r+.13*(wear.r-.5)+.04*wear.g+.035*wear.b,.19,.48);
    ANISOTROPY=.38;
    ANISOTROPY_FLOW=vec2(1.,0.);
}
