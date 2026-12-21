precision highp float;
varying vec2 v_TexCoord;
uniform sampler2D u_Texture;
uniform float u_ShutterTime;
uniform float u_WaveIntensity;
uniform float u_WaveProgress;
uniform vec2 u_Tilt;

// Distance from the mullions in the original 1400 x 3100 frame.
float pane(vec2 p) {
    float side = min(min(p.x-264.0,734.0-p.x),abs(p.x-512.0)-12.0);
    float crossbar = min(abs(p.y-1045.0-0.32*p.x)-14.0,
                         abs(p.y-1578.0-0.096*p.x)-15.0);
    return smoothstep(1.0,22.0,min(side,crossbar));
}

void main() {
    vec2 uv = v_TexCoord;
    vec2 p = uv*vec2(1400.0,3100.0);
    float t = u_ShutterTime;
    float wind = u_WaveIntensity*(1.0-smoothstep(0.12,1.0,u_WaveProgress));
    float breeze = smoothstep(0.0,0.48,t)*(1.0-smoothstep(1.2,2.2,t));
    vec2 tilt = clamp(u_Tilt*0.102,-1.0,1.0);
    vec2 sampleUV = uv;
    if (p.y>930.0 && p.y<1610.0 && p.x<734.0 && p.x>264.0) {
        vec2 leaf = (p-vec2(384.0,1295.0))/330.0;
        float weight = pane(p)*smoothstep(0.07,0.83,length(leaf))
                     * smoothstep(930.0,970.0,p.y)*(1.0-smoothstep(1560.0,1610.0,p.y));
        float phase = 2.4*leaf.y+1.6*leaf.x;
        float bend = breeze*sin(4.3*t+phase)+wind*sin(7.0*u_WaveProgress+phase);
        sampleUV += weight*vec2(0.006*bend+0.003*tilt.x,0.002*leaf.x*bend);
    }
    vec3 ink = texture2D(u_Texture,sampleUV).rgb;
    float lit = smoothstep(0.16,0.60,ink.r-max(ink.b,ink.g)*0.55);
    // The glass catches the sun first, then the wall and the floor.
    float floorArea = smoothstep(0.692,0.715,uv.y);
    float wall = smoothstep(0.62,0.69,uv.x)*(1.0-floorArea);
    float arrival = t-0.32*wall-0.61*floorArea-0.18*uv.x;
    float sun = smoothstep(0.0,0.61,arrival)*(1.0-smoothstep(1.43,2.2,t));
    float axis = uv.x-0.36*uv.y;
    float reflection = 1.0-smoothstep(0.0,0.115,abs(axis-0.24-dot(tilt,vec2(0.44,0.25))));
    float warmth = 0.52*sun+0.38*reflection*min(1.0,length(tilt))+0.16*wind;
    vec3 light = mix(vec3(1.0,0.54,0.17),vec3(1.0,0.24,0.09),wall+floorArea);
    gl_FragColor = vec4(ink+(1.0-ink)*light*lit*warmth,1.0);
}
