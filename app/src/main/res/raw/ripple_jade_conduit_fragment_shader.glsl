precision mediump float;
varying vec2 v_TexCoord;
uniform sampler2D u_Texture;
uniform vec2 u_Touch;
uniform vec2 u_Resolution;
uniform float u_Time;
void main(){
    vec2 d=abs(v_TexCoord-u_Touch);
    d.y*=u_Resolution.y/max(1.0,u_Resolution.x);
    float r=max(d.x,d.y)+0.4142*min(d.x,d.y);
    float age=u_Time-1.16*r;
    vec3 c=texture2D(u_Texture,v_TexCoord).rgb;
    float line=smoothstep(0.038,0.22,c.g-0.7*c.r-0.3*c.b);
    float head=smoothstep(-0.064,0.0,age)*(1.0-smoothstep(0.0,0.41,age));
    float contact=1.0-smoothstep(0.001,0.004,abs(r-0.012-u_Time*0.34));
    float arc=contact*(1.0-smoothstep(0.0,0.46,u_Time));
    float glow=head*(1.0-smoothstep(0.0,0.36,r));
    float a=max(0.76*arc+0.13*glow,0.95*line*head);
    gl_FragColor=vec4(mix(vec3(0.03,0.98,0.61),vec3(0.81,1.0,0.92),line*head),a*(1.0-smoothstep(1.55,2.0,u_Time)));
}
