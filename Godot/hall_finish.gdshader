shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
uniform vec4 tint : source_color;
uniform sampler2D noise_map : repeat_enable,filter_linear_mipmap;
uniform sampler2D micro : repeat_enable,filter_linear_mipmap;
uniform sampler2D wood_map : repeat_enable,filter_linear_mipmap_anisotropic;
uniform int finish : hint_enum("Porcelain","Glaze","Oak","Plastic","Cabinet","Label");
varying vec3 local;
varying vec3 axis;
varying float variation;

void vertex() {
    local = VERTEX;
    axis = abs(NORMAL);
    // Keep the wood grain and colour attached to each separate desk.
    float seed = floor(local.x/1.08 + 0.5) + dot(MODEL_MATRIX[3].xyz, vec3(.72,.38,.23));
    variation = fract(sin(seed*12.732)*3127.17);
}

void fragment() {
    vec3 base = tint.rgb;
    if (finish == 0) {
        // Joint strips already exist in the mesh. Sample only mottling here.
        vec3 noise = texture(noise_map, local.xz*.56).rgb - .5;
        vec2 edge = abs(vec2(local.x,local.z+4.48) - round(vec2(local.x,local.z+4.48)));
        float grout = (1.0-smoothstep(.001,.008,min(edge.x,edge.y)))*(1.-smoothstep(.003,.018,length(fwidth(local.xz))));
        vec4 tile=texture(micro,local.xz*.96);
        float cabinet = (1.0-smoothstep(1.53,1.82,abs(local.x)))*smoothstep(-4.98,-4.49,local.z);
        float storage = 1.0-smoothstep(-7.42,-7.02,local.z);
        ALBEDO = base*(1.0 + dot(noise, vec3(.09,.14,.06)) - grout*.09);
        AO = 1.0-.57*max(cabinet, storage);
        ROUGHNESS = .315 + .11*noise.g + .06*noise.b + .14*grout+.12*(tile.r-.5)+.18*tile.a;
        SPECULAR = .52;
        CLEARCOAT = .095;
        CLEARCOAT_ROUGHNESS = .32;
    } else if (finish == 1) {
        float ripple = texture(noise_map,local.xy*.8).g-.5;
        ALBEDO = base*(1.0+.04*ripple);
        ROUGHNESS = .21+.08*ripple;
        AO = .69+.31*smoothstep(.0,.22,local.y);
        CLEARCOAT = .36;
        CLEARCOAT_ROUGHNESS = .17;
    } else if (finish == 2) {
        vec2 uv = axis.x>.6 ? local.yz : (axis.y>.6 ? local.xz : local.xy);
        vec4 grain = texture(wood_map, uv.yx/1.5+variation);
        float recess = smoothstep(-4.78,-4.26,local.z)*(1.0-smoothstep(.76,.81,local.y));
        ALBEDO = base*(.59+.75*grain.r+.07*variation)*(1.0-.25*recess);
        AO = 1.0-.48*recess;
        ROUGHNESS = grain.g;
    } else if (finish == 3) {
        float rim = smoothstep(.5,.96,1.0-abs(dot(NORMAL,VIEW)));
        float depth = smoothstep(-7.82,-7.2,local.z);
        ALBEDO = base*(.93+.08*depth+.15*rim+.06*sin(8.1*local.x));
        ROUGHNESS = .36 + .09*(texture(micro,local.xy/.35).r-.5);
        SPECULAR = .47;
        CLEARCOAT = .14;
        CLEARCOAT_ROUGHNESS = .18;
        AO = .68+.32*depth;
    } else if (finish == 4) {
        // Pressed border in the enamel of the existing fire cabinet.
        vec2 edge=vec2(.33,.558)-abs(local.xy-vec2(3.99,.8));
        float d=min(edge.x,edge.y);
        float seam=1.-smoothstep(.004,.008+fwidth(d),abs(d-.032));
        float bevel=1.-smoothstep(.004,.009+fwidth(d),abs(d-.043));
        ALBEDO=base*(1.-.58*seam+.22*bevel);
        ROUGHNESS=.32+.29*seam;
        METALLIC=.19;
        CLEARCOAT=.37;
        CLEARCOAT_ROUGHNESS=.22;
    } else {
        // Two rows of label holders. Leave the inserts unnumbered.
        float y=abs(mod(local.y-.158+.1905,.381)-.1905);
        float insert=(1.-smoothstep(.021,.023+fwidth(y),y))*axis.z;
        ALBEDO=mix(base,vec3(.83,.79,.65),insert);
        ROUGHNESS=.33+.41*insert;
        METALLIC=.26*(1.-insert);
    }
}
