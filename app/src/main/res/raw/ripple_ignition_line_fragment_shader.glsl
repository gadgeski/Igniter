precision mediump float;
varying vec2 v_TexCoord;
uniform sampler2D u_IgnitionTraces;
uniform vec2 u_Touch;
uniform vec2 u_Resolution;
uniform float u_Time;

void main() {
    vec2 delta = abs(v_TexCoord - u_Touch);
    delta.x *= u_Resolution.x / max(u_Resolution.y, 1.0);
    // Octagonal distance matches the vertical and 45-degree runs.
    float d = max(delta.x, delta.y) + 0.414 * min(delta.x, delta.y);
    vec2 trace = texture2D(u_IgnitionTraces, v_TexCoord).rg;
    float age = u_Time - d * 1.85;
    float front = smoothstep(-0.065, 0.0, age) * (1.0 - smoothstep(0.0, 0.35, age));
    float tail = smoothstep(0.0, 0.06, age) * (1.0 - smoothstep(0.06, 0.68, age));
    float current = front * trace.r + (front + tail) * trace.g * 0.33;
    // A small contact flash also acknowledges touches in the unlit margins.
    float contact = (1.0 - smoothstep(0.0, 0.056, d)) * (1.0 - smoothstep(0.0, 0.29, u_Time));
    vec3 color = mix(vec3(0.01, 0.93, 0.55), vec3(0.72, 1.0, 0.89), trace.r * front);
    float alpha = min(0.94, current + 0.39 * contact) * (1.0 - smoothstep(1.31, 2.0, u_Time));
    gl_FragColor = vec4(color, alpha);
}
