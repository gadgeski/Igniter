// 背景テクスチャ用 オーロラ（極光）フラグメントシェーダー
// 画面上部に2色のオーロラ帯をゆっくり揺らし、下部3分の1を引き締める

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
const float AURORA_PARALLAX_MULT = 0.6; // 遠景の空にある奥行きを出すための視差倍率

// --- 周期・位相定数 ---
const float TWO_PI = 6.2831853;         // 2.0 * PI（定数畳み込み警告の回避）
const float LOOP_SECONDS = 36.0;        // 1周する秒数

// --- オーロラ波形の歪み定数 ---
const float WAVE1_AMP = 0.075;
const float WAVE1_FREQ = 5.0;
const float WAVE2_AMP = 0.032;
const float WAVE2_FREQ = 11.0;
const float WAVE2_PHASE_MULT = 2.0;
const float BAND_INNER_RATIO = 0.20;

// --- 2本のオーロラ帯の配置定数 ---
const float BAND_A_BASE_Y = 0.20;
const float BAND_A_WIDTH = 0.14;
const float BAND_A_OFFSET = 0.0;

const float BAND_B_BASE_Y = 0.34;
const float BAND_B_WIDTH = 0.11;
const float BAND_B_OFFSET = 1.7;

// --- 光の筋（シマー）定数 ---
const float SHIMMER_BASE = 0.58;
const float SHIMMER_AMP = 0.42;
const float SHIMMER_HALF = 0.5;
const float SHIMMER_FREQ_X = 38.0;
const float SHIMMER_PHASE_MULT = 2.0;

// --- 領域減衰マスク定数 ---
const float SKY_FADE_START = 0.45;
const float SKY_FADE_END = 0.68;
const float EDGE_FADE_WIDTH = 0.08;

// --- 発光強度・カラー定数 ---
const float BASE_AURORA_STRENGTH = 0.32; // 平常時の控えめな発光強度
const float WAVE_AURORA_BOOST = 0.18;    // センサー反応時の発光ブースト
const float TILT_AURORA_BOOST = 0.06;    // 傾きに応じた微細なツヤ変化
const float MAX_AURORA_STRENGTH = 0.52;
const vec3 GREEN_AURORA_COLOR = vec3(0.06, 0.70, 0.55);
const vec3 BLUE_AURORA_COLOR = vec3(0.18, 0.36, 0.75);

// --- 下部引き締め（AGENTS.md 4章準拠）定数 ---
const float BOTTOM_FADE_START = 0.55;
const float BOTTOM_FADE_END = 0.98;
const float BOTTOM_MIN_BRIGHTNESS = 0.65; // ドック・アイコン領域の視認性を確保

// 2種類の周期波でしなるオーロラの帯マスクを生成（組み込み関数 distance との名前衝突を回避）
float calcAuroraBand(vec2 uv, float baseY, float width, float phase, float offset) {
    float center = baseY
                 + WAVE1_AMP * sin(uv.x * WAVE1_FREQ + phase + offset)
                 + WAVE2_AMP * sin(uv.x * WAVE2_FREQ - phase * WAVE2_PHASE_MULT + offset);
    float dist = abs(uv.y - center);
    return 1.0 - smoothstep(width * BAND_INNER_RATIO, width, dist);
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

    // 3. 90秒周期で滑らかに循環するオーロラ位相と遠景視差UVの計算
    float loopedTime = mod(u_Time, LOOP_SECONDS);
    float phase = TWO_PI * (loopedTime / LOOP_SECONDS);
    vec2 auroraUV = v_TexCoord + parallaxOffset * AURORA_PARALLAX_MULT;

    // 4. 青緑（上段）と青紫（下段）の2本のオーロラ帯を生成
    float bandA = calcAuroraBand(auroraUV, BAND_A_BASE_Y, BAND_A_WIDTH, phase, BAND_A_OFFSET);
    float bandB = calcAuroraBand(auroraUV, BAND_B_BASE_Y, BAND_B_WIDTH, phase, BAND_B_OFFSET);

    // 5. 縦方向の細かい光の筋（カーテン状の揺らぎ）を計算
    float shimmerWave = SHIMMER_HALF + SHIMMER_HALF * sin(auroraUV.x * SHIMMER_FREQ_X + phase * SHIMMER_PHASE_MULT);
    float shimmer = SHIMMER_BASE + SHIMMER_AMP * shimmerWave;

    // 6. 空領域（画面上部）と左右端のフェードマスク計算
    float skyMask = 1.0 - smoothstep(SKY_FADE_START, SKY_FADE_END, v_TexCoord.y);
    float edgeMask = smoothstep(0.0, EDGE_FADE_WIDTH, v_TexCoord.x)
                   * smoothstep(0.0, EDGE_FADE_WIDTH, 1.0 - v_TexCoord.x);

    // 7. センサー連動を反映した発光強度とオーロラカラーの合成
    float tiltFactor = clamp(length(u_Tilt) / GRAVITY_NORM, 0.0, 1.0);
    float activeStrength = clamp(
        BASE_AURORA_STRENGTH + u_WaveIntensity * WAVE_AURORA_BOOST + tiltFactor * TILT_AURORA_BOOST,
        0.0,
        MAX_AURORA_STRENGTH
    );

    vec3 auroraColor = GREEN_AURORA_COLOR * bandA + BLUE_AURORA_COLOR * bandB;
    float maskWeight = activeStrength * shimmer * skyMask * edgeMask;
    vec3 glow = clamp(auroraColor * maskWeight, 0.0, 1.0);

    // 8. スクリーン合成による柔らかい発光加算と、下部3分の1の引き締め
    vec3 litColor = rawSample.rgb + (vec3(1.0) - rawSample.rgb) * glow;

    float bottomMask = smoothstep(BOTTOM_FADE_START, BOTTOM_FADE_END, v_TexCoord.y);
    vec3 finalColor = litColor * mix(1.0, BOTTOM_MIN_BRIGHTNESS, bottomMask);

    gl_FragColor = vec4(clamp(finalColor, 0.0, 1.0), rawSample.a);
}