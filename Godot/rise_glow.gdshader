shader_type canvas_item;
render_mode unshaded, blend_add;

uniform float strength : hint_range(0.0, 1.0);
uniform vec2 center;
uniform vec2 scale_uv;

void fragment() {
    // World-space distances projected from the point between the wing roots.
    vec2 p = (UV - center) * scale_uv;
    float r = length(p);
    float angle = atan(p.y, p.x + 0.00001);
    float rays = 0.5 + 0.5 * sin(17.0*angle + 2.0*sin(7.0*angle));
    rays *= 0.55 + 0.45 * cos(29.0*angle - sin(11.0*angle));
    float core = exp(-3.6*r*r);
    float haze = exp(-1.28*r*r);
    float shafts = rays*rays * smoothstep(0.16,0.52,r) * exp(-1.55*r);
    vec3 light = vec3(1.0,0.69,0.21)*core*0.77
               + vec3(1.0,0.48,0.06)*(haze*0.39 + shafts*1.12);
    // The body and feathers occlude the rays, even when viewed from the side.
    float body = texture(TEXTURE, UV).a;
    COLOR = vec4(light, strength * (1.0-body));
}
