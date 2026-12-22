precision mediump float;
varying vec2 v_TexCoord;
uniform sampler2D u_ThemeMask;
uniform vec2 u_Touch;
uniform vec2 u_Resolution;
uniform float u_Time;

void main() {
    vec2 d = abs(v_TexCoord - u_Touch);
    d.y *= u_Resolution.y / max(1.0, u_Resolution.x);
    // A silver wavefront with short, offset cyan and rose edges.
    float age = u_Time - 1.18 * length(d);
    vec3 fringe = 1.0 - smoothstep(vec3(0.001), vec3(0.009),
                                   abs(age + vec3(0.004, -0.002, -0.004)));
    float crest = max(fringe.r, max(fringe.g, fringe.b));
    float wake = smoothstep(-0.045, 0.0, age) * (1.0 - smoothstep(0.0, 0.32, age));
    vec2 track = texture2D(u_ThemeMask, v_TexCoord).rg;
    float light = wake * (0.50 * track.r + 0.24 * track.g);
    float ring = (0.40 * crest + 0.08 * wake) * (1.0 - smoothstep(0.0, 0.95, u_Time));
    vec3 color = mix(vec3(0.43, 0.48, 0.64) + 0.35 * fringe, vec3(0.90, 0.93, 1.0), light);
    gl_FragColor = vec4(color, max(light, ring) * (1.0 - smoothstep(1.45, 2.0, u_Time)));
}
