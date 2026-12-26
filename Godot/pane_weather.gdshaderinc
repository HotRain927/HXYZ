// RGB stores signed gradients (RG) and lens height (B). A stores drainage streaks.
uniform sampler2D beads : repeat_enable, filter_linear_mipmap;
uniform vec2 pane_water = vec2(0.0); // Residual film and active rain
uniform float dry_roughness = 0.104;
uniform float glass_ior = 1.52;
varying vec3 world_point;
varying vec3 world_face;
vec4 rain_detail(float distance_m, float exposure, float seconds) {
    float wet = exposure*pane_water.x*(1.0-smoothstep(4.0,14.0,distance_m));
    if(wet < .001 || abs(world_face.y)>.45) return vec4(0.);
    vec2 uv=vec2(dot(world_point.xz,vec2(.97,1.013)),world_point.y);
    vec4 still=textureLod(beads,uv*1.46+vec2(.13,.48),max(0.,log2(max(.01,distance_m)*1.15)));
    float run=0.;
    if(pane_water.y>.01) {
        float lod=max(0.,log2(max(.01,distance_m)*.74));
        vec4 moving=textureLod(beads,uv*vec2(1.26,.77)+vec2(.32,seconds*.125),lod);
        run=moving.a*pane_water.y;
    }
    return wet*vec4((still.rg-.5)*still.b,still.b,still.a*.52+run);
}
float dielectric_specular() {
    float a=(glass_ior-1.)/(glass_ior+1.);
    return clamp(a*a/.08,0.,1.);
}