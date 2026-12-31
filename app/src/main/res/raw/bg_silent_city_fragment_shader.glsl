precision mediump float;

uniform sampler2D u_Texture;
uniform vec2 u_Tilt;
uniform float u_ShutterTime;
uniform float u_WaveProgress;
uniform float u_WaveIntensity;
varying vec2 v_TexCoord;

const float UV_MARGIN = 0.035;
const float PARALLAX = 0.0035;
const float UNLOCK_DURATION = 2.2;
const float MOTION_GAIN = 0.38;
const vec2 DOCK_FADE = vec2(0.64, 0.93);
const float DOCK_DIM = 0.26;
const vec2 SHADOW_PATH = vec2(1.16, -0.20);
const float SHADOW_WIDTH = 0.092;
const float PENUMBRA = 0.007;
const float SHADOW_DEPTH = 0.57;
const float EDGE_WIDTH = 0.012;
const vec3 EDGE_COLOR = vec3(0.10, 0.15, 0.23);
const vec2 SKY_RANGE = vec2(0.24, 0.56);
const float SKY_GAIN = 0.22;

// Fold the travelling shadow at the corners of the two prominent towers.
float facadeOffset(float x) {
    const vec2 left = vec2(0.18, 0.31);
    const vec2 right = vec2(0.62, 0.82);
    const float slope = 0.42;
    const float street = 0.38;
    return slope * (abs(x - street) - clamp(x - left.x, 0.0, left.y - left.x)
                   - clamp(x - right.x, 0.0, right.y - right.x));
}

void main() {
    vec2 offset = clamp(vec2(u_Tilt.x, -u_Tilt.y) * PARALLAX, -UV_MARGIN, UV_MARGIN);
    vec2 uv = mix(vec2(UV_MARGIN), vec2(1.0 - UV_MARGIN), v_TexCoord) + offset;
    vec3 city = texture2D(u_Texture, uv).rgb;
    bool unlock = u_ShutterTime >= 0.0 && u_ShutterTime < UNLOCK_DURATION;
    if (unlock || u_WaveIntensity > 0.0) {
        float progress = unlock ? u_ShutterTime / UNLOCK_DURATION : u_WaveProgress;
        float strength = unlock ? 1.0 : MOTION_GAIN * u_WaveIntensity;
        float front = mix(SHADOW_PATH.x, SHADOW_PATH.y, progress);
        float d = uv.y - facadeOffset(uv.x) - front;
        float shade = 1.0 - smoothstep(SHADOW_WIDTH - PENUMBRA, SHADOW_WIDTH, abs(d));
        float edge = 1.0 - smoothstep(0.0, EDGE_WIDTH, abs(d - SHADOW_WIDTH));
        // Preserve the pale sky and pick out window reflections on the trailing edge.
        float sky = smoothstep(SKY_RANGE.x, SKY_RANGE.y, city.g);
        float gain = strength * mix(1.0, SKY_GAIN, sky);
        city *= 1.0 - SHADOW_DEPTH * shade * gain;
        city += EDGE_COLOR * edge * gain * city.b;
    }
    city *= 1.0 - DOCK_DIM * smoothstep(DOCK_FADE.x, DOCK_FADE.y, v_TexCoord.y);
    gl_FragColor = vec4(city, 1.0);
}
