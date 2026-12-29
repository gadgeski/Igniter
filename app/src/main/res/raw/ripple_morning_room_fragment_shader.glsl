// A soft rim of morning light, fading before the next touch.
precision mediump float;
uniform vec2 u_Touch;
uniform float u_Time;
uniform vec2 u_Resolution;
varying vec2 v_TexCoord;

const float DURATION = 2.0;
const float SPEED = 0.34;
const float RIM_WIDTH = 0.009;
const float HALO_WIDTH = 0.055;
const float FLASH_TIME = 0.36;
const vec3 SUN = vec3(1.0, 0.85, 0.58);
const vec3 CREAM = vec3(1.0, 0.95, 0.78);
const float RIM_ALPHA = 0.19;
const float HALO_ALPHA = 0.11;
const float FLASH_ALPHA = 0.32;

void main() {
    vec2 delta = v_TexCoord - u_Touch;
    delta.x *= u_Resolution.x / max(u_Resolution.y, 1.0);
    float radius = length(delta);
    float edge = abs(radius - SPEED * u_Time);
    float rim = 1.0 - smoothstep(0.0, RIM_WIDTH, edge);
    float halo = 1.0 - smoothstep(0.0, HALO_WIDTH, edge);
    float flash = (1.0 - smoothstep(0.0, HALO_WIDTH, radius))
                * (1.0 - smoothstep(0.0, FLASH_TIME, u_Time));
    float fade = 1.0 - smoothstep(0.0, DURATION, u_Time);
    float alpha = max(FLASH_ALPHA * flash, RIM_ALPHA * rim + HALO_ALPHA * halo);
    gl_FragColor = vec4(mix(SUN, CREAM, max(rim, flash)), alpha * fade);
}
