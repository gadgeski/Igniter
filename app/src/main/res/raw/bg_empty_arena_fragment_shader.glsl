precision mediump float;
varying vec2 v_TexCoord;
uniform sampler2D u_Texture;
uniform sampler2D u_ThemeMask;
uniform float u_ShutterTime;
uniform float u_WaveProgress;
uniform float u_WaveIntensity;
uniform vec2 u_Tilt;

const float T_DECAY_END = 2.2;

float pulse(float age) {
    return smoothstep(-0.07, 0.0, age) * (1.0 - smoothstep(0.0, 0.40, age));
}

void main() {
    vec3 base = texture2D(u_Texture, v_TexCoord).rgb;
    // R and G carry the narrow tracks and glow, B times the turns.
    vec3 track = texture2D(u_ThemeMask, v_TexCoord).rgb;
    vec2 p = (v_TexCoord - 0.5) * vec2(1.0, 2.214286);
    vec2 tilt = clamp(u_Tilt * 0.102, -1.0, 1.0);
    float beam = min(1.0, length(tilt)) * 0.56
               * pulse(p.y - 0.48 * p.x - dot(tilt, vec2(0.64, 0.58)));
    float signal = u_WaveIntensity * 0.49 * pulse(1.55 * u_WaveProgress - 0.08 - 1.13 * track.b);
    float t = u_ShutterTime;
    if (t >= 0.0 && t < T_DECAY_END) {
        signal = max(signal, pulse(t - 0.09 - 1.79 * track.b));
        // Leading reflection from the upper right, then a softer return from below.
        beam += pulse(t - 0.85 - 0.54 * (p.y - 0.66 * p.x))
              + 0.58 * pulse(t - 1.27 + 0.40 * (p.y + 0.47 * p.x));
    }
    // Follow the artwork's scanlines and preserve headroom on the brightest flecks.
    float foil = smoothstep(0.13, 0.54, base.g);
    vec3 shine = vec3(0.45, 0.49, 0.61) * foil * beam;
    shine += signal * (vec3(0.70, 0.74, 0.82) * track.r + vec3(0.17, 0.26, 0.53) * track.g);
    gl_FragColor = vec4(base + (1.0 - base) * min(shine, vec3(0.93)), 1.0);
}
