shader_type spatial;
render_mode diffuse_burley,specular_schlick_ggx;
uniform sampler2D micro : repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D floor_contact : repeat_disable, filter_linear_mipmap_anisotropic;
varying vec3 at_local;

void vertex() {
    at_local = VERTEX;
}

void fragment() {
    // Metre UVs from Blender. Keep the grid in register across separate wall panels.
    int id = int(UV2.x + 0.5);
    vec3 base = COLOR.rgb;
    vec4 grain = texture(micro, UV * 1.17);
    float scatter = grain.r - 0.5;
    float rough = COLOR.a;
    if (id >= 2 && id <= 4) {
        vec2 pitch = id == 2 ? vec2(.60,.326) : vec2(id == 3 ? .60 : .80);
        vec2 cell = UV / pitch;
        vec2 edge = (.5 - abs(fract(cell)-.5)) * pitch;
        vec2 pix = max(fwidth(UV),vec2(.0002));
        vec2 gap = 1.0-smoothstep(vec2(.001),pix*.62+.003,edge);
        gap *= min(vec2(1.),vec2(.006)/pix);
        float joint = max(gap.x,gap.y);
        float tint = fract(sin(dot(floor(cell),vec2(19.47,63.35)))*1492.3);
        base *= (1.0-.45*joint) * (.97+.043*tint);
        rough += .24*joint;
    }
    if (id <= 2 || id == 7) {
        float low = 1.0-smoothstep(.01,.58,at_local.y);
        float patina = texture(micro,UV*vec2(.65,.25)).g;
        base *= 1.0-low*(.068+.134*patina);
    }
    // UV2.y carries the mirror sign of the wing. Both wings use one AO map.
    vec3 west = vec3(at_local.x*UV2.y,at_local.yz);
    if (id == 3 || id == 4) {
        float ao = texture(floor_contact,west.xz/vec2(10.,16.)+.5).r;
        AO = mix(1.,ao,.77);
        AO_LIGHT_AFFECT = .51;
    }
    if (id == 12) {
        // The handset grip is polished. Leave the backplate and cord matte.
        vec3 d = vec3(abs(west.x+.14)-2.46,west.y-1.422,west.z+7.569)/vec3(.049,.122,.057);
        float grip = .34*(1.-smoothstep(.04,1.,dot(d,d)));
        rough -= .24*grip;
        base *= 1.-.07*grip;
    }
    if (id == 14) {
        float upper = smoothstep(.85,3.27,at_local.y);
        EMISSION = base*(.28+.22*upper);
    } else if (id == 15) {
        EMISSION = base*1.16;
    }
    METALLIC = id == 8 ? 1.0 : (id == 17 ? .59 : 0.);
    SPECULAR = .42;
    ALBEDO = base * (1.0+scatter*(id == 5 ? .13 : .052));
    ROUGHNESS = clamp(rough + .055*scatter+.064*(grain.a-.08),.16,.95);
}