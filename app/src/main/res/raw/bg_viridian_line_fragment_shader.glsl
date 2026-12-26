precision mediump float;
varying vec2 v_TexCoord;
uniform sampler2D u_Texture;
uniform float u_ShutterTime;
uniform float u_WaveIntensity;
uniform float u_WaveProgress;
uniform vec2 u_Tilt;

const float T_DECAY_END = 2.2;

void main() {
    float t = u_ShutterTime;
    float focus = smoothstep(0.0, 1.34, t) * (1.0 - smoothstep(1.34, T_DECAY_END, t));
    vec2 pivot = vec2(0.46, 0.44);
    vec2 uv = mix(v_TexCoord, pivot, 0.065 * focus);
    vec3 base = texture2D(u_Texture, uv).rgb;

    // Keep the light attached to the stepped cutouts during the push-in.
    vec2 p = (uv - vec2(0.24, 0.298)) * vec2(1.0, 2.214286);
    vec2 cell = floor(p / 0.0305);
    float offset = fract(dot(cell, vec2(0.37, 0.61)));
    float diagonal = p.x - p.y;
    float age = t - 0.64 - 0.36 * diagonal - 0.28 * offset;
    float ignition = smoothstep(0.0, 0.40, age) * (1.0 - smoothstep(0.48, 1.12, age));
    ignition *= 1.0 - smoothstep(1.75, T_DECAY_END, t);
    vec2 tilt = clamp(u_Tilt * 0.102, -1.0, 1.0);
    float reflection = abs(diagonal + 0.19 - dot(tilt, vec2(0.76, 0.55)));
    float sheen = min(1.0, length(tilt)) * (1.0 - smoothstep(0.0, 0.26, reflection));
    float motion = abs(diagonal + 1.86 - 3.2 * u_WaveProgress);
    float sweep = u_WaveIntensity * (1.0 - smoothstep(0.0, 0.32, motion));

    // Let the green midtones bloom while retaining the dark gaps and white cores.
    float metal = smoothstep(0.10, 0.49, base.g);
    float energy = 0.46 * ignition + 0.42 * focus + 0.32 * max(sheen, sweep);
    vec3 mint = mix(vec3(0.07, 0.85, 0.38), vec3(0.65, 1.0, 0.81), metal);
    vec3 light = mint * metal * min(energy, 0.96);
    gl_FragColor = vec4(base + (1.0 - base) * light, 1.0);
}
