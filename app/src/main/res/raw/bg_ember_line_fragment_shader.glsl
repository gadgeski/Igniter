precision highp float;
varying vec2 v_TexCoord;
uniform sampler2D u_Texture;
uniform float u_ShutterTime;
uniform float u_WaveIntensity;
uniform float u_WaveProgress;
uniform vec2 u_Tilt;

// Both rails run down and left. The upper rail ignites a little later.
void main() {
    vec2 uv = v_TexCoord;
    vec3 plate = texture2D(u_Texture,uv).rgb;
    vec2 p = uv*vec2(1.0,2.214286);
    float upper = 1.0-smoothstep(1.10,1.46,p.x+p.y);
    float along = (p.y-p.x+0.25+0.66*upper)*0.42;
    float t = u_ShutterTime;
    float head = 0.0;
    float heat = 0.0;
    if (t >= 0.0 && t < 2.2) {
        float age = t-0.08-1.22*along-0.43*upper;
        float fade = 1.0-smoothstep(1.67,2.2,t);
        head = smoothstep(-0.075,0.0,age)*(1.0-smoothstep(0.0,0.30,age))*fade;
        heat = smoothstep(-0.03,0.20,age)*(1.0-smoothstep(0.20,0.83,age))*fade;
    }
    float motion = 1.0-smoothstep(0.0,0.14,abs(along-1.32*u_WaveProgress+0.16));
    head = max(head,motion*u_WaveIntensity);
    vec2 tilt = clamp(u_Tilt*0.102,-1.0,1.0);
    float reflection = 1.0-smoothstep(0.0,0.16,abs(along-0.48-dot(tilt,vec2(0.38,0.40))));
    float shine = min(1.0,length(tilt))*reflection;

    // Preserve the dark channel between the rails and the printed dot pattern.
    float amber = max(0.0,plate.r-plate.b);
    float trace = smoothstep(0.23,0.64,amber);
    float mesh = smoothstep(0.075,0.34,amber);
    vec3 light = vec3(1.0,0.76,0.42)*trace*head
               + vec3(0.76,0.30,0.045)*mesh*(heat+0.35*head)
               + vec3(0.55,0.32,0.13)*shine*mesh;
    gl_FragColor = vec4(plate+(1.0-plate)*min(light,vec3(1.0)),1.0);
}
