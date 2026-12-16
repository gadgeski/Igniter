// タクティカル・ロックオン（照準レティクル展開）波紋シェーダー
// 外側からタップ座標へ回転しながら収束し、ロック確定後にフェードアウトする

precision mediump float;

varying vec2 v_TexCoord;

uniform vec2 u_Touch;
uniform float u_Time;
uniform vec2 u_Resolution;

// --- 時間・イージング定数（IgniterRenderer.RIPPLE_DURATION = 2.0f に準拠） ---
const float RIPPLE_DURATION = 2.0;
const float SNAP_DURATION = 0.28;       // ロックオン収束にかかる秒数
const float EXP_DECAY_RATE = 10.0;      // 急減速のキレを決める係数
const float FADE_IN_END = 0.06;
const float FADE_OUT_START = 0.45;

// --- レティクル形状・サイズ定数（画面短辺基準の正規化スケール） ---
const float START_ROTATION_RAD = 0.785398; // 初期回転角（45度 = PI / 4）
const float BRACKET_START_SIZE = 0.110;    // 展開開始時の枠サイズ
const float BRACKET_LOCK_SIZE = 0.036;     // ロック確定時の枠サイズ
const float BRACKET_THICKNESS = 0.0022;    // L字ラインの太さ
const float BRACKET_GAP_RATIO = 0.48;      // 四隅のL字にするための中央抜き比率
const float AA_SMOOTH = 0.0012;            // アンチエイリアス幅

// --- 十字ティック（目盛り）＆ センタードット定数 ---
const float TICK_INNER = 0.050;
const float TICK_OUTER = 0.068;
const float TICK_THICKNESS = 0.0015;
const float CENTER_DOT_RADIUS = 0.0032;

// --- 外周パルスリング定数 ---
const float RING_BASE_RADIUS = 0.042;
const float RING_EXPAND_RANGE = 0.140;
const float RING_THICKNESS = 0.0015;

// --- カラー定数（冷徹なアイスシアン〜ホワイト） ---
const vec3 RETICLE_BASE_COLOR = vec3(0.55, 0.88, 1.0);
const vec3 LOCK_FLASH_COLOR = vec3(0.92, 0.98, 1.0);
const float FLASH_PEAK_TIME = 0.24;
const float FLASH_WIDTH = 0.14;
const float MASTER_OPACITY = 0.85;

// 2D回転ヘルパー
vec2 rotate2D(vec2 p, float angle) {
    float s = sin(angle);
    float c = cos(angle);
    return vec2(p.x * c - p.y * s, p.x * s + p.y * c);
}

