# Igniter 開発ガイド

Igniter は、タッチ・傾き・解錠・電源の接続と切断に反応する Android ライブ壁紙。ホーム画面を普段は静かに保ち、操作の瞬間にテーマ固有の動きを見せる。アイコンの読みやすさと省電力を優先する。

## 作業を始める前に

- 担当は Android・GPU エンジニアの PrismNexus。実装上の判断では描画負荷、消費電力、ホーム画面での視認性を重視する。
- このガイドと実装に食い違いがあれば、相違点を報告し、どちらに合わせるか確認する。記述に合わせるためにアプリの挙動を勝手に変更しない。
- `git status --short` と対象の差分を確認し、既存の作業を保持する。
- テーマの割り当ては `settings/WallpaperTheme.kt`、色別分類は `settings/SettingsActivity.kt` の `Tone`、描画条件は `IgniterWallpaperService.kt` と `renderer/IgniterRenderer.kt` で確認する。
- 以下の Kotlin ファイルは `app/src/main/java/com/gadgeski/igniter/`、リソースは `app/src/main/res/` を基準に表記する。テーマ数や機能の対応状況は、変更時に実装と照合する。

## 1. 担当箇所と技術構成

| 変更対象 | 確認するファイルと責務 |
| --- | --- |
| 起動・壁紙の適用 | `MainActivity.kt` が現在のテーマとサムネイルを表示し、Android のライブ壁紙プレビューへ案内する |
| 一覧・選択 | `settings/SettingsActivity.kt` が色別に絞り込み、選択時に保存する。`xml/wallpaper.xml` からも開ける |
| テーマ定義 | `settings/WallpaperTheme.kt` が素材、シェーダー、モーション設定を結び付ける |
| 壁紙エンジン | `IgniterWallpaperService.kt` が表示状態、入力、イベント受信、描画ループを管理する |
| 描画 | `renderer/IgniterRenderer.kt` が背景を描き、タッチ時だけ波紋を重ねる。テーマ切り替えと演出の時間も管理する |
| OpenGL ES 2.0 | `opengl/EglHelper.kt` が EGL14、`opengl/ShaderHelper.kt` がコンパイルとリンク、`opengl/TextureHelper.kt` がテクスチャを管理する |
| ビルド・依存関係 | `app/build.gradle.kts` と `gradle/libs.versions.toml` を参照。Kotlin、Compose Material 3、Coroutines、Hilt / KSP を使用。Hilt の起点は `IgniterApp.kt` |

### 設定の保存と UI

- `SharedPreferences` の `igniter_prefs` に、キー `selected_theme` で **enum の `name`** を保存する。既存の enum 名を変更する場合は保存値の移行を考慮する。未設定・未知の値は `CYBERPUNK` に戻る。
- `MainActivity` は `onResume()` で選択を読み直す。サービスは設定変更を監視し、描画可能なら GL スレッドで反映する。サーフェス作成時にも選択を読み込む。
- 現在の永続設定はテーマ選択のみ。ViewModel や Repository の導入は状態管理が複雑になった段階で再検討する。
- 画面は Jetpack Compose だけで実装し、XML レイアウトは追加しない。両 Activity とも `IgniterTheme(darkTheme = true, dynamicColor = false)` を使用。枠とタイルは対角を切り落とした `CutCornerShape`。新しい形状・書体・配色体系の導入前に確認する。
- `ui/theme/Type.kt` の見出しとテーマ名は Jersey 15、操作やラベルは等幅、本文は標準書体。フォントは `font/jersey15_regular.ttf`、ライセンスは `app/src/main/assets/licenses/jersey15/OFL.txt` に同梱する。
- アイコンは Glitch Voltage。変更時は `mipmap-anydpi-v26/` の通常・丸形定義、背景、各密度の通常・丸形・前景・単色版、`app/src/main/ic_launcher-playstore.png` を合わせて確認する。

## 2. テーマを追加・改修する

### 定義と素材

1. `WallpaperTheme` の対象エントリから `backgroundDrawableRes`、`thumbnailDrawableRes`、`backgroundFragmentShaderRes`、`rippleFragmentShaderRes`、任意の `maskDrawableRes` をたどる。
2. 背景は `drawable/bg_<name>.webp`（1400×3100）、一覧・起動画面用は `drawable/bg_<name>_thumb.webp`（298×660）。`<name>` は enum 名の小文字。現行26テーマすべてに専用サムネイルがある。背景差し替え時は同じ構図からサムネイルも更新する。
3. 新規・改名時は `displayName`、`description`、`Tone` を確認する。色別フィルターは **表示名** を大文字・小文字を区別せず照合する。`All` と意図した色グループの両方に表示されることを確かめる。
4. センサー反応は `waveBoostScale`、`minVisibleWaveAmplitude`、`maxWaveAmplitude`、`waterPulseDurationSec`、`minWaveRetriggerMs` で調整する。タッチ波紋の時間とは独立している。
5. `raw/background_vertex_shader.glsl` と `raw/ripple_vertex_shader.glsl` が各パスの共通頂点シェーダー。フラグメントシェーダーは参照元を検索してから変更する。共有できる処理は再利用し、特定の構図やマスクに依存する処理は専用にする。特に Bulkhead Frost の継ぎ目や Void Hull の金属反射は元画像に合わせて調整している。

