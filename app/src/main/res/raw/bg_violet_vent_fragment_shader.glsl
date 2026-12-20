precision highp float;
varying vec2 v_TexCoord;
uniform sampler2D u_ThemeMask;
// Inset screen, with the bevel, side step and bottom cutout in artwork pixels.
float panel(vec2 uv) {
    vec2 p = uv * vec2(1400.0,3100.0);
    float edge = min(min(p.x-91.0,1318.0-p.x),min(p.y-213.0,2806.0-p.y));
    edge = min(edge, p.x*1.2+p.y-443.0);
    edge = min(edge, max(1275.0-p.x,p.y-1471.0));
    edge = min(edge, max(abs(p.x-701.0)-319.0,2721.0-p.y));
    return smoothstep(0.0,4.0,edge);
}
uniform sampler2D u_Texture;
uniform float u_ShutterTime;
uniform float u_WaveIntensity;
uniform float u_WaveProgress;
uniform vec2 u_Tilt;
float packet(float t) {
    return smoothstep(-0.08,0.0,t)*(1.0-smoothstep(0.0,0.34,t));
}
void main() {
    vec2 uv = v_TexCoord;
    vec3 base = texture2D(u_Texture,uv).rgb;
    vec3 path = texture2D(u_ThemeMask,uv).rgb;
    float t = u_ShutterTime;
    float stripe = uv.y+0.45*uv.x;
    float current = packet(u_WaveProgress-0.68*path.b)*u_WaveIntensity;
    float wash = 0.0;
    if(t>=0.0 && t<2.2) {
        float fade = 1.0-smoothstep(1.82,2.2,t);
        current = max(current,packet(t-0.09-1.79*path.b)*fade);
        wash = smoothstep(0.14,0.57,t)*fade*(1.0-smoothstep(0.0,0.34,abs(stripe-1.24+0.48*t)));
    }
    vec2 tilt = clamp(u_Tilt*0.102,-1.0,1.0);
    float shine = (1.0-smoothstep(0.0,0.17,abs(stripe-0.72-dot(tilt,vec2(0.62,0.46)))))*min(1.0,length(tilt));
    // Leave room for the violet core even on the brightest terminals.
    vec3 glow = current * path.g * vec3(0.31,0.055,0.70);
    glow += (wash+shine)*vec3(0.29,0.105,0.61)*max(0.0,base.b-base.g);
    vec3 lit = base + (1.0-base)*glow;
    vec3 core = max(lit,vec3(0.94,0.68,1.0));
    lit = mix(lit,core,min(1.0,current*path.r));
    gl_FragColor = vec4(mix(base,lit,panel(uv)),1.0);
}
