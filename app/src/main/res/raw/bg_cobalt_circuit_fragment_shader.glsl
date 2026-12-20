precision highp float;
varying vec2 v_TexCoord;
uniform sampler2D u_Texture;
uniform float u_ShutterTime;
uniform float u_WaveIntensity;
uniform float u_WaveProgress;
uniform vec2 u_Tilt;

// Point-up hexagons measured on the 1400 x 3100 artwork.
float facet(vec2 p, vec2 center, float t, float delay) {
    vec2 d = abs(p-center);
    float edge = max(d.x, dot(d,vec2(0.5,0.8660254)));
    float age = t-delay;
    float pulse = smoothstep(0.0,0.17,age)*(1.0-smoothstep(0.17,0.62,age));
    return pulse*(1.0-smoothstep(302.0,311.0,edge))
         * (0.23+0.77*smoothstep(270.0,308.0,edge));
}

void main() {
    vec2 uv = v_TexCoord;
    vec3 ink = texture2D(u_Texture,uv).rgb;
    // Separate saturated cobalt from the cooler, muted metal tracks.
    float blue = smoothstep(0.045,0.24,ink.b-ink.g);
    float metal = smoothstep(0.12,0.39,ink.g)*(1.0-blue);
    float t = u_ShutterTime;
    float lift = 0.0;
    float sweep = 0.0;
    if (t >= 0.0 && t < 2.2) {
        vec2 p = uv*vec2(1400.0,3100.0);
        lift = facet(p,vec2(115.0,2514.0),t,0.0)
             + facet(p,vec2(990.0,3090.0),t,0.08)
             + facet(p,vec2(-29.0,959.0),t,0.42)
             + facet(p,vec2(292.0,400.0),t,0.64)
             + facet(p,vec2(1330.0,1039.0),t,0.93)
             + facet(p,vec2(1009.0,1598.0),t,1.18)
             + facet(p,vec2(1312.0,2532.0),t,1.52);
        // Follow the horizontal bars, with the return pass moving right.
        float y = abs(uv.y-0.75);
        float rise = abs(t-0.10-y-0.11*(1.0-uv.x));
        float back = abs(t-0.84-0.87*uv.y-0.12*uv.x);
        sweep = 1.0-smoothstep(0.0,0.17,min(rise,back));
    }
    vec2 tilt = clamp(u_Tilt*0.102,-1.0,1.0);
    float plane = uv.y+0.26*uv.x;
    float shine = 1.0-smoothstep(0.0,0.15,abs(plane-0.63-dot(tilt,vec2(0.5,0.46))));
    float motion = 1.0-smoothstep(0.0,0.16,abs(plane-1.65*u_WaveProgress+0.19));
    sweep += 0.55*shine*min(length(tilt),1.0)+0.65*motion*u_WaveIntensity;
    // Let the dark gaps and paper highlights keep their original contrast.
    vec3 light = vec3(0.065,0.32,0.94)*lift*blue
               + vec3(0.12,0.44,0.66)*sweep*metal
               + vec3(0.05,0.21,0.56)*sweep*blue;
    light *= 1.0-smoothstep(0.55,0.85,ink.r);
    gl_FragColor = vec4(ink+(1.0-ink)*min(light,vec3(1.0)),1.0);
}
