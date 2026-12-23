precision mediump float;
varying vec2 v_TexCoord;
uniform vec2 u_Touch;
uniform vec2 u_Resolution;
uniform float u_Time;

void main() {
    vec2 p = v_TexCoord - u_Touch;
    p.y *= u_Resolution.y / max(1.0, u_Resolution.x);
    float radius = length(p);
    vec2 dir = p / max(0.001, radius);
    // Uneven wet edge with a violet wash and detached coral flecks.
    float lobes = sin(12.0 * dir.x + 5.0 * dir.y) * sin(9.0 * dir.y);
    float age = u_Time - radius * (1.80 + 0.19 * lobes);
    float rim = 1.0 - smoothstep(0.0, 0.032, abs(age));
    float wash = smoothstep(-0.02, 0.04, age) * (1.0 - smoothstep(0.04, 0.34, age));
    float flecks = smoothstep(0.72, 0.95, lobes) * (1.0 - smoothstep(0.0, 0.026, abs(age + 0.09)));
    float fade = 1.0 - smoothstep(0.08, 2.0, u_Time);
    vec3 ink = mix(vec3(0.51, 0.13, 0.87), vec3(1.0, 0.58, 0.39), max(rim, flecks));
    gl_FragColor = vec4(ink, (0.42 * rim + 0.19 * wash + 0.71 * flecks) * fade);
}
