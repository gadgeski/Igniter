// Sunlight Trees — a sunlit ring interrupted by short bands of split light.
precision mediump float;

uniform vec2 u_Touch;
uniform float u_Time;
uniform vec2 u_Resolution;
varying vec2 v_TexCoord;

const float DURATION = 2.0;
const float SPEED = 0.42;
const vec3 IVORY = vec3(1.0, 0.96, 0.79);
const vec3 AMBER = vec3(1.0, 0.52, 0.13);
const vec3 CORAL = vec3(0.94, 0.24, 0.20);
const vec3 LILAC = vec3(0.80, 0.54, 0.97);

void main() {
    vec2 p = v_TexCoord - u_Touch;
    p.x *= u_Resolution.x / u_Resolution.y;
    float t = clamp(u_Time, 0.0, DURATION);
    float fade = 1.0 - smoothstep(0.34, DURATION, t);
    float radius = SPEED * t;
    float width = max(1.5 / u_Resolution.y, 0.002);
    float dist = length(p);

    // Horizontal slices echo the sky glitches, with opposite offsets on adjacent bands.
    float upper = 1.0 - smoothstep(0.004, 0.006, abs(p.y + radius * 0.37));
    float lower = 1.0 - smoothstep(0.002, 0.004, abs(p.y - radius * 0.62));
    float split = (upper - lower) * smoothstep(0.0, 0.14, t);
    float edge = length(p + vec2(0.018 * split, 0.0)) - radius;
    float rim = 1.0 - smoothstep(0.0, width, abs(edge));
    float halo = 1.0 - smoothstep(0.0, 0.029, abs(edge));
    float trail = 1.0 - smoothstep(0.0, width, abs(edge + 0.012));
    float glint = abs(split) * (1.0 - smoothstep(0.0, 0.024, abs(edge)));
    float flash = (1.0 - smoothstep(0.0, 0.043, dist)) * (1.0 - smoothstep(0.0, 0.31, t));

    vec3 color = mix(AMBER, CORAL, smoothstep(-0.010, 0.008, edge));
    color = mix(color, mix(LILAC, AMBER, upper), glint);
    color = mix(color, IVORY, max(rim, flash));
    float alpha = 0.64 * rim + 0.23 * halo + 0.24 * trail + 0.42 * glint + 0.85 * flash;
    gl_FragColor = vec4(color, min(alpha, 0.92) * fade);
}
