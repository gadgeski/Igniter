precision mediump float;
varying vec2 v_TexCoord;
uniform vec2 u_Touch;
uniform vec2 u_Resolution;
uniform float u_Time;

void main() {
    float t = u_Time;
    vec2 p = v_TexCoord - u_Touch;
    p.y *= u_Resolution.y / max(u_Resolution.x, 1.0);
    p.y -= 0.041 * t * t;
    float r = length(p);
    if (r > 0.47) {
        gl_FragColor = vec4(0.0);
        return;
    }
    float spin = dot(u_Touch, vec2(7.1, 4.9));
    float a = (r < 0.0002 ? 0.0 : atan(p.y, p.x)) + spin;
    float sector = fract(a * 0.159155) * 13.0;
    float n = floor(sector);
    float seed = fract(n * 0.618 + spin);
    float jitter = fract(n * 0.391 + 0.2);
    float x = r * (fract(sector) - 0.5 + (jitter - 0.5) * 0.54) * 0.48332;
    float open = 1.0 - pow(1.0 - min(t * 3.4, 1.0), 3.0);
    float retract = smoothstep(0.17 + 0.18 * jitter, 0.57 + 0.29 * seed, t);
    float pool = (0.074 + 0.013 * cos(a * 6.0) + 0.008 * sin(a * 11.0))
                 * (0.17 + 0.83 * open) * (1.0 - 0.44 * retract);
    float tip = (0.088 + 0.192 * seed * seed) * open + 0.06 * t;
    float width = mix(0.013 + 0.011 * jitter, 0.002, smoothstep(0.03, 0.15, r)) * (1.0 - retract);
    float stem = width - length(vec2(x, max(r - tip * (1.0 - retract), 0.0)));
    float drop = (0.006 + 0.009 * jitter) * open - length(vec2(x, (r - tip) * (0.55 + 0.45 * retract)));
    float dotInk = 0.005 * open - length(vec2(x + 0.108 * r, r - tip * 1.25));
    float join = max(0.0, 0.024 - abs(pool - r - stem));
    float field = max(max(pool - r, stem) + join * join / 0.096, max(drop, dotInk));
    float ink = smoothstep(-0.0018, 0.0018, field);
    float dots = 1.0 - smoothstep(0.2, 0.29, length(fract(p * 75.0) - 0.5));
    float halo = (1.0 - smoothstep(0.0, 0.089, abs(r - (0.25 + 0.025 * sin(5.0 * a)) * open))) * dots * open;
    float light = (1.0 - smoothstep(0.0, 0.005, abs(field - 0.003))) * (0.5 + 0.5 * sin(4.0 * a));
    vec3 color = mix(vec3(0.55, 0.013, 0.34), vec3(1.0, 0.035, 0.46), smoothstep(-0.05, 0.08, r - p.y));
    color += light * vec3(0.20, 0.29, 0.42);
    float alpha = max(ink, 0.48 * halo) * (1.0 - smoothstep(0.58, 1.96, t));
    gl_FragColor = vec4(color, alpha);
}
