precision mediump float;
varying vec2 v_TexCoord;
uniform sampler2D u_Texture;
uniform sampler2D u_ThemeMask;
uniform float u_ShutterTime;
uniform vec2 u_Tilt;
uniform float u_WaveIntensity;
uniform float u_WaveProgress;

const float T_DECAY_END = 2.2;

float pulse(float age, float tail) {
    return smoothstep(-0.07, 0.045, age) * (1.0 - smoothstep(0.045, tail, age));
}

void main() {
    vec2 uv = v_TexCoord;
    vec3 base = texture2D(u_Texture, uv).rgb;
    // R: cell/trace, G: bloom, B: ignition time divided by two.
    vec3 mask = texture2D(u_ThemeMask, uv).rgb;
    float delay = 2.0 * mask.b;
    float t = u_ShutterTime;
    float energy = 0.0;
    if (t >= 0.0) {
        float sweep = pulse(t - delay, mix(0.52, 0.23, smoothstep(0.65, 0.8, delay)));
        float side = smoothstep(0.25, 0.75, uv.x);
        float echo = pulse(t - 1.38 - 0.26 * side, 0.52);
        energy = (sweep + 0.38 * echo * (1.0 - smoothstep(0.52, 0.75, delay)))
               * smoothstep(0.0, 0.1, t) * (1.0 - smoothstep(1.86, T_DECAY_END, t));
    }
    vec2 tilt = clamp(u_Tilt / 9.8, -1.0, 1.0);
    float band = dot(uv - 0.5, vec2(0.68, 1.0)) - dot(tilt, vec2(0.45, 0.35));
    float gloss = (1.0 - smoothstep(0.0, 0.16, abs(band))) * min(length(tilt), 1.0);
    float breath = pulse(u_WaveProgress - mix(0.42, 0.11, uv.x), 0.52);
    energy = max(energy, breath * u_WaveIntensity * 0.42);
    vec3 light = vec3(0.65, 0.085, 0.32) * mask.r + vec3(0.26, 0.012, 0.11) * mask.g;
    gl_FragColor = vec4(base + light * energy + vec3(0.21, 0.064, 0.11) * gloss * mask.r, 1.0);
}
