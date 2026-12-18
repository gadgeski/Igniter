precision mediump float;
varying vec2 v_TexCoord;
uniform sampler2D u_ThemeMask;
uniform vec2 u_Touch;
uniform vec2 u_Resolution;
uniform float u_Time;

// Two staggered rectangular lattices give the nearest flat-top hexagon.
vec2 localHex(vec2 p) {
    vec2 period = vec2(1.73205, 1.0);
    vec2 a = mod(p + 0.5 * period, period) - 0.5 * period;
    vec2 b = mod(p, period) - 0.5 * period;
    return dot(a,a) < dot(b,b) ? a : b;
}

void main() {
    vec2 uv = v_TexCoord;
    vec2 delta = uv - u_Touch;
    float aspect = u_Resolution.y / max(1.0, u_Resolution.x);
    delta.y *= aspect;
    vec2 p = delta * 13.5;
    vec2 cell = localHex(p);
    vec2 center = abs(p - cell);
    // Cube-coordinate distance counts adjacent cells, keeping six fronts in sync.
    float steps = max(1.1547 * center.x, center.y + 0.57735 * center.x);
    float age = u_Time - 0.096 * steps;
    float wave = smoothstep(-0.06, 0.045, age) * (1.0 - smoothstep(0.045, 0.43, age));
    float edge = max(abs(cell.y), dot(abs(cell), vec2(0.866025, 0.5)));
    float rim = 1.0 - smoothstep(0.005, 0.042, abs(edge - 0.46));
    vec3 mask = texture2D(u_ThemeMask, uv).rgb;
    float hidden = (0.36 * rim + 0.075) * (1.0 - smoothstep(1.0, 6.5, steps));
    float flash = (1.0 - smoothstep(0.0, 0.27, u_Time)) * (1.0 - step(0.5, steps));
    // Use the same split paths as the unlock pass on the two outer rings.
    vec2 pixel = uv * vec2(1400.0, 3100.0);
    bool left = uv.x < 0.5;
    vec2 hub = left ? vec2(121.0, 1476.0) : vec2(1279.0, 1249.0);
    vec2 local = (pixel - hub) / 1400.0;
    float radius = max(abs(local.y), dot(abs(local), vec2(0.866025, 0.5)));
    float ring = 1.0 - smoothstep(0.053, 0.061, radius);
    float travel = length(delta);
    if (ring > 0.0) {
        vec2 feed = (hub + vec2(left ? 80.0 : -80.0, 0.0)) / vec2(1400.0, 3100.0);
        float toFeed = length((feed - u_Touch) * vec2(1.0, aspect));
        // Decode the outline delay stored in magenta_cells, relative to its feed.
        float phase = clamp(2.0 * mask.b - (left ? 0.59 : 0.49), 0.0, 0.49);
        // Keep direct taps on either end of the ring immediate.
        float follow = ring * smoothstep(0.13, 0.22, toFeed);
        travel = mix(travel, toFeed + 0.49 * phase, follow);
        hidden *= 1.0 - 0.8 * ring;
    }
    float ageOnPlate = u_Time - 1.14 * travel;
    float signal = smoothstep(-0.08, 0.05, ageOnPlate) * (1.0 - smoothstep(0.05, 0.52, ageOnPlate));
    float plate = signal * (mask.r * 0.88 + mask.g * 0.21);
    float alpha = max(plate, hidden * wave + 0.28 * flash) * (1.0 - smoothstep(1.28, 2.0, u_Time));
    vec3 color = mix(vec3(1.0, 0.025, 0.42), vec3(1.0, 0.52, 0.78), min(1.0, plate + flash));
    gl_FragColor = vec4(color, min(0.92, alpha));
}
