// Morning Room: keep the projected window aligned with the photographed wall.
precision mediump float;
uniform sampler2D u_Texture;
uniform vec2 u_Tilt;
uniform float u_ShutterTime;
uniform float u_WaveIntensity;
uniform float u_WaveProgress;
varying vec2 v_TexCoord;

const float UV_MARGIN = 0.035;
const float PARALLAX = 0.0035;
const float OPEN_TIME = 1.15;
const float RELEASE_TIME = 2.20;
const float PI = 3.141593;
const float MOTION_GAIN = 0.27;
const float SOFTNESS = 0.028;
const vec2 MAIN_PANE = vec2(0.46, 0.755);
const vec2 SIDE_PANE = vec2(0.235, 0.33);
const vec2 FRONT = vec2(0.83, 0.15);
const float LINTEL_SLOPE = 0.29;
const float LINTEL_HEIGHT = 0.465;
const vec2 WALL_END = vec2(0.59, 0.63);
const vec2 SHADOW_RANGE = vec2(0.105, 0.30);
const vec3 SUNLIGHT = vec3(0.56, 0.44, 0.25);

float pane(float x, vec2 edges) {
    return smoothstep(edges.x - SOFTNESS, edges.x + SOFTNESS, x)
         * (1.0 - smoothstep(edges.y - SOFTNESS, edges.y + SOFTNESS, x));
}

void main() {
    vec2 shift = clamp(vec2(u_Tilt.x, -u_Tilt.y) * PARALLAX, -UV_MARGIN, UV_MARGIN);
    vec2 uv = mix(vec2(UV_MARGIN), vec2(1.0 - UV_MARGIN), v_TexCoord) + shift;
    vec4 room = texture2D(u_Texture, uv);
    // A single sweep on unlock. No clock is needed while the room is still.
    float opening = smoothstep(0.0, OPEN_TIME, u_ShutterTime);
    float release = 1.0 - smoothstep(OPEN_TIME, RELEASE_TIME, u_ShutterTime);
    float front = mix(FRONT.x, FRONT.y, opening);
    float sweep = smoothstep(front - SOFTNESS, front + SOFTNESS, uv.x) * release;
    float pulse = MOTION_GAIN * u_WaveIntensity * max(0.0, sin(PI * u_WaveProgress));
    float panes = pane(uv.x, MAIN_PANE) + pane(uv.x, SIDE_PANE);
    float top = LINTEL_HEIGHT - LINTEL_SLOPE * uv.x;
    float wall = smoothstep(top - SOFTNESS, top + SOFTNESS, uv.y)
               * (1.0 - smoothstep(WALL_END.x, WALL_END.y, uv.y));
    // Retain leaf silhouettes and the plaster texture, protecting bright highlights.
    float transmission = smoothstep(SHADOW_RANGE.x, SHADOW_RANGE.y, room.r);
    float light = panes * wall * transmission * max(sweep, pulse);
    room.rgb += (1.0 - room.rgb) * SUNLIGHT * light;
    gl_FragColor = room;
}