**ファイル名だけで対象テーマを判断しない。** 例えば `SPLASHING_INK` の背景は `bg_ink_arc_fragment_shader.glsl`、`bg_splashing_ink_fragment_shader.glsl` を使うのは `ASH_CIRCUIT`。`MORNING_ROOM` の背景は `bg_window_shadow_fragment_shader.glsl`。

### マスクと座標

- 背景または波紋で `u_ThemeMask` が有効なら、`setTheme()` が `maskDrawableRes` を一度読み込む。両パスで同じテクスチャを共有する。未指定・読み込み失敗時はログに `Missing effect mask` が出る。
- 現行のマスクは次の8枚（700×1550）。各チャンネルの意味はシェーダーごとに異なる。数値を格納したマスクは可逆形式で保存し、色補正・ノイズ加工をかけない。

| テーマ | マスクのリソース名 |
| --- | --- |
| CYBERPUNK | `cyberpunk_routes` |
| SILENT_CITY | `silent_city_facades` |
| VIOLET_VENT | `violet_vent_routes` |
| MAGENTA_CORE | `magenta_cells` |
| IGNITION_LINE | `ignition_traces` |
| CHARCOAL_DRIFT | `charcoal_routes` |
| EMPTY_ARENA | `arena_routes` |
| BULKHEAD_FROST | `bulkhead_routes` |

- 構図やクロップを変更したら、マスクとシェーダー内の固定座標も見直す。視差で画像を動かす場合は UV に余白を取り、画像に固定するマスクには同じ座標変換を適用する。
- Silent City の解錠では R が外壁の範囲、G・B が奥行きに応じた投影倍率。空と道路を保ったまま角で影が折れ、屋上で消えることを確認する。Iris Core は同心円の境界、Morning Room は窓と葉影の位置が画像に依存する。

### 見た目の基準

- 下3分の1を暗く保ち、ドックとアイコンのラベルを読みやすくする。色相・彩度・光の位置・動きで既存テーマと差をつける。特にアンバー、紫〜マゼンタ、青の新規テーマは原則として避け、既存テーマの改修を優先する。波紋の色と形は背景に合わせる。
- 元素材を加工する場合は共通ノイズをソフトライト、不透明度20〜40%で重ねて質感を揃える。加工済み素材への二重適用を避ける。
- 走査線やグリッチは画像に焼き込むか、操作時だけ短く表示する。常時動き続けるオーバーレイは追加しない。

## 3. 描画とイベント

### シェーダーの参加条件

リンク後の uniform location が有効なときだけ値を渡す。未使用の宣言は最適化で消える場合がある。新しい演出もこの方式に合わせ、対応可否を示すフラグを enum に増やさない。

| uniform | 用途 |
| --- | --- |
| `u_Texture` / `u_ThemeMask` | 背景はテクスチャユニット0、任意マスクは1。マスクの location は背景・波紋で別々に取得する |
| `u_Resolution` | 背景・波紋の描画サイズ（px）。円形の波紋などで縦横比を補正する |
| `u_Tilt` | 背景用。平滑化した加速度の X・Y |
| `u_WaveIntensity` / `u_WaveProgress` / `u_EnableWaterMotion` | センサー由来の強度、進行度、しきい値を超えたときの有効値 |
| 背景の `u_Time` | サーフェス作成後の経過秒を周期内に収めた値。有効だと表示中は継続描画になる |
| 波紋の `u_Touch` / `u_Time` | 左上原点の正規化座標と最新タッチからの経過秒 |
| `u_ShutterTime` | 解錠からの経過秒。停止時は負値 |
| `u_Power` | 電源演出用の vec2。X は進行度 0〜1、Y は接続 +1・切断 −1。停止時は両方 0 |

### 入力と優先順位

