// 背景テクスチャ用 霧（フォグ）フラグメントシェーダー
// 2層のタイルノイズで継ぎ目のない横流れの霧を合成し、下部3分の1を引き締める

precision mediump float;

uniform sampler2D u_Texture;   // 背景テクスチャ
uniform vec2 u_Tilt;           // デバイスの傾き（加速度: X, Y）
uniform float u_Time;          // 経過時間
uniform float u_WaveIntensity; // センサー由来のうねり強度（Opt-in）
varying vec2 v_TexCoord;       // 頂点シェーダーから受け取ったUV

// --- 空間・パララックス定数 ---
const float UV_MARGIN = 0.035;
const float PARALLAX_SCALE = 0.0035;
const float GRAVITY_NORM = 9.8;

// --- 霧のループ・スケール定数 ---
const float BASE_TILE = 8.0;
const float DETAIL_SCALE = 2.0;
const float DETAIL_TILE = 16.0;      // BASE_TILE * DETAIL_SCALE（定数畳み込み警告の回避）
const float LOOP_SECONDS = 180.0;
const vec2 FOG_UV_SCALE = vec2(3.2, 4.0);
const float FOG_PARALLAX_MULT = 1.6; // 背景より手前にある空気感を出すための視差倍率

// --- 乱数・補間定数 ---
// mediump でも精度落ちしない小さな素数スケールに調整
const vec2 HASH_DOT_VEC = vec2(1.897, 7.127);
const float HASH_SIN_MULT = 53.121;
const float HERMITE_A = 3.0;
const float HERMITE_B = 2.0;
const float LARGE_FOG_WEIGHT = 0.70;
const float SMALL_FOG_WEIGHT = 0.30;

// --- 霧の濃度・カラー定数 ---
const float DENSITY_MIN = 0.35;
const float DENSITY_MAX = 0.72;
const float BASE_FOG_STRENGTH = 0.65;
const float WAVE_FOG_BOOST = 0.25;
const float TILT_FOG_BOOST = 0.08;
const float MAX_FOG_OPACITY = 0.32;
const vec3 FOG_COLOR = vec3(0.52, 0.62, 0.70);

// --- 下部引き締め（AGENTS.md 4章準拠）定数 ---
const float BOTTOM_FADE_START = 0.55;
const float BOTTOM_FADE_END = 0.98;
const float BOTTOM_FOG_ATTENUATION = 0.20; // 下3分の1では霧を薄くして白浮きを防ぐ
const float BOTTOM_MIN_BRIGHTNESS = 0.65;  // ドック領域の暗さを確保

// --- ノイズ補助定数（マジックナンバー排除） ---
const vec2 OFFSET_X = vec2(1.0, 0.0);
const vec2 OFFSET_Y = vec2(0.0, 1.0);
const vec2 OFFSET_XY = vec2(1.0, 1.0);

// 周期 tileVec ごとに継ぎ目なく繰り返す疑似乱数
float hash2D(vec2 p, vec2 tileVec) {
    vec2 wrapped = mod(p, tileVec);
    return fract(sin(dot(wrapped, HASH_DOT_VEC)) * HASH_SIN_MULT);
}

// エルミート補間による滑らかな2Dバリューノイズ
float valueNoise2D(vec2 p, float tile) {
    vec2 tileVec = vec2(tile);
    vec2 i = floor(p);
    vec2 f = fract(p);

    vec2 u = f * f * (vec2(HERMITE_A) - vec2(HERMITE_B) * f);

    float a = hash2D(i, tileVec);
    float b = hash2D(i + OFFSET_X, tileVec);
    float c = hash2D(i + OFFSET_Y, tileVec);
    float d = hash2D(i + OFFSET_XY, tileVec);

    return mix(
        mix(a, b, u.x),
        mix(c, d, u.x),
        u.y
    );
}

void main() {
    // 1. パララックス計算（安全領域内でサンプリング）
    vec2 safeUV = mix(
        vec2(UV_MARGIN),
        vec2(1.0 - UV_MARGIN),
        v_TexCoord
    );

    vec2 parallaxOffset = vec2(u_Tilt.x, -u_Tilt.y) * PARALLAX_SCALE;
    vec2 baseUV = clamp(
        safeUV + parallaxOffset,
        vec2(UV_MARGIN),
        vec2(1.0 - UV_MARGIN)
    );

    // 2. 背景テクスチャのサンプリング
    vec4 rawSample = texture2D(u_Texture, baseUV);

    // 3. 180秒周期で継ぎ目なく横スクロールする霧UVの計算
    float loopedTime = mod(u_Time, LOOP_SECONDS);
    float scrollX = BASE_TILE * (loopedTime / LOOP_SECONDS);

    vec2 fogUV = v_TexCoord * FOG_UV_SCALE + parallaxOffset * FOG_PARALLAX_MULT * FOG_UV_SCALE;
    fogUV.x += scrollX;

    // 4. 大小2層の霧ノイズを合成
    float largeFog = valueNoise2D(fogUV, BASE_TILE);
    float smallFog = valueNoise2D(fogUV * DETAIL_SCALE, DETAIL_TILE);
    float density = largeFog * LARGE_FOG_WEIGHT + smallFog * SMALL_FOG_WEIGHT;
    float fogMask = smoothstep(DENSITY_MIN, DENSITY_MAX, density);

    // 5. センサー連動と下部減衰を反映した霧の不透明度計算
    float tiltFactor = clamp(length(u_Tilt) / GRAVITY_NORM, 0.0, 1.0);
    float bottomMask = smoothstep(BOTTOM_FADE_START, BOTTOM_FADE_END, v_TexCoord.y);
    float verticalWeight = mix(1.0, BOTTOM_FOG_ATTENUATION, bottomMask);

    float activeStrength = BASE_FOG_STRENGTH
                         + u_WaveIntensity * WAVE_FOG_BOOST
                         + tiltFactor * TILT_FOG_BOOST;
    float opacity = clamp(fogMask * activeStrength * verticalWeight, 0.0, MAX_FOG_OPACITY);

    // 6. 元画像と霧カラーの合成、および下部3分の1の引き締め
    vec3 finalColor = mix(rawSample.rgb, FOG_COLOR, opacity);
    finalColor *= mix(1.0, BOTTOM_MIN_BRIGHTNESS, bottomMask);

    gl_FragColor = vec4(clamp(finalColor, 0.0, 1.0), rawSample.a);
}