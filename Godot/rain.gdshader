shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
uniform sampler2D ground: repeat_disable, filter_nearest;
uniform float intensity;
uniform float snow;
uniform float night;
uniform vec3 eye_velocity;
uniform vec3 sun_axis=vec3(0.,1.,0.);
uniform float daylight=1.;
varying flat float flake;
varying flat float alpha;
varying flat float shape;
varying flat float near_detail;
varying flat float sheen;
varying flat float splash;

void vertex(){
    vec4 rnd=INSTANCE_CUSTOM;
    // All trajectories are world anchored. Vary the population, never TIME's
    // multiplier, when the shower strengthens or the season changes.
    flake=step(.0001+.9998*fract(29.*rnd.x+11.*rnd.y),snow);
    float local_layer=step(.82,fract(17.7*rnd.z+6.1*rnd.y));
    float span=mix(36.,14.,local_layer);
    float height=mix(28.,14.,local_layer);
    float grain=fract(rnd.z*87.13+rnd.x*41.91);
    shape=fract(rnd.y*23.75+rnd.z*91.69);
    float phase=TAU*shape;
    float mass=clamp(.68*grain+.32*rnd.w,0.,1.);
    // Finer drops and loose snow aggregates have slower terminal speeds.
    float speed=mix(3.6+5.65*sqrt(mass),.43+1.04*(1.-grain)+.19*shape,flake);
    float wobble=TIME*(1.22+1.95*grain)+phase;
    float lift=flake*(.073*sin(wobble)+.052*sin(.87*TIME+phase));
    float y0=rnd.y*height-TIME*speed+lift;
    vec2 axis=vec2(.927,.375);
    vec2 crosswind=vec2(-axis.y,axis.x);
    float gust=.81*TIME+1.35*rnd.z;
    float eddy=1.68*TIME+phase;
    float drift=mix(.95+.46*grain,.41+.37*shape,flake);
    vec2 raw=rnd.xz*span+axis*(TIME*drift-.49*cos(gust));
    raw+=crosswind*(.092*sin(eddy)+flake*.27*sin(wobble));
    raw+=axis*flake*.11*cos(wobble*.74);
    vec3 eye=CAMERA_POSITION_WORLD;
    vec2 delta=mod(raw-eye.xz+.5*span,span)-.5*span;
    vec2 xz=eye.xz+delta;
    float dy=mod(y0-eye.y+height*.5,height)-height*.5;
    float dist=length(vec3(delta,dy));
    float edge=max(length(delta)/(.5*span),abs(dy)/(.5*height));
    alpha=(1.-smoothstep(.70,1.,edge))*smoothstep(.23,1.02,dist);
    alpha*=smoothstep(-.001,.052,intensity-rnd.w);
    vec3 pos=vec3(xz.x,eye.y+dy,xz.y);
    vec2 shelter=textureLod(ground,(xz+vec2(560.,464.))/vec2(1024.,512.),0.).rg;
    float roof=shelter.r*63.75;
    splash=0.;
    vec3 view_ray=(pos-eye)/max(dist,.001);
    float backlit=max(dot(view_ray,sun_axis),0.);
    sheen=.10+.56*daylight+.13*(1.-night)+.24*backlit*backlit*daylight;
    near_detail=1.-smoothstep(1.6,5.,dist);
    if(flake>.5){
        // The plate tips out of view as it turns, catching sky light on its broad face.
        float spin=TAU*grain+TIME*(.81+2.21*shape);
        vec2 ax=vec2(cos(spin),sin(spin));
        float facing=.38+.62*abs(sin(wobble+cos(gust)));
        vec2 xy=mat2(ax,vec2(-ax.y,ax.x))*vec2(VERTEX.x,VERTEX.y*facing);
        float diameter=.009+.026*grain*grain+.0016*dist;
        vec3 offset=mat3(INV_VIEW_MATRIX)*vec3(xy*diameter,0.);
        pos+=offset;
        alpha*=smoothstep(.038,.105,eye.y+dy-roof)*(.44+.42*facing)*(.71+.29*grain);
    }else{
        // Relative velocity sets the direction and shutter length, even on a
        // strafing camera. The centre still follows the world-space trajectory.
        vec2 wind=axis*(drift+.397*sin(gust))+crosswind*(.155*cos(eddy));
        vec3 velocity=vec3(wind.x,-speed,wind.y)-eye_velocity;
        vec3 right=cross(velocity,view_ray);
        right=normalize(right+INV_VIEW_MATRIX[0].xyz*.0001);
        float shutter=.0085+.0048*shape;
        float width=.0023+.0037*mass;
        float filtered=max(width,dist*.00148);
        float above=eye.y+dy-roof;
        float extent=abs(velocity.y)*shutter*.5;
        // Reuse the same falling drop for a brief rebound on exposed paving.
        // The lookup encodes the highest shelter and the walking surface.
        float surface=round(shelter.g*8.5);
        float elapsed=(.058-pos.y)/speed;
        if(elapsed>0. && elapsed<.125 && dist<6. && mass>.37 && roof<.1 &&
           (surface==0. || surface==1. || surface==3. || surface==6.)){
            splash=1.;
            float launch=.36+.25*mass;
            float rise=elapsed*(launch-4.905*elapsed);
            pos.y=.058+rise;
            vec2 scatter=vec2(cos(phase),sin(phase))*(.36+.42*grain);
            pos.xz+=(scatter-wind)*elapsed;
            pos+=mat3(INV_VIEW_MATRIX)*vec3(VERTEX.xy*vec2(.011,.017),0.);
            alpha*=smoothstep(.0,.009,rise)*(1.-smoothstep(3.,6.,dist))*(.45+.55*intensity);
        }else{
            alpha*=smoothstep(.035+extent,.095+extent,above);
            alpha*=mix(.59,1.,mass)*sqrt(width/filtered);
            pos+=right*VERTEX.x*filtered-velocity*VERTEX.y*shutter;
        }
    }
    POSITION=alpha>.001?PROJECTION_MATRIX*VIEW_MATRIX*vec4(pos,1.):vec4(2.,2.,2.,1.);
}
void fragment(){
    vec2 p=2.*UV-1.;
    if(flake>.5){
        float radius=length(p);
        float mask=1.-smoothstep(.15,.98,radius);
        if(near_detail>.001){
            vec2 a=p/max(.001,radius);
            float lobes=abs(a.x*(4.*a.x*a.x-3.));
            float rim=.56+.30*lobes+.09*sin(9.*p.y+shape*TAU);
            mask=mix(mask,1.-smoothstep(.22,rim,radius),near_detail*.78);
        }
        ALBEDO=vec3(.87,.93,1.)*sheen;
        ALPHA=alpha*mask;
    }else if(splash>.5){
        ALBEDO=vec3(.85,.92,1.)*sheen;
        ALPHA=alpha*.51*(1.-smoothstep(.08,.93,length(p)));
    }else{
        // A faint exposure trail and a bright rounded leading edge.
        float width=abs(p.x);
        float thread=(1.-smoothstep(.0,.94,width))*smoothstep(.0,.22,UV.y)*(1.-smoothstep(.84,1.,UV.y));
        float bead=1.-smoothstep(.08,.94,length(vec2(p.x,(UV.y-.83)*7.4)));
        ALBEDO=vec3(.72,.83,.96)*sheen*(.96+.36*bead);
        ALPHA=alpha*(thread*(.17+.18*UV.y)+bead*(.13+.21*near_detail));
    }
}