- **タッチ** — `ACTION_DOWN`、`ACTION_MOVE` で最新の1点から再生し直す。同時に表示する波紋は最大1つ。配列で同時管理しない。`RIPPLE_DURATION`（2秒）以内に消し、背景の上に通常のアルファ合成で重ねる。
- **傾き・動き** — 加速度を `ALPHA` で平滑化。急な動きはサービスのしきい値とクールダウンを通し、Renderer のテーマ別設定で強度と再発火を制御する。
- **解錠** — 通常は `ACTION_USER_PRESENT`、Android の壁紙プレビューでは表示のたびに要求する。`SHUTTER_DURATION_SEC` は2.2秒。対応シェーダーはこの時間内に通常表示へ戻す。
- **電源** — 通常・プレビューともに `ACTION_POWER_CONNECTED` と `ACTION_POWER_DISCONNECTED` を受信する。現在の対応テーマは Iris Core のみ。接続は `CONNECT_MS`（3秒）、切断は `DISCONNECT_MS`（850ミリ秒）。新しい電源演出は前の電源演出を置き換え、解錠演出を中断する。電源演出中の解錠要求は無視する。非対応テーマでは通常の解錠処理を維持する。
- 実際の解錠は受信から200ミリ秒待ち、2.5秒以内に描画できた場合に1回だけ開始する。プレビューは待ち時間なし。プレビュー・電源の未処理要求は1秒で失効する。古い要求をホーム復帰時に再生しない。演出時間の計測は `SystemClock.elapsedRealtime()` に揃える。

## 4. 省電力とライフサイクル

- 描画は OpenGL ES 2.0 と GLSL で行う。`android.graphics.Canvas`、`SurfaceHolder.lockCanvas()`、CPU 側の粒子オブジェクト・物理演算は禁止。`GLSurfaceView` 本体は使わず、`GLSurfaceView.Renderer` インターフェースの実装のみ可。
- Engine ごとの単一 GL スレッドで EGL と GL を操作する。センサー・タッチ・受信コールバックから直接 GL を呼ばない。傾きは `@Volatile`、タッチ・動き・解錠・電源は `pendingStateLock` 経由で渡し、`applyPendingRendererUpdates()` で反映する。
- `onSurfaceCreated` で EGL と描画状態を初期化する。プログラムの作成・テクスチャ読み込み・location 取得は `setTheme()` に集約し、切り替え前に `release()` する。`onDrawFrame` ではオブジェクト生成、画像デコード、コンパイルを行わない。
- 表示中は `redrawRequested`、入力変化、`needsContinuousFrames()` のいずれかがあるときだけ描画する。継続条件は有効な背景の `u_Time`、波紋、センサーのパルス、解錠、電源演出。解錠や電源の演出に背景の `u_Time` を流用しない。
- 描画時は `swapBuffers()` と経過時間を考慮した `delay` で約60→30→15fpsに切り替える。直近の操作から2.2秒までは ACTIVE、8秒までは IDLE、その後は DEEP_IDLE。操作・演出開始時は `lastInteractionMs` を更新し、電源演出中も ACTIVE を維持する。静止時の `STATIC_HOLD` は入力を約66ミリ秒ごとに確認し、描画とスワップを省く。終了時は通常の絵を最後に1回描く。
- `onVisibilityChanged(false)` でセンサーと描画ループを停止する。`onSurfaceDestroyed` では未再生のシャッター要求だけを同じ Engine 内で期限まで残し、ほかの保留入力を消去する。実際の解錠要求は画面消灯時にも破棄する。GL スレッドで Renderer を解放してから EGL サーフェスを破棄する。Engine 終了時はリスナーと受信登録、EGL 全体、CoroutineScope、Executor も解放する。
- 解放時はテクスチャ・プログラム ID を 0、uniform・attribute location を −1 に戻す。新しい演出状態もリセットする。速度・寸法・色・時間は名前付き定数にし、null を安全に扱い、コメントには設計理由を書く。

## 5. 検証とコミット

リポジトリ直下で変更に応じて実行する。

```sh
git diff --check
./gradlew :app:assembleDebug :app:testDebugUnitTest
```

- GLSL は実行時にコンパイルされる。Gradle の成功だけでは描画を確認できない。対象テーマを開き、Logcat の `ShaderHelper`、`IgniterRenderer`、フレームモードのログを確認する。
- テーマ変更時は一覧・色別フィルター・選択の保存・再起動・他テーマからの切り替えを確認する。素材はコミット前に実機のホーム画面でアイコンやラベルとの重なり、一覧での見分けやすさを確認する。
- 演出変更時は対象の入力、連続操作、解錠と電源の競合、非表示からの復帰、終了後の残像と静止状態を確認する。プレビューでの再生と実機のイベント受信は区別して報告する。実機で確認できなかった点は明記する。
- コミットは `<prefix>: <要約>`、空行、理由と変更点の箇条書き。外観の変更では明暗の配置と意図を書く。接頭辞は `assets:`、`feat:`、`perf:`、`refactor:`、`docs:`。素材とコード、共通の仕組みと個別テーマは分ける。ステージした差分を `git diff --cached --check` と `git diff --cached --stat` で確認する。
