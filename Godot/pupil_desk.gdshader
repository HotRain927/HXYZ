shader_type spatial;
render_mode diffuse_burley,specular_schlick_ggx;
uniform sampler2D micro : repeat_enable,filter_linear_mipmap_anisotropic;
uniform sampler2D veneer : repeat_enable,filter_linear_mipmap_anisotropic;
varying vec3 local;
varying vec2 grain_uv;
varying vec3 grain_u;
varying vec3 grain_v;
varying float top_face;
varying vec2 detail_uv;

void vertex() {
    local = VERTEX;
    // Translate the fine pattern per pupil without rotating the measured UVs.
    vec2 jitter = fract(MODEL_MATRIX[3].xz*vec2(.382,.617));
    detail_uv = UV*1.23 + jitter;
    grain_uv = UV/1.5 + jitter;
    grain_u = normalize(MODELVIEW_MATRIX[0].xyz);
    grain_v = normalize(MODELVIEW_MATRIX[2].xyz);
    top_face = max(NORMAL.y,0.);

}

float touch(vec3 delta, vec3 radius) {
    vec3 d = delta/radius;
    return 1.0-smoothstep(.04,1.,dot(d,d));
}

void fragment() {
    vec4 grain = texture(micro,detail_uv);
    float code = COLOR.a;
    bool worktop = code < .20;
    float r = worktop ? .42 : (code < .4 ? .60 : (code < .6 ? .5 : (code < .8 ? .48 : .35)));
    float scuff = grain.r-.5;
    float contact = 0.;
    float value = 1.;
    // The shared veneer scan stores grain / roughness / normal X / normal Y.
    // Coordinates are metric. Only translate each board, keeping its grain axis.
    if (worktop || (code > .4 && code < .6)) {
        vec4 wood = texture(veneer,grain_uv);
        value = .63+.74*wood.r;
        r += .74*(wood.g-.45);
        vec2 tilt = (wood.ba-.502)*vec2(.56,-.56);
        NORMAL = normalize(NORMAL+(grain_u*tilt.x+grain_v*tilt.y)*top_face);
        if (worktop && local.y > .60) {
            float tray = 1.-smoothstep(.097,.106,abs(local.z));
            tray *= 1.-smoothstep(.005,.009,abs(local.x+.188));
            tray *= smoothstep(.770,.773,local.y)*(1.-smoothstep(.774,.779,local.y));
            value *= 1.-.24*tray;
            AO = 1.-.26*tray;
        }
    }
    if (code > .6 && code < .8 && local.y > .418 && local.x < .21) {
        float lip = local.y > .583 ? .201 : .148;
        float inside = (1.-smoothstep(.296,.305,abs(local.z)))*(1.-smoothstep(lip-.27,lip,local.x));
        AO = 1.-.72*inside;
        AO_LIGHT_AFFECT = .44;
    }
    if (worktop) {
        // Same contact patches as ClassKit/material_spec.json, Blender Y = -Z.
        if (local.y > .60) {
            contact = .32*touch(local-vec3(.205,.779,-.158),vec3(.082,.018,.109))
                    + .22*touch(local-vec3(.195,.779,.165),vec3(.077,.018,.104));
        } else {
            contact = .30*touch(local-vec3(.464,.464,-.012),vec3(.127,.014,.15));
        }
        contact *= clamp(.92+.35*scuff,.72,1.);
        CLEARCOAT = .14;
        CLEARCOAT_ROUGHNESS = .30-.12*contact;
    }
    ALBEDO = COLOR.rgb*value*(1.+.028*scuff-.065*contact);
    ROUGHNESS = clamp(r+.045*scuff+.072*(grain.a-.08)-.21*contact,.26,.72);
    METALLIC = code > .8 ? 1. : 0.;
    SPECULAR = .41;
}
