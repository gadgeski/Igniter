precision mediump float;
varying vec2 v_TexCoord;
uniform sampler2D u_Texture;
uniform float u_ShutterTime;
uniform vec2 u_Tilt;
uniform float u_WaveIntensity;
uniform float u_WaveProgress;
float beam(float t){
    return smoothstep(-0.085,0.0,t)*(1.0-smoothstep(0.0,0.4,t));
}
float jade(vec3 c){
    return smoothstep(0.048,0.21,c.g-0.7*c.r-0.3*c.b);
}
void main(){
    vec2 uv=v_TexCoord;
    vec3 base=texture2D(u_Texture,uv).rgb;
    float t=u_ShutterTime;
    float line=jade(base);
    float travel=uv.y*1.56+(1.0-uv.x)*0.44;
    float pulse=0.0;
    if(t>=0.0 && t<2.2){
        float forward=beam(t-0.84*travel);
        float back=beam(t-1.76+0.63*travel);
        pulse=max(forward,0.6*back);
    }
    float wave=beam((u_WaveProgress-0.5)*1.9+travel-1.0);
    pulse=max(pulse,wave*u_WaveIntensity);
    vec2 tilt=clamp(u_Tilt*0.102,-1.0,1.0);
    float shine=1.0-smoothstep(0.0,0.22,abs(travel-1.0-dot(tilt,vec2(0.55,0.32))));
    base+=vec3(0.15,0.42,0.33)*shine*min(length(tilt),1.0)*(line+base.g);
    if(pulse>0.0){
        vec2 dx=vec2(0.005,0.0),dy=vec2(0.0,0.00226);
        float halo=jade(texture2D(u_Texture,uv+dx).rgb)+jade(texture2D(u_Texture,uv-dx).rgb)
                  +jade(texture2D(u_Texture,uv+dy).rgb)+jade(texture2D(u_Texture,uv-dy).rgb);
        base+=pulse*(vec3(0.61,0.94,0.82)*line+vec3(0.008,0.071,0.045)*halo);
    }
    gl_FragColor=vec4(base,1.0);
}
