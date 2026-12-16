precision mediump float;
varying vec2 v_TexCoord;
uniform sampler2D u_Texture;
uniform sampler2D u_IgnitionTraces;
uniform vec2 u_Tilt;
uniform float u_ShutterTime;
uniform float u_WaveProgress;
uniform float u_WaveIntensity;

const float T_DECAY_END = 2.2;

float surge(float age) {
    return smoothstep(-0.12, 0.02, age) * (1.0 - smoothstep(0.02, 0.43, age));
}

void main() {
    vec3 plate = texture2D(u_Texture, v_TexCoord).rgb;
    // Keep both passes registered. Tilt moves the specular band, never the plate.
    vec2 tilt = clamp(u_Tilt * 0.10, -1.0, 1.0);
    float axis = v_TexCoord.x + 0.62 * v_TexCoord.y;
    float spec = 1.0 - smoothstep(0.0, 0.22, abs(axis - 0.78 - dot(tilt, vec2(0.55, -0.35))));
    plate *= 1.0 + 0.19 * spec * min(length(tilt), 1.0);

    if (u_ShutterTime >= 0.0 || u_WaveIntensity > 0.0) {
        // R = conductor core, G = light spill, B = normalized arrival time.
        vec3 trace = texture2D(u_IgnitionTraces, v_TexCoord).rgb;
        float t = u_ShutterTime;
        float boot = surge(t - 0.08 - trace.b * 1.48)
                   + 0.54 * surge(t - 1.2 - (1.0 - trace.b) * 0.61);
        boot *= 1.0 - smoothstep(1.90, T_DECAY_END, t);
        float motion = 0.4 * u_WaveIntensity * surge(u_WaveProgress - trace.b * 0.55)
                     * smoothstep(0.0, 0.09, u_WaveProgress);
        vec3 light = vec3(0.39, 0.97, 0.59) * trace.r + vec3(0.01, 0.42, 0.19) * trace.g;
        plate += light * max(boot, motion);
    }
    gl_FragColor = vec4(plate, 1.0);
}
