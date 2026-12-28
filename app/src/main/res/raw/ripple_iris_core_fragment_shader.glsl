precision mediump float;
varying vec2 v_TexCoord;
uniform vec2 u_Touch;
uniform vec2 u_Resolution;
uniform float u_Time;

void main() {
    vec2 p = v_TexCoord - u_Touch;
    p.y *= u_Resolution.y / max(1.0, u_Resolution.x);
    float r = length(p);
    float d = r - u_Time * 0.67;
    float cyan = 1.0 - smoothstep(0.001, 0.005, abs(d));
    float red = 1.0 - smoothstep(0.001, 0.005, abs(d + 0.009));
    float ticks = 0.0;
    if (r > 0.055 && abs(d + 0.031) < 0.017) {
        float angle = atan(p.y, p.x);
        float mark = smoothstep(0.84, 0.98, cos(48.0 * angle));
        float width = 0.006 + 0.009 * smoothstep(0.9, 1.0, cos(8.0 * angle));
        ticks = mark * (1.0 - smoothstep(width - 0.002, width, abs(d + 0.031)))
              * smoothstep(0.055, 0.13, r);
    }
    float halo = 1.0 - smoothstep(0.0, 0.036, abs(d));
    float fade = 1.0 - smoothstep(0.18, 2.0, u_Time);
    vec3 color = mix(vec3(0.19, 0.87, 0.98), vec3(1.0, 0.15, 0.19), red);
    gl_FragColor = vec4(mix(color, vec3(0.91), ticks),
                        fade * (0.69 * max(cyan, red) + 0.12 * halo + 0.72 * ticks));
}
