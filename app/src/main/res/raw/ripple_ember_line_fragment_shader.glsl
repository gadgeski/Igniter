precision highp float;
varying vec2 v_TexCoord;
uniform sampler2D u_Texture;
uniform vec2 u_Touch;
uniform vec2 u_Resolution;
uniform float u_Time;

void main() {
    vec2 d = v_TexCoord-u_Touch;
    d.y *= u_Resolution.y/max(u_Resolution.x,1.0);
    // Let heat travel faster along the diagonal seams than across the armor.
    vec2 axis = vec2(d.x-d.y,d.x+d.y)*0.707107;
    float age = u_Time-length(axis*vec2(0.94,1.59));
    float spark = 1.0-smoothstep(0.0,0.064,abs(age));
    float trail = smoothstep(-0.01,0.08,age)*(1.0-smoothstep(0.08,0.52,age));
    float fade = 1.0-smoothstep(0.65,1.96,u_Time);
    vec3 ink = texture2D(u_Texture,v_TexCoord).rgb;
    float amber = ink.r-ink.b;
    float metal = smoothstep(0.08,0.36,amber);
    float core = smoothstep(0.30,0.68,amber);
    float contact = (1.0-smoothstep(0.0,0.44,u_Time))*spark;
    float alpha = max(0.36*contact,metal*(0.85*spark+0.51*trail));
    vec3 color = mix(vec3(1.0,0.28,0.025),vec3(1.0,0.91,0.57),spark*(0.48+0.52*core));
    gl_FragColor = vec4(max(ink,color),min(1.0,alpha)*fade);
}
