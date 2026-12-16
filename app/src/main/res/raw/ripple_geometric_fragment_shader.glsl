// 八角形・六角形ジオメトリック衝撃波（ハードSFパルス）波紋シェーダー
// タップ位置から鋭い多角形の二重レーザー衝撃波が急加速・減速しながら拡散する

precision mediump float;

varying vec2 v_TexCoord;

uniform vec2 u_Touch;
uniform float u_Time;
uniform vec2 u_Resolution;

// --- 形状切り替え定数 (0.0 = 八角形 Octagon / 1.0 = 六角形 Hexagon) ---
const float USE_HEXAGON = 0.0;

// --- 時間・イージング定数（IgniterRenderer.RIPPLE_DURATION = 2.0f に準拠） ---
const float RIPPLE_DURATION = 2.0;
const float FADE_IN_END = 0.04;
const float EXPAND_MAX_RADIUS = 0.26;   // 衝撃波の最大到達サイズ
const float ECHO_DELAY_RATIO = 0.78;    // 内側を追従するエコー波の半径比率

// --- 幾何学・SDF定数 ---
const float OCTAGON_FACTOR = 0.41421356; // tan(PI / 8) = sqrt(2) - 1
const vec2 HEX_VECTOR = vec2(0.8660254, 0.5); // cos(30deg), sin(30deg)

const float MAIN_LINE_WIDTH = 0.0020;    // 外側の鋭いレーザー芯の太さ
const float ECHO_LINE_WIDTH = 0.0045;    // 内側の柔らかい残響波の太さ
const float AA_SMOOTH = 0.0012;          // アンチエイリアス幅
const float INNER_GLOW_FALLOFF = 28.0;   // リング内側の淡いエネルギー減衰

// --- 頂点ハイライト＆カラー定数（冷徹なホワイト〜アイスシアン） ---
const vec3 PULSE_CORE_COLOR = vec3(0.90, 0.97, 1.00); // 芯と頂点はほぼ純白に近い冷光
const vec3 PULSE_TINT_COLOR = vec3(0.42, 0.80, 0.98); // 余韻とエコー波はアイスシアン
const float VERTEX_BOOST_STRENGTH = 0.65;             // 多角形の「角」をキラッと光らせる強度
const float MASTER_OPACITY = 0.82;

// 正八角形の距離関数（上下左右＋斜め45度の直線エッジ）
float sdOctagon(vec2 p) {
    vec2 q = abs(p);
    float d1 = max(q.x, q.y);
    float d2 = (q.x + q.y) * 0.70710678; // 1 / sqrt(2)
    return max(d1, d2);
}

// 正六角形の距離関数（ハニカム構造向け）
float sdHexagon(vec2 p) {
    vec2 q = abs(p);
    return max(q.x * HEX_VECTOR.x + q.y * HEX_VECTOR.y, q.y);
}

// 多角形の「角（頂点）」付近だけを抽出するハイライト計算
float getVertexHighlight(vec2 p, float polyDist) {
    if (polyDist <= 0.0001) return 0.0;
    vec2 n = abs(p) / polyDist;
    if (USE_HEXAGON > 0.5) {
        // 六角形の頂点付近でピークになるマスク
        float hexCorner = 1.0 - abs(n.x - 0.5) * 2.5;
        return clamp(hexCorner, 0.0, 1.0);
    } else {
        // 八角形の8つの角（tan(PI/8) 付近）でピークになるマスク
        float ratio = min(n.x, n.y) / max(n.x, n.y);
        float octCorner = 1.0 - abs(ratio - OCTAGON_FACTOR) * 4.5;
        return clamp(octCorner, 0.0, 1.0);
    }
}

void main() {
    if (u_Resolution.y <= 0.0 || u_Time < 0.0 || u_Time > RIPPLE_DURATION) {
        gl_FragColor = vec4(0.0);
        return;
    }

    // 1. アスペクト比補正
    float aspect = u_Resolution.x / u_Resolution.y;
    vec2 p = v_TexCoord - u_Touch;
    p.x *= aspect;

    // 2. 多角形距離（polyDist）の算出と早期カリング
    float polyDist = (USE_HEXAGON > 0.5) ? sdHexagon(p) : sdOctagon(p);
    if (polyDist > EXPAND_MAX_RADIUS + 0.03) {
        gl_FragColor = vec4(0.0);
        return;
    }

    // 3. 急加速 → 余韻減速イージング (Quartic Out: 初速が鋭く、終盤ゆっくり広がる)
    float t = clamp(u_Time / RIPPLE_DURATION, 0.0, 1.0);
    float invT = 1.0 - t;
    float easeOut = 1.0 - (invT * invT * invT * invT);

    float mainRadius = EXPAND_MAX_RADIUS * easeOut;
    float echoRadius = mainRadius * ECHO_DELAY_RATIO;

    // フェード包絡線
    float fadeIn = smoothstep(0.0, FADE_IN_END, u_Time);
    float fadeOut = invT * invT; // 二次曲線でスッと自然に消える
    float envelope = fadeIn * fadeOut;

    // 4. メイン衝撃波（カミソリのように鋭い外周レーザーエッジ）
    float mainDiff = abs(polyDist - mainRadius);
    float mainRing = 1.0 - smoothstep(MAIN_LINE_WIDTH - AA_SMOOTH, MAIN_LINE_WIDTH + AA_SMOOTH, mainDiff);

    // メインリングのすぐ内側にだけ引く薄いシアンヴェール（衝撃波の厚み演出）
    float innerTrail = step(polyDist, mainRadius) * exp(-(mainRadius - polyDist) * INNER_GLOW_FALLOFF) * 0.28;

    // 5. エコー波（少し内側を追いかけるサブパルス）
    float echoDiff = abs(polyDist - echoRadius);
    float echoRing = (1.0 - smoothstep(ECHO_LINE_WIDTH - AA_SMOOTH, ECHO_LINE_WIDTH + AA_SMOOTH, echoDiff)) * 0.45;

    // 6. 頂点スパーク（八角形・六角形の「角」だけをキラッと強調）
    float cornerSpark = getVertexHighlight(p, polyDist) * mainRing * VERTEX_BOOST_STRENGTH;

    // 7. カラーとアルファの最終合成
    float combinedShape = clamp(mainRing + innerTrail + echoRing + cornerSpark, 0.0, 1.0);
    float coreMix = clamp(mainRing * 0.75 + cornerSpark, 0.0, 1.0);
    vec3 finalColor = mix(PULSE_TINT_COLOR, PULSE_CORE_COLOR, coreMix);

    float finalAlpha = combinedShape * envelope * MASTER_OPACITY;
    gl_FragColor = vec4(finalColor * finalAlpha, finalAlpha);
}