void main() {
    if (u_Resolution.y <= 0.0 || u_Time < 0.0 || u_Time > RIPPLE_DURATION) {
        gl_FragColor = vec4(0.0);
        return;
    }

    // 1. アスペクト比補正（どの端末でも完全な正方形・真円にする）
    float aspect = u_Resolution.x / u_Resolution.y;
    vec2 p = v_TexCoord - u_Touch;
    p.x *= aspect;

    // 早期カリング（レティクル範囲外のピクセル計算をスキップしてGPU負荷を節約）
    float dist = length(p);
    if (dist > 0.22) {
        gl_FragColor = vec4(0.0);
        return;
    }

    // 2. イージング計算（高速収束 → ピタッと停止）
    float snapProgress = clamp(u_Time / SNAP_DURATION, 0.0, 1.0);
    float snapEase = 1.0 - exp(-EXP_DECAY_RATE * snapProgress);

    // 全体のフェードイン・フェードアウト包絡線
    float fadeIn = smoothstep(0.0, FADE_IN_END, u_Time);
    float fadeOut = 1.0 - smoothstep(FADE_OUT_START, RIPPLE_DURATION, u_Time);
    float envelope = fadeIn * fadeOut;

    // 3. 四隅のL字コーナーブラケット（45度から0度へ回転しながら収束）
    float currentAngle = mix(START_ROTATION_RAD, 0.0, snapEase);
    vec2 rotP = abs(rotate2D(p, currentAngle)); // 対称性を利用して第1象限だけで計算

    float boxSize = mix(BRACKET_START_SIZE, BRACKET_LOCK_SIZE, snapEase);
    float boxDist = abs(max(rotP.x, rotP.y) - boxSize);
    float boxLine = 1.0 - smoothstep(BRACKET_THICKNESS - AA_SMOOTH, BRACKET_THICKNESS + AA_SMOOTH, boxDist);

    // 辺の中央をくり抜いて「四隅のL字金具」にする
    float cornerGap = boxSize * BRACKET_GAP_RATIO;
    float cornerMask = step(cornerGap, min(rotP.x, rotP.y));
    // ↑ min側ではなく「少なくとも一方がcornerGap以上、かつ角付近」を残すため max側で判定
    float isCorner = smoothstep(cornerGap - AA_SMOOTH, cornerGap + AA_SMOOTH, rotP.x)
                   * smoothstep(boxSize + BRACKET_THICKNESS + AA_SMOOTH, boxSize + BRACKET_THICKNESS - AA_SMOOTH, rotP.y)
                   + smoothstep(cornerGap - AA_SMOOTH, cornerGap + AA_SMOOTH, rotP.y)
                   * smoothstep(boxSize + BRACKET_THICKNESS + AA_SMOOTH, boxSize + BRACKET_THICKNESS - AA_SMOOTH, rotP.x);
    float brackets = boxLine * clamp(isCorner, 0.0, 1.0);

    // 4. 上下左右の極細ティックマーク（目盛り線：回転せず軸固定で外から刺さる）
    vec2 absP = abs(p);
    float tickSlide = mix(0.025, 0.0, snapEase);
    float tickAxis = min(absP.x, absP.y);
    float tickSpan = max(absP.x, absP.y);
    float tickLine = 1.0 - smoothstep(TICK_THICKNESS - AA_SMOOTH, TICK_THICKNESS + AA_SMOOTH, tickAxis);
    float tickRange = smoothstep(TICK_INNER + tickSlide - AA_SMOOTH, TICK_INNER + tickSlide + AA_SMOOTH, tickSpan)
                    * (1.0 - smoothstep(TICK_OUTER + tickSlide - AA_SMOOTH, TICK_OUTER + tickSlide + AA_SMOOTH, tickSpan));
    float ticks = tickLine * tickRange * 0.75;

    // 5. センター・マイクロドット
    float centerDot = 1.0 - smoothstep(CENTER_DOT_RADIUS - AA_SMOOTH, CENTER_DOT_RADIUS + AA_SMOOTH, dist);

    // 6. ロック確定時に広がる極細スキャンリング
    float ringProgress = clamp(u_Time / RIPPLE_DURATION, 0.0, 1.0);
    float ringEase = 1.0 - pow(1.0 - ringProgress, 3.0);
    float ringRadius = RING_BASE_RADIUS + RING_EXPAND_RANGE * ringEase;
    float ringLine = (1.0 - smoothstep(RING_THICKNESS - AA_SMOOTH, RING_THICKNESS + AA_SMOOTH, abs(dist - ringRadius)))
                   * (1.0 - ringProgress) * 0.55;

    // 7. 合成とロック完了時の瞬間ホワイトフラッシュ
    float shapeAlpha = clamp(brackets + ticks + centerDot + ringLine, 0.0, 1.0);
    float lockFlash = exp(-pow((u_Time - FLASH_PEAK_TIME) / FLASH_WIDTH, 2.0));
    vec3 color = mix(RETICLE_BASE_COLOR, LOCK_FLASH_COLOR, lockFlash * 0.75);

    float finalAlpha = shapeAlpha * envelope * MASTER_OPACITY;
    gl_FragColor = vec4(color * finalAlpha, finalAlpha);
}