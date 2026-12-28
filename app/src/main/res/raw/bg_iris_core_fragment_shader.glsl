precision mediump float;
varying vec2 v_TexCoord;
uniform sampler2D u_Texture;
uniform float u_ShutterTime;
uniform float u_WaveIntensity;
uniform float u_WaveProgress;
uniform vec2 u_Tilt;

const float T_DECAY_END = 2.2;

void main() {
    // The plate's rings are slightly taller than wide. Work in dial space.
    vec2 centre = vec2(0.5, 0.49935);
    vec2 scale = vec2(1.0, 2.17);
    vec2 p = (v_TexCoord - centre) * scale;
    float r = length(p);
    vec2 uv = v_TexCoord;
    float t = u_ShutterTime;
    float scan = 0.0;
    if (t > 0.0 && t < T_DECAY_END) {
        // Cut in the dark gutters, leaving the crosshair and wiring stationary.
        float turn = 0.59 * (step(0.081, r) - step(0.178, r))
                   + 0.47 * (step(0.206, r) - step(0.268, r))
                   + 0.54 * (step(0.313, r) - step(0.376, r));
        float travel = smoothstep(0.0, 1.44, t) * (1.0 - smoothstep(1.44, T_DECAY_END, t));
        float a = turn * travel;
        float c = cos(a);
        float s = sin(a);
        if (turn > 0.0) {
            uv = centre + (mat2(c, -s, s, c) * p) / scale;
        }
        float front = abs(r - (0.62 * t - 0.06));
        scan = (1.0 - smoothstep(0.0, 0.084, front)) * smoothstep(0.0, 0.15, t)
             * (1.0 - smoothstep(1.52, T_DECAY_END, t));
    }
    vec3 base = texture2D(u_Texture, uv).rgb;
    vec2 tilt = clamp(u_Tilt * 0.102, -1.0, 1.0);
    float shine = abs(p.x + 0.46 * p.y - dot(tilt, vec2(0.39, 0.31)));
    float reflection = min(1.0, length(tilt)) * (1.0 - smoothstep(0.0, 0.15, shine));
    float wave = 1.0 - smoothstep(0.0, 0.10, abs(r - 1.36 * u_WaveProgress));
    float metal = smoothstep(0.08, 0.39, max(base.r, base.g));
    float light = 0.71 * scan + 0.36 * reflection + 0.53 * wave * u_WaveIntensity;
    vec3 tint = mix(vec3(0.31, 0.89, 1.0), vec3(1.0, 0.33, 0.29), smoothstep(0.0, 0.29, base.r - base.g));
    gl_FragColor = vec4(base + (1.0 - base) * tint * metal * min(light, 0.94), 1.0);
}
