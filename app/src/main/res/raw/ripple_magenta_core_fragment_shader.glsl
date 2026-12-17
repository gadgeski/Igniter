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
    delta.y *= u_Resolution.y / max(1.0, u_Resolution.x);
    vec2 p = delta * 13.5;
    vec2 cell = localHex(p);
    vec2 center = abs(p - cell);
    // Cube-coordinate distance counts adjacent cells, keeping six fronts in sync.
    float steps = max(1.1547 * center.x, center.y + 0.57735 * center.x);
    float age = u_Time - 0.096 * steps;
    float wave = smoothstep(-0.06, 0.045, age) * (1.0 - smoothstep(0.045, 0.43, age));
    float edge = max(abs(cell.y), dot(abs(cell), vec2(0.866025, 0.5)));
    float rim = 1.0 - smoothstep(0.005, 0.042, abs(edge - 0.46));
    vec2 mask = texture2D(u_ThemeMask, uv).rg;
    float hidden = (0.36 * rim + 0.075) * (1.0 - smoothstep(1.0, 6.5, steps));
    float flash = (1.0 - smoothstep(0.0, 0.27, u_Time)) * (1.0 - step(0.5, steps));
    float ageOnPlate = u_Time - length(delta) * 1.27;
    float signal = smoothstep(-0.08, 0.05, ageOnPlate) * (1.0 - smoothstep(0.05, 0.52, ageOnPlate));
    float plate = signal * (mask.r * 0.88 + mask.g * 0.21);
    float alpha = max(plate, hidden * wave + 0.28 * flash) * (1.0 - smoothstep(1.28, 2.0, u_Time));
    vec3 color = mix(vec3(1.0, 0.025, 0.42), vec3(1.0, 0.52, 0.78), min(1.0, plate + flash));
    gl_FragColor = vec4(color, min(0.92, alpha));
}
