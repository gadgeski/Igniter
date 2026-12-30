precision mediump float;
varying vec2 v_TexCoord;
uniform sampler2D u_Texture;
uniform float u_ShutterTime;
uniform vec2 u_Power; // normalized progress, +1 connected / -1 disconnected / 0 idle
uniform float u_WaveIntensity;
uniform float u_WaveProgress;
uniform vec2 u_Tilt;

const float T_DECAY_END = 2.2;

const vec3 CONNECT_TINT = vec3(0.26, 0.93, 1.0);
const vec3 RELEASE_TINT = vec3(1.0, 0.24, 0.16);
const vec3 SPIN = vec3(4.8, -3.6, 2.4);
const float WIND_UP = 0.20;
const float PEAK = 0.54;
const float SETTLE = 0.94;
const float OUTER_RADIUS = 0.44;
const float WAVE_REACH = 1.12;
const float CORE_RADIUS = 0.089;
const float WAVE_WIDTH = 0.066;
const float DIM = 0.24;
const float BRAKE = -0.12;
const float DIAL_GAIN = 0.46;
const float RIM_GAIN = 0.85;
const float CORE_GAIN = 0.62;

// Cut in dark gutters so the reticle and the wiring stay fixed.
vec3 dialBands(float r) {
    const vec3 inner = vec3(0.081, 0.206, 0.313);
    const vec3 outer = vec3(0.178, 0.268, 0.376);
    return step(inner, vec3(r)) - step(outer, vec3(r));
}

void main() {
    // The plate's rings are slightly taller than wide. Work in dial space.
    vec2 centre = vec2(0.5, 0.49935);
    vec2 scale = vec2(1.0, 2.17);
    vec2 p = (v_TexCoord - centre) * scale;
    float r = length(p);
    vec2 uv = v_TexCoord;
    float t = u_ShutterTime;
    float scan = 0.0;
    float angle = 0.0;
    float dim = 0.0;
    float glow = 0.0;
    float core = 0.0;
    bool connected = u_Power.y > 0.0;
    if (u_Power.y != 0.0) {
        float progress = u_Power.x;
        float dial = 1.0 - smoothstep(OUTER_RADIUS, OUTER_RADIUS + WAVE_WIDTH, r);
        float flash;
        float radius;
        if (connected) {
            float charge = smoothstep(0.0, WIND_UP, progress);
            float spin = smoothstep(0.0, PEAK, progress) * (1.0 - smoothstep(PEAK, SETTLE, progress));
            angle = dot(SPIN, dialBands(r)) * spin;
            dim = DIM * dial * charge * (1.0 - smoothstep(WIND_UP, PEAK, progress));
            flash = charge * (1.0 - smoothstep(WIND_UP, SETTLE, progress));
            radius = WAVE_REACH * smoothstep(WIND_UP, 1.0, progress);
        } else {
            // A short reverse kick pulls the residual light back into the reticle.
            flash = smoothstep(0.0, WIND_UP, progress) * (1.0 - smoothstep(WIND_UP, 1.0, progress));
            angle = BRAKE * dot(SPIN, dialBands(r)) * flash;
            radius = OUTER_RADIUS * (1.0 - progress);
        }
        float rim = 1.0 - smoothstep(0.0, WAVE_WIDTH, abs(r - radius));
        glow = flash * (DIAL_GAIN * dial + RIM_GAIN * rim);
        core = CORE_GAIN * flash * (1.0 - smoothstep(0.0, CORE_RADIUS, r));
    } else if (t > 0.0 && t < T_DECAY_END) {
        float turn = dot(vec3(0.59, 0.47, 0.54), dialBands(r));
        float travel = smoothstep(0.0, 1.44, t) * (1.0 - smoothstep(1.44, T_DECAY_END, t));
        angle = turn * travel;
        float front = abs(r - (0.62 * t - 0.06));
        scan = (1.0 - smoothstep(0.0, 0.084, front)) * smoothstep(0.0, 0.15, t)
             * (1.0 - smoothstep(1.52, T_DECAY_END, t));
    }
    if (angle != 0.0) {
        float c = cos(angle);
        float s = sin(angle);
        uv = centre + (mat2(c, -s, s, c) * p) / scale;
    }
    vec3 base = texture2D(u_Texture, uv).rgb * (1.0 - dim);
    vec2 tilt = clamp(u_Tilt * 0.102, -1.0, 1.0);
    float shine = abs(p.x + 0.46 * p.y - dot(tilt, vec2(0.39, 0.31)));
    float reflection = min(1.0, length(tilt)) * (1.0 - smoothstep(0.0, 0.15, shine));
    float wave = 1.0 - smoothstep(0.0, 0.10, abs(r - 1.36 * u_WaveProgress));
    float metal = smoothstep(0.08, 0.39, max(base.r, base.g));
    float light = 0.71 * scan + 0.36 * reflection + 0.53 * wave * u_WaveIntensity;
    vec3 tint = mix(vec3(0.31, 0.89, 1.0), vec3(1.0, 0.33, 0.29), smoothstep(0.0, 0.29, base.r - base.g));
    vec3 color = base + (1.0 - base) * tint * metal * min(light, 0.94);
    vec3 powerTint = connected ? CONNECT_TINT : RELEASE_TINT;
    color += (1.0 - color) * powerTint * min(1.0, core + glow * metal);
    gl_FragColor = vec4(color, 1.0);
}
