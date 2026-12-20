precision mediump float;
varying vec2 v_TexCoord;
uniform sampler2D u_Texture;
uniform vec2 u_Touch;
uniform vec2 u_Resolution;
uniform float u_Time;

void main() {
    vec2 d = v_TexCoord - u_Touch;
    d.y *= u_Resolution.y / max(1.0, u_Resolution.x);
    float r = length(d);
    float age = u_Time - 1.31*r;
    float pulse = smoothstep(-0.08, 0.03, age) * (1.0 - smoothstep(0.04, 0.44, age));
    float fade = 1.0 - smoothstep(0.44, 1.85, u_Time);
    vec2 offset = vec2(0.010 * pulse * fade, 0.0);
    vec3 split = vec3(texture2D(u_Texture, v_TexCoord-offset).r,
                      texture2D(u_Texture, v_TexCoord+offset).gb);
    split *= vec3(1.38, 1.42, 1.49);
    float rim = 1.0 - smoothstep(0.0, 0.018, abs(age));
    split += mix(vec3(0.22,0.72,0.70),vec3(1.0,0.39,0.19),smoothstep(-0.08,0.08,d.x))
             * (rim * 0.43 + 0.085) * (1.0 - smoothstep(0.0,0.56,r));
    gl_FragColor = vec4(split, pulse * fade);
}
