// 背景テクスチャ用 窓枠の影（ウィンドウシャドウ）フラグメントシェーダー
// 斜めに傾いた格子状の柔らかい影をゆっくり揺らし、下部3分の1を引き締める

precision mediump float;

uniform sampler2D u_Texture;   // 背景テクスチャ
uniform vec2 u_Tilt;           // デバイスの傾き（加速度: X, Y）
uniform float u_Time;          // 経過時間
uniform float u_WaveIntensity; // センサー由来のうねり強度（Opt-in）
uniform vec2 u_Resolution;     // 画面解像度（Opt-in: 未バインド環境へのフォールバック付き）
varying vec2 v_TexCoord;       // 頂点シェーダーから受け取ったUV

// --- 空間・パララックス定数 ---
const float UV_MARGIN = 0.035;
const float PARALLAX_SCALE = 0.0035;
const float GRAVITY_NORM = 9.8;
const float FALLBACK_ASPECT = 0.46;     // u_Resolution 未供給時のスマホ縦画面標準比率 (約 9:19.5)
const float SHADOW_PARALLAX_MULT = 1.8; // 遮蔽物が手前にある奥行きを出すための視差倍率
const vec2 UV_CENTER = vec2(0.5, 0.5);

// --- 周期・ドリフト（揺らぎ）定数 ---
const float TWO_PI = 6.2831853;         // 2.0 * PI（定数畳み込み警告の回避）
const float LOOP_SECONDS = 120.0;
const float DRIFT_AMP_X = 0.022;
const float DRIFT_AMP_Y = 0.010;
const float DRIFT_PHASE_OFFSET_Y = 1.0;

// --- 窓枠の回転定数（angle = -0.35 rad を事前計算して毎ピクセルの三角関数を削減） ---
const float ANGLE_COS = 0.9393727;      // cos(-0.35)
const float ANGLE_SIN = -0.3428978;     // sin(-0.35)

// --- 3本の影バンド形状定数（縦2本・横1本） ---
const float BAND1_CENTER = -0.14;
const float BAND1_WIDTH = 0.020;
const float BAND1_SOFTNESS = 0.030;

const float BAND2_CENTER = 0.13;
const float BAND2_WIDTH = 0.026;
const float BAND2_SOFTNESS = 0.030;

const float BAND3_CENTER = 0.05;
const float BAND3_WIDTH = 0.018;
const float BAND3_SOFTNESS = 0.025;

// --- 領域減衰マスク定数 ---
const vec2 REGION_CENTER = vec2(0.48, 0.58);
const vec2 REGION_SCALE = vec2(1.0, 1.2);
const float REGION_FADE_START = 0.27;
const float REGION_FADE_END = 0.75;

// --- 影の濃度・カラー定数 ---
const float BASE_SHADOW_STRENGTH = 0.75;
const float WAVE_SHADOW_BOOST = 0.20;
const float TILT_SHADOW_BOOST = 0.08;
const float MAX_SHADOW_OPACITY = 0.35;
const vec3 SHADOW_COLOR = vec3(0.045, 0.065, 0.105);

// --- 下部引き締め（AGENTS.md 4章準拠）定数 ---
const float BOTTOM_FADE_START = 0.55;
const float BOTTOM_FADE_END = 0.98;
const float BOTTOM_MIN_BRIGHTNESS = 0.65; // ドック・アイコン領域の視認性を確保

// 柔らかい帯状の影マスクを生成（組み込み関数 distance との名前衝突を回避）
float calcShadowBand(float coord, float center, float width, float softness) {
    float dist = abs(coord - center);
    return 1.0 - smoothstep(width, width + softness, dist);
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

    // 3. アスペクト比補正（背景パスで u_Resolution が未供給でも破綻しない安全設計）
    float aspect = (u_Resolution.y > 1.0)
        ? (u_Resolution.x / u_Resolution.y)
        : FALLBACK_ASPECT;

    vec2 centeredUV = v_TexCoord - UV_CENTER;
    vec2 p = vec2(centeredUV.x * aspect, centeredUV.y);

    // 手前の窓枠として背景よりわずかに大きく視差を乗せる
    p += parallaxOffset * SHADOW_PARALLAX_MULT;

    // 4. 120秒周期で元の位置へ滑らかに戻るドリフト移動
    float loopedTime = mod(u_Time, LOOP_SECONDS);
    float phase = TWO_PI * (loopedTime / LOOP_SECONDS);
    vec2 drift = vec2(
        DRIFT_AMP_X * sin(phase),
        DRIFT_AMP_Y * sin(phase + DRIFT_PHASE_OFFSET_Y)
    );
    p -= drift;

    // 5. 窓枠の影を斜めに回転
    vec2 q = vec2(
        ANGLE_COS * p.x - ANGLE_SIN * p.y,
        ANGLE_SIN * p.x + ANGLE_COS * p.y
    );

    // 6. 縦2本・横1本の影バンドを生成して合成
    float shadow1 = calcShadowBand(q.x, BAND1_CENTER, BAND1_WIDTH, BAND1_SOFTNESS);
    float shadow2 = calcShadowBand(q.x, BAND2_CENTER, BAND2_WIDTH, BAND2_SOFTNESS);
    float shadow3 = calcShadowBand(q.y, BAND3_CENTER, BAND3_WIDTH, BAND3_SOFTNESS);
    float shadow = max(max(shadow1, shadow2), shadow3);

    // 7. 画面端で自然に薄くする領域マスク
    vec2 regionUV = (v_TexCoord - REGION_CENTER) * REGION_SCALE;
    float regionMask = 1.0 - smoothstep(REGION_FADE_START, REGION_FADE_END, length(regionUV));
    shadow *= regionMask;

    // 8. センサー連動を反映した影の不透明度計算
    float tiltFactor = clamp(length(u_Tilt) / GRAVITY_NORM, 0.0, 1.0);
    float activeStrength = BASE_SHADOW_STRENGTH
                         + u_WaveIntensity * WAVE_SHADOW_BOOST
                         + tiltFactor * TILT_SHADOW_BOOST;
    float opacity = clamp(shadow * activeStrength, 0.0, MAX_SHADOW_OPACITY);

    // 9. 元画像への影合成と、下部3分の1の引き締め
    // 完全に真っ黒な背景領域が SHADOW_COLOR で逆に青白く浮くのを防ぐため min を併用
    vec3 shadowedColor = mix(rawSample.rgb, min(rawSample.rgb, SHADOW_COLOR), opacity);

    float bottomMask = smoothstep(BOTTOM_FADE_START, BOTTOM_FADE_END, v_TexCoord.y);
    vec3 finalColor = shadowedColor * mix(1.0, BOTTOM_MIN_BRIGHTNESS, bottomMask);

    gl_FragColor = vec4(clamp(finalColor, 0.0, 1.0), rawSample.a);
}