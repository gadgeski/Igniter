precision mediump float;
varying vec2 v_TexCoord;
uniform sampler2D u_Texture;
uniform sampler2D u_ThemeMask;
uniform float u_ShutterTime;
uniform float u_WaveProgress;
uniform float u_WaveIntensity;
uniform vec2 u_Tilt;

const float T_DECAY_END = 2.2;

float glint(float age) {
    return smoothstep(-0.072, 0.0, age) * (1.0 - smoothstep(0.0, 0.39, age));
}

void main() {
    vec3 base = texture2D(u_Texture, v_TexCoord).rgb;
    // Mask channels encode the fine marks, their halo and the order of illumination.
    vec3 marks = texture2D(u_ThemeMask, v_TexCoord).rgb;
    vec2 p = (v_TexCoord - 0.5) * vec2(1.0, 2.214286);
    vec2 tilt = clamp(u_Tilt * 0.102, -1.0, 1.0);
    float light = 0.33 * u_WaveIntensity * glint(2.0 * u_WaveProgress - 1.65 * marks.b - 0.08);
    float sheen = 0.42 * min(length(tilt), 1.0)
                * glint(p.x + p.y - dot(tilt, vec2(0.71, 0.58)));
    float t = u_ShutterTime;
    if (t >= 0.0 && t < T_DECAY_END) {
        light = max(light, glint(t - 0.09 - 1.51 * marks.b));
        // Broad reflections approach the crossing from opposite corners.
        float arrival = 1.78 - 0.65 * abs(p.x + p.y);
        sheen += glint(t - arrival);
    }
    float face = smoothstep(0.074, 0.15, base.g);
    float silver = light * (0.51 * marks.r + 0.15 * marks.g) + 0.14 * face * sheen;
    gl_FragColor = vec4(base + silver * vec3(0.91, 0.96, 1.0), 1.0);
}
