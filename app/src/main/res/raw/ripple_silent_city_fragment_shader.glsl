precision mediump float;

uniform vec2 u_Touch;
uniform vec2 u_Resolution;
uniform float u_Time;
varying vec2 v_TexCoord;

const float DURATION = 2.0;
const float SPEED = 0.40;
const float DIAGONAL = 0.707107;
const float RIM_WIDTH = 0.004;
const float TRAIL_WIDTH = 0.049;
const float DOT_ROWS = 104.0;
const vec2 DOT_RADIUS = vec2(0.20, 0.38);
const vec3 INK = vec3(0.48, 0.55, 0.88);
const vec3 RIM = vec3(0.92, 0.87, 1.0);
const float RIM_ALPHA = 0.43;
const float INK_ALPHA = 0.37;

void main() {
    vec2 delta = (v_TexCoord - u_Touch) * u_Resolution / max(1.0, u_Resolution.y);
    vec2 p = abs(delta);
    // Octagonal wavefront with a stationary print screen behind the rim.
    float distanceToTouch = max(max(p.x, p.y), (p.x + p.y) * DIAGONAL);
    float d = u_Time * SPEED - distanceToTouch;
    float rim = 1.0 - smoothstep(0.0, RIM_WIDTH, abs(d));
    float trail = step(0.0, d) * (1.0 - smoothstep(0.0, TRAIL_WIDTH, d));
    vec2 cell = fract(mat2(DIAGONAL, DIAGONAL, -DIAGONAL, DIAGONAL) * delta * DOT_ROWS) - 0.5;
    float dots = 1.0 - smoothstep(DOT_RADIUS.x, DOT_RADIUS.y, length(cell));
    float alpha = max(RIM_ALPHA * rim, INK_ALPHA * trail * dots);
    gl_FragColor = vec4(mix(INK, RIM, rim), alpha * (1.0 - smoothstep(0.0, DURATION, u_Time)));
}
