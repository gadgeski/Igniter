precision mediump float;
varying vec2 v_TexCoord;
uniform sampler2D u_Texture;
uniform sampler2D u_ThemeMask;
uniform float u_ShutterTime;
uniform float u_WaveIntensity;
uniform float u_WaveProgress;
uniform vec2 u_Tilt;

const float T_DECAY_END = 2.2;

float packet(float age) {
    return smoothstep(-0.052, 0.0, age) * (1.0 - smoothstep(0.0, 0.26, age));
}

// A short acknowledgement on the two controller packages.
float chip(vec2 p, vec2 at, float t) {
    vec2 d = abs(p - at);
    float edge = max(d.x, d.y);
    return (1.0 - smoothstep(0.029, 0.046, edge)) * packet(t);
}

void main() {
    vec2 uv = v_TexCoord;
    vec3 plate = texture2D(u_Texture, uv).rgb;
    vec3 bus = texture2D(u_ThemeMask, uv).rgb;
    vec2 p = uv * vec2(1.0, 2.214286);
    float t = u_ShutterTime;
    // B stores arrival time along each polyline, including covered sections.
    float signal = 0.0;
    if (t >= 0.0 && t < T_DECAY_END) {
        float head = packet(t - 0.07 - 1.87 * bus.b);
        float reply = packet(t - 1.07 - 0.86 * (1.0 - bus.b));
        float fade = 1.0 - smoothstep(1.94, T_DECAY_END, t);
        signal = max(head, 0.45 * reply) * fade;
        float ack = chip(p, vec2(0.764, 0.443), t - 0.608)
                  + chip(p, vec2(0.284, 1.768), t - 0.737);
        plate += vec3(0.42, 0.22, 0.04) * ack;
    }
    vec2 tilt = clamp(u_Tilt * 0.102, -1.0, 1.0);
    float shine = 1.0 - smoothstep(0.0, 0.16, abs(p.y - 0.47 * p.x - 0.91 - dot(tilt, vec2(0.64, 0.52))));
    plate += vec3(0.15, 0.105, 0.054) * shine * min(length(tilt), 1.0) * (plate.g + 0.32 * bus.g);
    float motion = packet(u_WaveProgress - 0.05 - 0.66 * bus.b);
    signal = max(signal, 0.43 * u_WaveIntensity * motion);
    vec3 light = vec3(0.92, 0.71, 0.31) * bus.r + vec3(0.64, 0.245, 0.023) * bus.g;
    gl_FragColor = vec4(plate + signal * light, 1.0);
}
