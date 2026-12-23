precision mediump float;
varying vec2 v_TexCoord;
uniform sampler2D u_Texture;
uniform float u_ShutterTime;
uniform float u_WaveProgress;
uniform float u_WaveIntensity;
uniform vec2 u_Tilt;

const float T_DECAY_END = 2.2;

// Project rising drops onto lanes that drift right together. Each has its
// own launch delay and vertical speed, with gravity in image-width units.
float spray(vec2 p, float t, float seed) {
    float lane = (p.x - 0.16 * t) * 32.0 + seed;
    float id = floor(lane);
    float k = fract(id * 0.618 + seed);
    float age = t - 0.32 * k;
    float speed = 0.36 + 0.54 * fract(id * 0.381 + k * 0.45);
    float height = age * (speed - 0.29 * age);
    vec2 d = vec2((fract(lane) - 0.5) / 32.0, p.y + height);
    d.x += 0.23 * d.y;
    float r = (0.002 + 0.004 * k) * (1.0 - smoothstep(0.04, 0.24, abs(p.x - 0.16 * t)));
    float shape = length(d * vec2(1.0, 0.48));
    return (1.0 - smoothstep(r, r + 0.0016, shape)) * smoothstep(0.0, 0.08, age)
         * (1.0 - smoothstep(0.75, 1.37, age)) * smoothstep(0.0, 0.002, r);
}

void main() {
    vec2 uv = v_TexCoord;
    vec3 base = texture2D(u_Texture, uv).rgb;
    vec2 p = (uv - vec2(0.72, 0.69)) * vec2(1.0, 2.2143);
    float along = dot(p, vec2(0.80, -0.60));
    float pigment = smoothstep(0.20, 0.66, max(base.r, base.b));
    float coral = smoothstep(-0.12, 0.18, base.r - base.b);
    vec3 tint = mix(vec3(0.56, 0.15, 0.97), vec3(1.0, 0.66, 0.29), coral);
    vec2 tilt = clamp(u_Tilt * 0.102, -1.0, 1.0);
    float shine = min(1.0, length(tilt)) * 0.31
                * (1.0 - smoothstep(0.0, 0.26, abs(along + 0.26 - dot(tilt, vec2(0.54, 0.42)))));
    float wave = abs(along + 1.23 - 2.12 * u_WaveProgress);
    shine += 0.35 * u_WaveIntensity * (1.0 - smoothstep(0.0, 0.27, wave));
    vec3 drops = vec3(0.0);
    float t = u_ShutterTime;
    if (t >= 0.0 && t < T_DECAY_END) {
        float age = t - 0.53 - along * 0.49;
        shine += 0.89 * smoothstep(0.0, 0.42, age) * (1.0 - smoothstep(0.49, 1.39, age));
        if (uv.y > 0.29 && uv.y < 0.86) {
            drops = vec3(1.0, 0.52, 0.27) * spray(p, t - 0.44, 0.32)
                  + vec3(0.68, 0.22, 0.92) * spray(p + vec2(0.18, -0.08), t - 0.50, 0.86);
        }
    }
    // Keep the bright lower-left corner and halftone gaps readable.
    float gain = 1.0 - 0.94 * smoothstep(0.61, 0.81, uv.y);
    vec3 light = tint * pigment * shine * gain + 0.84 * drops;
    gl_FragColor = vec4(base + (1.0 - base) * min(light, vec3(0.94)), 1.0);
}
