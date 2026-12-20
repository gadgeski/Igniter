precision highp float;
varying vec2 v_TexCoord;
uniform vec2 u_Touch;
uniform vec2 u_Resolution;
uniform float u_Time;

float ring(vec2 delta, float radius) {
    vec2 p = abs(delta);
    float edge = max(p.x,dot(p,vec2(0.5,0.8660254)));
    return 1.0-smoothstep(0.001,0.006,abs(edge-radius));
}

void main() {
    vec2 d = v_TexCoord-u_Touch;
    d.y *= u_Resolution.y/max(u_Resolution.x,1.0);
    float radius = 0.012+0.75*u_Time;
    // Match the cyan left edge and red right edge of the printed tracks.
    vec2 offset = vec2(0.0045,0.0);
    float cyan = ring(d+offset,radius);
    float red = ring(d-offset,radius);
    float tail = ring(d,radius*0.81);
    vec3 color = mix(vec3(0.12,0.32,0.98),vec3(0.12,0.94,1.0),cyan);
    color = mix(color,vec3(1.0,0.19,0.14),red);
    color = mix(color,vec3(0.83,0.97,1.0),min(red,cyan));
    float alpha = max(max(0.82*cyan,0.65*red),0.33*tail);
    gl_FragColor = vec4(color,alpha*(1.0-smoothstep(0.08,1.85,u_Time)));
}
