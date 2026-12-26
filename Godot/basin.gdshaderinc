// The GLB shore atlas uses 14 samples per metre. B is the surface outline,
// G excludes decks and rocks, R is the filtered distance to those obstacles.
vec2 shore_coord(vec2 p){
    vec2 uv=p.x < -400. ? (p+vec2(485.,240.))*14.+vec2(1300.,0.) :
            (p.x > -52. ? (p+vec2(52.,215.))*14.+vec2(1870.,0.) : (p+vec2(140.,270.))*14.);
    return uv/vec2(2048.,1024.);
}
bool in_basin(vec2 p){
    return (p.x > -135. && p.x < -52. && p.y > -266. && p.y < -225.) ||
           (p.x > -485. && p.x < -449. && p.y > -239. && p.y < -183.) ||
           (p.x > -51.1 && p.x < -46.4 && p.y > -214.1 && p.y < -147.9);
}
float basin_depth(float shore_r){
    return .12+3.52*smoothstep(.0,.57,shore_r);
}
