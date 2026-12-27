precision mediump float;
varying vec2 v_TexCoord;
uniform vec2 u_Touch;
uniform vec2 u_Resolution;
uniform float u_Time;

void main() {
    vec2 p = v_TexCoord - u_Touch;
    p.y *= u_Resolution.y / max(1.0, u_Resolution.x);
    float t = u_Time;
    float r = length(p);
    float angle = atan(p.y, abs(p.x) + 0.0001);
    float flower = 0.35 * t * (1.0 + 0.10 * sin(5.0 * angle));
    float rim = 1.0 - smoothstep(0.001, 0.009, abs(r - flower));

    // Scatter ten petals, with a brief outward impulse followed by a fall.
    p -= vec2(0.059, 0.13 * t) * t;
    float spread = 1.0 - exp(-2.7 * t);
    float petals = 0.0;
    if (dot(p,p) < 0.16) {
        for (int i = 0; i < 10; i++) {
            float k = float(i);
            float a = k * 2.4 + t * 0.49;
            vec2 d = p - vec2(cos(a), sin(a)) * (0.12 + 0.022 * k) * spread;
            float spin = a + t * (1.6 + 0.22 * k);
            vec2 axis = vec2(cos(spin), sin(spin));
            vec2 q = vec2(dot(d, axis), dot(d, vec2(-axis.y, axis.x)));
            q.y = (q.y - 9.0 * q.x * q.x) * (1.8 + abs(sin(spin)));
            petals = max(petals, 1.0 - smoothstep(0.012, 0.016, length(q)));
        }
    }
    float alpha = max(0.49 * rim * (1.0 - smoothstep(0.0, 1.15, t)), 0.94 * petals);
    vec3 color = mix(vec3(1.0, 0.71, 0.33), vec3(1.0, 0.24, 0.47), petals);
    gl_FragColor = vec4(color, alpha * (1.0 - smoothstep(0.74, 2.0, t)));
}
