precision mediump float;
varying vec2 v_TexCoord;
uniform sampler2D u_Texture;
uniform float u_ShutterTime;
uniform float u_WaveIntensity;
uniform float u_WaveProgress;
uniform vec2 u_Tilt;

const float T_DECAY_END = 2.2;

float highlight(float angle) {
    float d = abs(angle);
    return 0.66 * (1.0 - smoothstep(0.0, 0.36, d))
         + 0.34 * (1.0 - smoothstep(0.0, 0.82, d));
}

void main() {
    vec3 base = texture2D(u_Texture, v_TexCoord).rgb;
    // The axis sits just beyond the right edge of the 1400 x 3100 plate.
    vec2 p = (vec2(1.043, 0.5) - v_TexCoord) * vec2(1.0, 2.214286);
    float angle = atan(p.y, p.x);
    float radius = length(p);
    float copper = smoothstep(0.045, 0.40, base.r - base.b);
    float gold = smoothstep(0.20, 0.51, base.g);
    float outer = smoothstep(0.43, 0.57, radius);

    float light = 0.0;
    float t = u_ShutterTime;
    if (t >= 0.0 && t < T_DECAY_END) {
        // Lead with the broad copper bands. The inner dial catches up later.
        float sweep = mix(-1.24, 1.62, t / T_DECAY_END);
        float envelope = smoothstep(0.0, 0.45, t) * (1.0 - smoothstep(1.61, T_DECAY_END, t));
        light = envelope * highlight(angle - sweep + 0.32 * (1.0 - outer));
    }
    vec2 tilt = clamp(u_Tilt * 0.102, -1.0, 1.0);
    light += 0.45 * min(length(tilt), 1.0) * highlight(angle - dot(tilt, vec2(0.84, 1.13)));
    float wave = abs(radius - 1.55 * u_WaveProgress);
    light += 0.66 * u_WaveIntensity * (1.0 - smoothstep(0.0, 0.18, wave));

    vec3 tint = mix(vec3(1.0, 0.51, 0.13), vec3(1.0, 0.86, 0.48), gold);
    gl_FragColor = vec4(base + (1.0 - base) * tint * copper * min(light, 0.94), 1.0);
}
