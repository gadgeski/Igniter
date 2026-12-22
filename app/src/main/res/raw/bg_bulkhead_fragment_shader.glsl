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
    return smoothstep(-0.065, 0.0, age) * (1.0 - smoothstep(0.0, 0.43, age));
}

void main() {
    vec2 uv = v_TexCoord;
    vec3 base = texture2D(u_Texture, uv).rgb;
    // R = conductor, G = diffuse glow, B = arrival along the bends.
    vec3 route = texture2D(u_ThemeMask, uv).rgb;
    float panel = smoothstep(0.0677, 0.070, uv.y) * (1.0 - smoothstep(0.942, 0.945, uv.y));
    float strength = 0.46 * u_WaveIntensity * pulse(1.9 * u_WaveProgress - 0.08 - 1.43 * route.b);
    float sheen = 0.0;
    // Opposing reflections sweep inward from the two gridded corners.
    float diagonal = uv.x - 2.2143 * (uv.y - 0.5) - 0.5;
    float t = u_ShutterTime;
    if (t >= 0.0 && t < T_DECAY_END) {
        strength = max(strength, pulse(t - 0.08 - 1.76 * route.b));
        sheen = pulse(t - 1.82 + abs(diagonal) * 1.11);
    }
    vec2 tilt = clamp(u_Tilt * 0.102, -1.0, 1.0);
    float reflection = abs(diagonal - dot(tilt, vec2(0.85, 0.61)));
    sheen += 0.65 * min(length(tilt), 1.0) * (1.0 - smoothstep(0.0, 0.25, reflection));
    vec3 ice = vec3(0.69, 0.80, 0.85) * route.r + vec3(0.09, 0.35, 0.58) * route.g;
    vec3 grid = vec3(0.18, 0.47, 0.63) * smoothstep(0.14, 0.52, base.g);
    gl_FragColor = vec4(base + panel * (strength * ice + sheen * grid), 1.0);
}
