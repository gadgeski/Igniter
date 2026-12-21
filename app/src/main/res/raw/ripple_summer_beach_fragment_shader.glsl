precision highp float;
varying vec2 v_TexCoord;
uniform sampler2D u_Texture;
uniform vec2 u_Touch;
uniform vec2 u_Resolution;
uniform float u_Time;

void main() {
    vec2 uv = v_TexCoord;
    float onSea = smoothstep(0.585,0.615,u_Touch.y);
    vec2 d = uv-u_Touch;
    d.y *= u_Resolution.y/max(u_Resolution.x,1.0)*mix(1.0,2.65,onSea);
    float r = length(d);
    float age = u_Time-r*1.72;
    float front = 1.0-smoothstep(0.0,0.065,abs(age));
    float wake = 1.0-smoothstep(0.0,0.105,abs(age-0.19));
    float fade = 1.0-smoothstep(0.08,1.92,u_Time);
    float water = smoothstep(0.596,0.612,uv.y);
    float surface = mix(1.0,water,onSea);
    vec3 ink = texture2D(u_Texture,uv).rgb;
    float mask = smoothstep(0.03,0.18,max(ink.r,ink.b));
    float offset = 0.0038*(front-0.6*wake)*water*fade;
    vec3 bent = texture2D(u_Texture,uv+vec2(0.0,offset)).rgb;
    vec3 glow = mix(vec3(0.94,0.56,0.64),vec3(1.0,0.78,0.40),water);
    float crest = 1.0-smoothstep(0.0,0.018,abs(age));
    vec3 color = mix(bent,glow,0.25+0.61*crest);
    float alpha = mix(0.38,0.89,water)*(front+0.52*wake);
    gl_FragColor = vec4(color,alpha*fade*surface*mask);
}
