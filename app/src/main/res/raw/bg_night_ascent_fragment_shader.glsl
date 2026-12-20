precision mediump float;
varying vec2 v_TexCoord;
uniform sampler2D u_Texture;
uniform float u_ShutterTime;
uniform vec2 u_Tilt;
uniform float u_WaveIntensity;
uniform float u_WaveProgress;

void main() {
    vec2 uv = v_TexCoord;
    vec3 color = texture2D(u_Texture, uv).rgb;
    float t = u_ShutterTime;
    vec2 tilt = clamp(u_Tilt * 0.102, -1.0, 1.0);
    float lit = smoothstep(0.13, 0.52, color.r);
    float level = uv.y - 0.20 * abs(uv.x - 0.52);
    float reflection = 1.0 - smoothstep(0.0, 0.16, abs(uv.x - 0.52 - 0.42 * tilt.x + 0.2 * tilt.y));
    float flash = 1.0 - smoothstep(0.0, 0.12, abs(level - 0.92 + 0.73 * u_WaveProgress));
    color += vec3(0.32, 0.34, 0.28) * lit * (reflection * length(tilt) + flash * u_WaveIntensity);
    if (t >= 0.0 && t < 2.2) {
        float fade = 1.0 - smoothstep(1.42, 2.2, t);
        float age = t - 0.12 - (0.87 - level) * 2.05;
        float ascent = smoothstep(-0.08, 0.04, age) * (1.0 - smoothstep(0.08, 0.65, age));
        color += vec3(0.55, 0.49, 0.35) * lit * ascent * fade;

        // Move the haze behind a stationary print screen.
        float x = uv.x - 0.39 * t;
        float y = uv.y - 0.755 + 0.126 * t - 0.105 * uv.x;
        y += 0.024 * sin(9.0*x) + 0.009 * sin(25.0*x + t);
        float front = 1.0 - smoothstep(-0.23, 0.19, x);
        float haze = front * smoothstep(0.0, 0.65, t) * fade;
        float wisps = 1.0 - smoothstep(0.0, 0.084, abs(y));
        wisps += 0.45 * (1.0 - smoothstep(0.0, 0.036, abs(y + 0.113 + 0.023 * sin(13.0*x))));
        vec2 grid = uv * vec2(116.0, 256.86);
        grid.x += mod(floor(grid.y), 2.0) * 0.5;
        float dots = 1.0 - smoothstep(0.16, 0.47, length(fract(grid)-0.5));
        color += vec3(0.74, 0.49, 0.29) * haze * wisps * (0.29 + 0.71*dots);
    }
    gl_FragColor = vec4(color, 1.0);
}
