precision mediump float;
varying vec2 v_TexCoord;
uniform vec2 u_Touch;
uniform vec2 u_Resolution;
uniform float u_Time;

void main() {
    vec2 p = v_TexCoord - u_Touch;
    p.y *= u_Resolution.y / max(1.0, u_Resolution.x);
    float r = length(p);
    float age = u_Time - 1.36 * r;
    float rim = 1.0 - smoothstep(0.001, 0.007, abs(age));
    float glow = 1.0 - smoothstep(0.0, 0.071, abs(age));
    // Fold the angle into quadrants so the dashed scale has no seam.
    float angle = atan(abs(p.y), max(abs(p.x), 0.0001));
    float tick = abs(cos(32.0 * angle));
    float scale = smoothstep(0.40, 0.64, tick) * smoothstep(0.04, 0.12, r);
    float inner = scale * (1.0 - smoothstep(0.001, 0.006, abs(age - 0.085)));
    float fade = 1.0 - smoothstep(0.24, 2.0, u_Time);
    vec3 color = mix(vec3(0.98, 0.36, 0.06), vec3(1.0, 0.82, 0.41), rim);
    gl_FragColor = vec4(color, fade * (0.57 * rim + 0.22 * glow + 0.62 * inner));
}
