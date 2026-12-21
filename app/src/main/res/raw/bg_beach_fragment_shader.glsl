precision highp float;
varying vec2 v_TexCoord;
uniform sampler2D u_Texture;
uniform vec2 u_Tilt;
uniform float u_ShutterTime;
uniform float u_WaveProgress;
uniform float u_WaveIntensity;

void main() {
    vec2 uv = v_TexCoord;
    vec3 base = texture2D(u_Texture,uv).rgb;
    float t = u_ShutterTime;
    float tilt = clamp(u_Tilt.x*0.102,-1.0,1.0);
    float reveal = smoothstep(0.0,0.32,t)*(1.0-smoothstep(1.28,2.2,t));
    float swell = u_WaveIntensity*(1.0-smoothstep(0.14,1.0,u_WaveProgress));
    float power = min(1.0,reveal+swell);
    float visibleInk = smoothstep(0.035,0.19,max(base.r,base.b));
    if (uv.y > 0.596 && (power > 0.0 || abs(tilt) > 0.001)) {
        // Keep the islands and the palm silhouettes anchored.
        float depth = uv.y-0.596;
        float shore = 0.12+1.98*depth;
        float water = smoothstep(0.0,0.018,depth)*smoothstep(shore-0.06,shore+0.02,uv.x)
                    * (1.0-smoothstep(0.87,0.935,uv.y))*visibleInk;
        float phase = max(t,0.0)*4.2+u_WaveProgress*8.0;
        float crest = sin(99.0*depth-8.0*uv.x-phase+0.8*sin(13.0*uv.x));
        float chop = sin(387.0*depth+17.0*uv.x-1.8*phase);
        vec2 flow = vec2(0.0035*chop, (0.001+0.019*depth)*crest+0.00065*chop);
        vec3 sea = texture2D(u_Texture,uv+flow*water*power).rgb;
        float axis = 0.729+depth*(0.34*tilt+0.09*chop);
        float glint = 1.0-smoothstep(0.0,0.023+depth*0.62,abs(uv.x-axis));
        float light = glint*(0.58+0.42*chop)*(power+0.5*abs(tilt));
        light += 0.32*power*smoothstep(0.72,1.0,crest)*smoothstep(0.18,0.65,sea.r);
        base = sea+(1.0-sea)*vec3(1.0,0.58,0.23)*water*light;
    } else if (reveal > 0.0) {
        vec2 delta = (uv-vec2(0.729,0.588))*vec2(1.0,2.21);
        float sun = 1.0-smoothstep(0.0,0.21,length(delta));
        base += (1.0-base)*vec3(0.86,0.49,0.10)*sun*reveal*visibleInk;
        // Extend the printed red/cyan offset briefly along the two sets of bars.
        float top = smoothstep(0.63,0.66,uv.x)*step(0.178,uv.y)*step(uv.y,0.279);
        float lower = smoothstep(0.75,0.78,uv.x)*step(0.451,uv.y)*step(uv.y,0.523);
        float slip = (top+lower)*(1.0-smoothstep(0.0,0.15,abs(t-1.39-0.09*lower)));
        if (slip > 0.0) {
            float shift = sin(floor(uv.y*161.0)*8.4)*0.008*slip;
            vec2 row = uv+vec2(shift,0.0);
            vec2 split = vec2(0.0025*slip,0.0);
            base = vec3(texture2D(u_Texture,row-split).r,texture2D(u_Texture,row+split).gb);
        }
    }
    gl_FragColor = vec4(base,1.0);
}
