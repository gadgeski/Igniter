precision highp float;
varying vec2 v_TexCoord;
uniform sampler2D u_ThemeMask;
// Inset screen, with the bevel, side step and bottom cutout in artwork pixels.
float panel(vec2 uv) {
    vec2 p = uv * vec2(1400.0,3100.0);
    float edge = min(min(p.x-91.0,1318.0-p.x),min(p.y-213.0,2806.0-p.y));
    edge = min(edge, p.x*1.2+p.y-443.0);
    edge = min(edge, max(1275.0-p.x,p.y-1471.0));
    edge = min(edge, max(abs(p.x-701.0)-319.0,2721.0-p.y));
    return smoothstep(0.0,4.0,edge);
}
uniform vec2 u_Touch;
uniform vec2 u_Resolution;
uniform float u_Time;
float wave(vec2 delta) {
    delta.y *= u_Resolution.y/max(1.0,u_Resolution.x);
    float age = u_Time-1.18*length(delta);
    return smoothstep(-0.048,0.0,age)*(1.0-smoothstep(0.0,0.22,age));
}
void main() {
    vec2 uv = v_TexCoord;
    vec3 path = texture2D(u_ThemeMask,uv).rgb;
    float head = wave(uv-u_Touch);
    // Virtual sources behind the left and right rims.
    float right = uv.y<0.475 ? 0.911 : 0.941;
    float echo = max(wave(uv-vec2(0.13-u_Touch.x,u_Touch.y)),
                     wave(uv-vec2(2.0*right-u_Touch.x,u_Touch.y)));
    float a = head*(0.14+0.7*path.r+0.22*path.g)+echo*(0.055+0.47*path.g);
    vec3 color = mix(vec3(0.63,0.37,1.0),vec3(0.99,0.93,1.0),path.r);
    gl_FragColor = vec4(color,min(1.0,a)*panel(uv)*(1.0-smoothstep(1.35,2.0,u_Time)));
}
