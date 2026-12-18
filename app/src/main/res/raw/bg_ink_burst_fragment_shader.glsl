precision mediump float;
varying vec2 v_TexCoord;
uniform sampler2D u_Texture;
uniform float u_ShutterTime;
uniform vec2 u_Tilt;
uniform float u_WaveProgress;
uniform float u_WaveIntensity;

const float T_DECAY_END = 2.2;

// Each angular sector emits one tapered filament. Its head detaches as
// the neck retracts. Coordinates are in widths of the 1400 x 3100 artwork.
vec3 burst(vec3 base, vec2 p, float t) {
    float launch = smoothstep(0.21, 0.88, t);

    float lift = smoothstep(0.05, 0.44, t) * (1.0 - smoothstep(0.86, 1.64, t));
    float flight = max(0.0, t - 0.64);
    p.y -= 0.088 * flight * flight;
    float r = length(p);
    float angle = r < 0.0002 ? 0.0 : atan(p.y, p.x);
    float sector = (angle + 3.14159) * 2.705634;
    float n = floor(sector);
    float seed = fract(0.37 + n * 0.61803);
    float rand = fract(0.14 + n * 0.391);
    float release = smoothstep(0.58 + 0.32 * rand, 1.15 + 0.34 * rand, t);
    float bend = sin(r * 10.0 - t * 3.0 + n) * 0.145;
    float x = (fract(sector) - 0.5 + (rand - 0.5) * 0.48 + bend) * r * 0.3696;
    float body = (0.127 + 0.032 * sin(5.0 * angle + t * 3.0)
                         + 0.017 * sin(9.0 * angle - t * 4.0)) * lift;
    float reach = 0.066 + 0.395 * seed * seed + 0.082 * rand;
    float head = reach * smoothstep(0.21, 0.70 + 0.22 * seed, t) + flight * (0.07 + 0.12 * rand);
    float end = head * (1.0 - release);
    float width = mix(0.004 + 0.009 * rand, 0.012 + 0.043 * rand, 1.0 - smoothstep(0.05, 0.31, r)) * lift;
    width *= 1.0 - release;
    float neck = width - length(vec2(x, max(0.0, r - end)));
    float bulb = (0.009 + 0.014 * rand) * launch - length(vec2(x, (r - head) * (0.52 + 0.48 * release)));
    // Merge the fluid sheet and stretching strands with a rounded junction.
    float pool = body - r;
    float join = max(0.0, 0.046 * lift - abs(pool - neck));
    float ink = max(pool, neck) + join * join / max(0.001, 0.184 * lift);
    ink = max(ink, bulb);
    float bead = (0.004 + 0.005 * seed) * launch - length(vec2(x + r * 0.074, r - head * 1.24));
    ink = max(ink, bead);
    float cover = smoothstep(-0.0017, 0.0017, ink) * smoothstep(0.05, 0.33, t)
                  * (1.0 - smoothstep(1.38, 2.12, t));
    // Gloss follows the curving liquid lip, fading as the pool flattens.
    float lip = 1.0 - smoothstep(0.0, 0.009, abs(ink - 0.004));
    float sheen = 0.5 + 0.5 * sin(13.0 * p.x + 21.0 * p.y - t * 4.0
                          + 1.7 * sin(18.0 * p.x - 6.0 * p.y + t * 2.0));
    vec3 pigment = mix(vec3(0.085, 0.009, 0.15), vec3(0.96, 0.025, 0.41),
                       clamp(sheen * 0.60 + 0.45 * smoothstep(0.04, 0.32, r), 0.0, 1.0));
    pigment += vec3(0.22, 0.09, 0.35) * pow(clamp(sheen, 0.0, 1.0), 6.0) * (1.0 - smoothstep(0.04, 0.22, r));
    pigment += vec3(0.55, 0.29, 0.58) * lip * (0.22 + 0.78 * sheen);
    return mix(base, pigment, cover);
}

void main() {
    vec2 uv = v_TexCoord;
    vec3 base = texture2D(u_Texture, uv).rgb;
    vec2 p = (uv - vec2(0.52, 0.608)) * vec2(1.0, 2.214286);
    float r = length(p);
    float pink = smoothstep(0.26, 0.73, base.r - base.g);
    vec2 tilt = clamp(u_Tilt * 0.102, -1.0, 1.0);
    float band = dot(p, vec2(0.72, 0.92)) - dot(tilt, vec2(0.48, 0.22));
    float gloss = (1.0 - smoothstep(0.0, 0.112, abs(band))) * min(length(tilt), 1.0);
    float wave = 1.0 - smoothstep(0.0, 0.105, abs(r - u_WaveProgress * 0.84));
    base += vec3(0.11, 0.095, 0.29) * pink * (gloss + wave * u_WaveIntensity);
    float t = u_ShutterTime;
    if (t >= 0.0 && t < T_DECAY_END && r < 0.91) {
        float pull = smoothstep(0.0, 0.19, t) * (1.0 - smoothstep(0.19, 0.36, t));
        float shock = (1.0 - smoothstep(0.0, 0.103, abs(r - (t - 0.24) * 0.78)));
        base *= 1.0 - pink * pull * 0.43;
        base += vec3(0.16, 0.12, 0.35) * pink * shock;
        vec3 splash = burst(base, p, t);
        base = mix(base, splash, 1.0 - smoothstep(0.68, 0.86, r));
    }
    gl_FragColor = vec4(base, 1.0);
}
