precision mediump float;
varying vec2 v_TexCoord;
uniform vec2 u_Touch;
uniform vec2 u_Resolution;
uniform float u_Time;

void main() {
    float aspect = u_Resolution.y / max(1.0, u_Resolution.x);
    vec2 scale = vec2(1.0, aspect);
    float age = u_Time - 1.24 * length((v_TexCoord - u_Touch) * scale);
    float rim = 1.0 - smoothstep(0.001, 0.009, abs(age));
    float halo = 1.0 - smoothstep(0.0, 0.058, abs(age));

    // Sample the arrival time at each block centre to leave a pixelated wake.
    vec2 grid = (v_TexCoord - vec2(0.24, 0.298)) * vec2(32.79, 72.60);
    vec2 cell = floor(grid);
    vec2 centre = (cell + 0.5 - grid) / vec2(32.79, 72.60) + v_TexCoord;
    float delay = fract(dot(cell, vec2(0.37, 0.61)));
    float elapsed = u_Time - 1.24 * length((centre - u_Touch) * scale) - 0.08 * delay;
    float trail = smoothstep(0.0, 0.065, elapsed) * (1.0 - smoothstep(0.07, 0.43, elapsed));
    float alpha = 0.57 * rim + 0.16 * halo + trail * (0.06 + 0.34 * delay);
    vec3 color = mix(vec3(0.06, 0.91, 0.48), vec3(0.82, 1.0, 0.86), rim);
    gl_FragColor = vec4(color, min(alpha, 0.85) * (1.0 - smoothstep(0.25, 2.0, u_Time)));
}
