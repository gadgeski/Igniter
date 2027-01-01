// Sunlight Trees — sunlight breaks through the canopy in displaced strips.
precision mediump float;

uniform sampler2D u_Texture;
uniform vec2 u_Tilt;
uniform float u_ShutterTime;
uniform float u_WaveIntensity;
uniform float u_WaveProgress;
varying vec2 v_TexCoord;

const float UV_MARGIN = 0.027;
const float PARALLAX = 0.0025;
const float UNLOCK_END = 2.2;
const float FIRST_SHIFT = 0.082;
const float CHANNEL_SHIFT = 0.009;
const vec2 SUN = vec2(0.45, 0.354);
const vec2 CLEARING = vec2(0.54, 0.646);
const vec3 SUNLIGHT = vec3(1.0, 0.57, 0.20);

float burst(float t, float start, float end) {
    return smoothstep(start, start + 0.055, t) * (1.0 - smoothstep(end - 0.09, end, t));
}

// Band positions follow the artwork, including the narrow gap between the trunks.
float strip(float y, float center, float halfHeight) {
    return 1.0 - smoothstep(halfHeight, halfHeight + 0.0015, abs(y - center));
}

float displacement(float y, float t) {
    float first = burst(t, 0.22, 0.57) * strip(y, 0.324, 0.019);
    float second = burst(t, 0.44, 0.73) * (strip(y, 0.451, 0.029) - strip(y, 0.197, 0.009));
    float split = burst(t, 0.64, 0.91) * (strip(y, 0.382, 0.021)
        - 0.70 * strip(y, 0.263, 0.014) + 0.48 * strip(y, 0.652, 0.005));
    float echo = burst(t, 1.48, 1.69) * strip(y, 0.281, 0.006);
    return -FIRST_SHIFT * first + 0.060 * second - 0.068 * split + 0.035 * echo;
}

void main() {
    vec2 shift = clamp(vec2(u_Tilt.x, -u_Tilt.y) * PARALLAX, -UV_MARGIN, UV_MARGIN);
    vec2 uv = mix(vec2(UV_MARGIN), vec2(1.0 - UV_MARGIN), v_TexCoord) + shift;
    float t = u_ShutterTime;
    bool unlock = t >= 0.0 && t < UNLOCK_END;
    float light = 0.0;
    float dx = 0.0;
    if (unlock) {
        light = smoothstep(0.12, 0.95, t) * (1.0 - smoothstep(1.02, UNLOCK_END, t));
        uv = mix(uv, SUN, 0.022 * light);
        // Taper the shift near either edge so the strips never stretch the border pixels.
        dx = displacement(uv.y, t) * smoothstep(0.0, 0.14, min(uv.x, 1.0 - uv.x));
        uv.x += dx;
    }
    vec3 color = texture2D(u_Texture, uv).rgb;
    if (abs(dx) > 0.0001) {
        vec2 fringe = vec2(CHANNEL_SHIFT * dx / FIRST_SHIFT, 0.0);
        color.r = texture2D(u_Texture, uv + fringe).r;
        color.b = texture2D(u_Texture, uv - fringe).b;
    }

    if (unlock || u_WaveIntensity > 0.0) {
        // Let the second pool of light respond slightly later. Keep the dark leaves intact.
        float pulse = u_WaveIntensity * (4.0 * u_WaveProgress * (1.0 - u_WaveProgress));
        float shaft = smoothstep(0.54, 1.20, t) * (1.0 - smoothstep(1.24, UNLOCK_END, t));
        float sky = 1.0 - smoothstep(0.04, 0.44, length((uv - SUN) * vec2(1.0, 1.65)));
        float gap = 1.0 - smoothstep(0.02, 0.30, length((uv - CLEARING) * vec2(1.0, 1.85)));
        float warm = smoothstep(0.20, 0.66, color.r);
        float gain = sky * (0.50 * light + 0.25 * pulse) + gap * (0.64 * shaft + 0.32 * pulse);
        color += (1.0 - color) * SUNLIGHT * warm * gain;
    }
    gl_FragColor = vec4(color, 1.0);
}
