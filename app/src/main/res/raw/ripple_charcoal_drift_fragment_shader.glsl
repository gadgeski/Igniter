precision mediump float;
varying vec2 v_TexCoord;
uniform sampler2D u_ThemeMask;
uniform vec2 u_Touch;
uniform vec2 u_Resolution;
uniform float u_Time;

void main() {
    vec2 d = abs(v_TexCoord - u_Touch);
    d.y *= u_Resolution.y / max(1.0, u_Resolution.x);
    // A diamond aligned with the panel edges, with a softer trailing reflection.
    float age = u_Time - 0.94 * (d.x + d.y);
    float edge = 1.0 - smoothstep(0.001, 0.006, abs(age));
    float trail = smoothstep(-0.035, 0.0, age) * (1.0 - smoothstep(0.0, 0.26, age));
    vec2 marks = texture2D(u_ThemeMask, v_TexCoord).rg;
    float alpha = (0.26 * edge + 0.058 * trail) * (1.0 - smoothstep(0.0, 0.76, u_Time));
    alpha += trail * (0.47 * marks.r + 0.16 * marks.g);
    gl_FragColor = vec4(0.82, 0.87, 0.93, alpha * (1.0 - smoothstep(1.45, 2.0, u_Time)));
}
