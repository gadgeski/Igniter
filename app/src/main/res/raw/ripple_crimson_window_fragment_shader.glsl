precision highp float;
varying vec2 v_TexCoord;
uniform sampler2D u_Texture;
uniform vec2 u_Touch;
uniform vec2 u_Resolution;
uniform float u_Time;

void main() {
    vec2 uv = v_TexCoord;
    vec2 d = uv-u_Touch;
    d.y *= u_Resolution.y/max(u_Resolution.x,1.0);
    // Flatten the glint to follow the projected frame on the floor.
    float floorTouch = smoothstep(0.69,0.735,u_Touch.y);
    d.y = mix(d.y,(d.y-0.17*d.x)*2.1,floorTouch);
    float age = u_Time-1.28*length(d);
    float crest = 1.0-smoothstep(0.0,0.043,abs(age));
    float trail = smoothstep(-0.09,0.04,age)*(1.0-smoothstep(0.04,0.43,age));
    float fade = 1.0-smoothstep(0.38,1.94,u_Time);
    vec3 ink = texture2D(u_Texture,uv).rgb;
    float lit = smoothstep(0.12,0.52,ink.r-ink.b);
    float touch = (1.0-smoothstep(0.0,0.25,u_Time))*crest;
    float alpha = max(0.27*touch,lit*(0.49*crest+0.36*trail))*fade;
    vec3 glow = mix(vec3(1.0,0.14,0.075),vec3(1.0,0.77,0.39),crest);
    gl_FragColor = vec4(max(ink,glow),alpha);
}
