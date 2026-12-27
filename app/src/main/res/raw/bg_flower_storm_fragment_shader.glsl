precision mediump float;
varying vec2 v_TexCoord;
uniform sampler2D u_Texture;
uniform float u_ShutterTime;
uniform float u_WaveIntensity;
uniform float u_WaveProgress;
uniform vec2 u_Tilt;

const float T_DECAY_END = 2.2;

// A moving grid keeps the cost independent of the number of falling petals.
vec4 petals(vec2 p, float t, float seed) {
    vec2 grid = p * vec2(5.0, 4.0) - vec2(0.69, 1.14) * t + seed;
    vec2 id = floor(grid);
    float k = fract(dot(id, vec2(0.618, 0.347)) + seed);
    float phase = 6.283 * k + t * (2.7 + k);
    vec2 d = fract(grid) - 0.5;
    d -= vec2(0.21 * sin(phase), 0.58 * (fract(k * 7.3) - 0.5));
    d.y *= 1.25;
    vec2 axis = vec2(cos(phase), sin(phase));
    vec2 q = vec2(dot(d, axis), dot(d, vec2(-axis.y, axis.x)));
    q.y += 0.014 * cos(phase) - 2.4 * q.x * q.x;
    q.y *= 1.7 + 2.4 * abs(sin(phase * 1.3));
    float size = 0.036 + 0.063 * k;
    float shape = 1.0 - smoothstep(size - 0.009, size + 0.009, length(q));
    return vec4(mix(vec3(0.88, 0.07, 0.26), vec3(1.0, 0.64, 0.62), k), shape);
}

void main() {
    vec2 uv = v_TexCoord;
    vec3 base = texture2D(u_Texture, uv).rgb;
    float pigment = smoothstep(0.08, 0.54, base.r - base.b * 0.7);
    vec2 tilt = clamp(u_Tilt * 0.102, -1.0, 1.0);
    float drift = uv.y - 0.19 * uv.x;
    float shine = min(length(tilt), 1.0) * (1.0 - smoothstep(0.0, 0.15,
                  abs(drift - 0.41 - dot(tilt, vec2(0.23, 0.28)))));
    float motion = 1.0 - smoothstep(0.0, 0.16, abs(drift - u_WaveProgress));
    float light = 0.48 * shine + 0.43 * motion * u_WaveIntensity;
    float t = u_ShutterTime;
    if (t >= 0.0 && t < T_DECAY_END) {
        float fade = smoothstep(0.0, 0.42, t) * (1.0 - smoothstep(1.46, T_DECAY_END, t));
        float gust = 1.0 - smoothstep(0.06, 0.36, abs(uv.y - 0.34 - 0.25 * t));
        light += fade * (0.27 + 0.62 * gust);
        if (gust > 0.0 && uv.y > 0.30) {
            vec2 p = uv * vec2(1.0, 2.214286);
            vec4 farPetal = petals(p * 1.46, t, 0.73);
            vec4 nearPetal = petals(p, t, 0.12);
            float wind = fade * gust * smoothstep(0.30, 0.40, uv.y);
            base = mix(base, farPetal.rgb, 0.68 * wind * farPetal.a);
            base = mix(base, nearPetal.rgb, wind * nearPetal.a);
        }
    }
    vec3 tint = mix(vec3(1.0, 0.38, 0.57), vec3(1.0, 0.91, 0.39), smoothstep(0.36, 0.64, base.g));
    gl_FragColor = vec4(base + (1.0 - base) * tint * pigment * min(light, 0.93), 1.0);
}
