precision mediump float;
varying vec2 v_TexCoord;
uniform sampler2D u_ThemeMask;
uniform vec2 u_Touch;
uniform vec2 u_Resolution;
uniform float u_Time;

void main() {
    vec2 d = abs(v_TexCoord - u_Touch);
    d.y *= u_Resolution.y / max(1.0, u_Resolution.x);
    // A faceted ice front leaves a slower afterglow along the traces.
    float radius = max(d.y, dot(d, vec2(0.866025, 0.5)));
    float age = u_Time - 1.15 * radius;
    float rim = 1.0 - smoothstep(0.001, 0.005, abs(age));
    float mist = 1.0 - smoothstep(0.0, 0.048, abs(age));
    float wake = smoothstep(-0.07, 0.0, age) * (1.0 - smoothstep(0.0, 0.46, age));
    vec2 wire = texture2D(u_ThemeMask, v_TexCoord).rg;
    float ripple = (0.43 * rim + 0.12 * mist) * (1.0 - smoothstep(0.0, 0.86, u_Time));
    float alpha = ripple + wake * (0.71 * wire.r + 0.32 * wire.g);
    vec3 frost = mix(vec3(0.23, 0.72, 1.0), vec3(0.86, 0.98, 1.0), wire.r);
    gl_FragColor = vec4(frost, min(alpha, 0.95) * (1.0 - smoothstep(1.43, 2.0, u_Time)));
}
