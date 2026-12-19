precision mediump float;
varying vec2 v_TexCoord;
uniform sampler2D u_ThemeMask;
uniform vec2 u_Touch;
uniform vec2 u_Resolution;
uniform float u_Time;

void main() {
    vec2 delta = abs(v_TexCoord - u_Touch);
    delta.y *= u_Resolution.y / max(1.0, u_Resolution.x);
    float d = max(delta.x, delta.y) + 0.414 * min(delta.x, delta.y);
    vec3 bus = texture2D(u_ThemeMask, v_TexCoord).rgb;
    float age = u_Time - d * 1.29;
    float head = smoothstep(-0.068, 0.0, age) * (1.0 - smoothstep(0.0, 0.30, age));
    float reveal = smoothstep(-0.08, 0.04, age) * (1.0 - smoothstep(0.1, 0.79, age));
    float current = head * (0.84 * bus.r + 0.48 * bus.g) + reveal * 0.29 * bus.r;
    // A pair of tiny squared contacts marks even an unconnected touch.
    float box = max(delta.x, delta.y);
    float pad = 1.0 - smoothstep(0.009, 0.013, box);
    float rim = 1.0 - smoothstep(0.0007, 0.0024, abs(box - 0.018 - 0.09 * u_Time));
    float flash = (pad + 0.65 * rim) * (1.0 - smoothstep(0.0, 0.32, u_Time));
    vec3 color = mix(vec3(1.0, 0.39, 0.025), vec3(1.0, 0.93, 0.65), head * bus.r);
    float alpha = min(0.97, max(current, flash)) * (1.0 - smoothstep(1.34, 2.0, u_Time));
    gl_FragColor = vec4(color, alpha);
}
