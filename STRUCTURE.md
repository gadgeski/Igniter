# Igniter のプロジェクト構成

[使い方とビルド](Readme.md) · [テーマ別の対応表](#テーマ別の対応表) · [開発ガイド](AGENTS.md)

Igniter は `:app` の単一モジュールです。テーマを選ぶ Compose 画面と、Android が起動するライブ壁紙サービスが、保存したテーマ名を通じて連携します。

## ディレクトリ

```text
Igniter/
├── settings.gradle.kts
├── build.gradle.kts
├── gradle/                         依存関係のバージョンと Gradle Wrapper
├── gradlew / gradlew.bat
└── app/
    ├── build.gradle.kts            SDK・プラグイン・依存関係
    └── src/
        ├── main/
        │   ├── AndroidManifest.xml
        │   ├── java/com/gadgeski/igniter/
        │   │   ├── IgniterApp.kt
        │   │   ├── MainActivity.kt
        │   │   ├── IgniterWallpaperService.kt
        │   │   ├── settings/       テーマ定義と選択画面
        │   │   ├── ui/theme/       Compose の配色・書体
        │   │   ├── renderer/       描画と演出の進行
        │   │   └── opengl/         EGL・シェーダー・テクスチャ
        │   ├── res/
        │   │   ├── drawable/       壁紙・サムネイル・マスク
        │   │   ├── raw/            GLSL
        │   │   ├── xml/            壁紙のメタデータ・バックアップ設定
        │   │   ├── font/           Jersey 15
        │   │   ├── values/         文字列・色・Android テーマ
        │   │   ├── drawable-nodpi/ アイコン背景
        │   │   └── mipmap-*/       ランチャーアイコン
        │   ├── assets/licenses/    フォントのライセンス
        │   └── ic_launcher-playstore.png
        ├── test/                   ローカルのユニットテスト
        └── androidTest/            端末上のインストルメンテーションテスト
```

[app/build.gradle.kts](app/build.gradle.kts) で `minSdk = 30`、`compileSdk = 35`、`targetSdk = 35` を設定します。プラグインとライブラリのバージョンは [libs.versions.toml](gradle/libs.versions.toml)、Hilt の起点は [IgniterApp.kt](app/src/main/java/com/gadgeski/igniter/IgniterApp.kt) です。

## テーマの選択から適用まで

1. [MainActivity.kt](app/src/main/java/com/gadgeski/igniter/MainActivity.kt) は `onResume()` で選択を読み直し、サムネイルを表示します。**Choose theme** で [SettingsActivity.kt](app/src/main/java/com/gadgeski/igniter/settings/SettingsActivity.kt) を開きます。[wallpaper.xml](app/src/main/res/xml/wallpaper.xml) もこの設定画面を指定しています。
2. 一覧では `Tone` が [WallpaperTheme.kt](app/src/main/java/com/gadgeski/igniter/settings/WallpaperTheme.kt) の `displayName` を大文字・小文字を区別せず照合します。タップ時に `SharedPreferences` の `igniter_prefs` → `selected_theme` へ enum の `name` を保存します。未設定・未知の値は `CYBERPUNK` に戻ります。
3. **Set wallpaper** は [AndroidManifest.xml](app/src/main/AndroidManifest.xml) に登録された `IgniterWallpaperService` を指定して Android のプレビューを開きます。直接開けない場合はライブ壁紙の選択画面に移ります。
4. [IgniterWallpaperService.kt](app/src/main/java/com/gadgeski/igniter/IgniterWallpaperService.kt) はサーフェス作成時に選択を読み込みます。適用後の変更も監視し、描画できる状態なら GL スレッドで `setTheme()` を呼び、再描画を要求します。

表示名の変更は色別フィルターに、enum 名の変更は保存済み設定に影響します。アプリ画面の配色や文字を変える場合は [ui/theme](app/src/main/java/com/gadgeski/igniter/ui/theme) を参照してください。

## テーマ別の対応表

割り当ては [WallpaperTheme.kt](app/src/main/java/com/gadgeski/igniter/settings/WallpaperTheme.kt) が基準です。表は enum の定義順で、背景と波紋のリンクは各ファイル名の末尾 `_fragment_shader.glsl` を省略しています。解錠欄の ○ は背景で `u_ShutterTime` を使うテーマです。

| テーマ | 背景 | 波紋 | マスク | 解錠 |
| --- | --- | --- | --- | :---: |
| Cyberpunk | [bg_cyberpunk_bus](app/src/main/res/raw/bg_cyberpunk_bus_fragment_shader.glsl) | [ripple_cyberpunk_bus](app/src/main/res/raw/ripple_cyberpunk_bus_fragment_shader.glsl) | [cyberpunk_routes](app/src/main/res/drawable/cyberpunk_routes.png) | ○ |
| Summer Beach | [bg_beach](app/src/main/res/raw/bg_beach_fragment_shader.glsl) | [ripple_summer_beach](app/src/main/res/raw/ripple_summer_beach_fragment_shader.glsl) | — | ○ |
| Flower Storm | [bg_flower_storm](app/src/main/res/raw/bg_flower_storm_fragment_shader.glsl) | [ripple_petal_burst](app/src/main/res/raw/ripple_petal_burst_fragment_shader.glsl) | — | ○ |
| Silent City | [bg_silent_city](app/src/main/res/raw/bg_silent_city_fragment_shader.glsl) | [ripple_silent_city](app/src/main/res/raw/ripple_silent_city_fragment_shader.glsl) | [silent_city_facades](app/src/main/res/drawable/silent_city_facades.webp) | ○ |
| Sparkling Sky | [bg_aurora](app/src/main/res/raw/bg_aurora_fragment_shader.glsl) | [ripple_sparkling_sky](app/src/main/res/raw/ripple_sparkling_sky_fragment_shader.glsl) | — | — |
| Sunlight Trees | [bg_sunlight_trees](app/src/main/res/raw/bg_sunlight_trees_fragment_shader.glsl) | [ripple_sunlight_trees](app/src/main/res/raw/ripple_sunlight_trees_fragment_shader.glsl) | — | ○ |
| Splashing Ink | [bg_ink_arc](app/src/main/res/raw/bg_ink_arc_fragment_shader.glsl) | [ripple_ink_arc](app/src/main/res/raw/ripple_ink_arc_fragment_shader.glsl) | — | ○ |
| Large Paint | [bg_ink_burst](app/src/main/res/raw/bg_ink_burst_fragment_shader.glsl) | [ripple_ink_burst](app/src/main/res/raw/ripple_ink_burst_fragment_shader.glsl) | — | ○ |
| Violet Vent | [bg_violet_vent](app/src/main/res/raw/bg_violet_vent_fragment_shader.glsl) | [ripple_violet_vent](app/src/main/res/raw/ripple_violet_vent_fragment_shader.glsl) | [violet_vent_routes](app/src/main/res/drawable/violet_vent_routes.png) | ○ |
| Magenta Core | [bg_magenta_core](app/src/main/res/raw/bg_magenta_core_fragment_shader.glsl) | [ripple_magenta_core](app/src/main/res/raw/ripple_magenta_core_fragment_shader.glsl) | [magenta_cells](app/src/main/res/drawable/magenta_cells.png) | ○ |
| Ignition Line | [bg_ignition_line](app/src/main/res/raw/bg_ignition_line_fragment_shader.glsl) | [ripple_ignition_line](app/src/main/res/raw/ripple_ignition_line_fragment_shader.glsl) | [ignition_traces](app/src/main/res/drawable/ignition_traces.png) | ○ |
| Ember Line | [bg_ember_line](app/src/main/res/raw/bg_ember_line_fragment_shader.glsl) | [ripple_ember_line](app/src/main/res/raw/ripple_ember_line_fragment_shader.glsl) | — | ○ |
| Viridian Line | [bg_viridian_line](app/src/main/res/raw/bg_viridian_line_fragment_shader.glsl) | [ripple_viridian_line](app/src/main/res/raw/ripple_viridian_line_fragment_shader.glsl) | — | ○ |
| Iris Core | [bg_iris_core](app/src/main/res/raw/bg_iris_core_fragment_shader.glsl) | [ripple_iris_core](app/src/main/res/raw/ripple_iris_core_fragment_shader.glsl) | — | ○ |
| Amber Iris | [bg_amber_iris](app/src/main/res/raw/bg_amber_iris_fragment_shader.glsl) | [ripple_amber_iris](app/src/main/res/raw/ripple_amber_iris_fragment_shader.glsl) | — | ○ |
| Cobalt Circuit | [bg_cobalt_circuit](app/src/main/res/raw/bg_cobalt_circuit_fragment_shader.glsl) | [ripple_cobalt_circuit](app/src/main/res/raw/ripple_cobalt_circuit_fragment_shader.glsl) | — | ○ |
| Void Hull | [bg_void_hull](app/src/main/res/raw/bg_void_hull_fragment_shader.glsl) | [ripple_void_hull](app/src/main/res/raw/ripple_void_hull_fragment_shader.glsl) | — | ○ |
| Ash Circuit | [bg_splashing_ink](app/src/main/res/raw/bg_splashing_ink_fragment_shader.glsl) | [ripple_geometric](app/src/main/res/raw/ripple_geometric_fragment_shader.glsl) | — | — |
| Abyss Tide | [bg_fog](app/src/main/res/raw/bg_fog_fragment_shader.glsl) | [ripple_splashing_ink](app/src/main/res/raw/ripple_splashing_ink_fragment_shader.glsl) | — | — |
| Night Ascent | [bg_night_ascent](app/src/main/res/raw/bg_night_ascent_fragment_shader.glsl) | [ripple_night_ascent](app/src/main/res/raw/ripple_night_ascent_fragment_shader.glsl) | — | ○ |
| Charcoal Drift | [bg_charcoal_drift](app/src/main/res/raw/bg_charcoal_drift_fragment_shader.glsl) | [ripple_charcoal_drift](app/src/main/res/raw/ripple_charcoal_drift_fragment_shader.glsl) | [charcoal_routes](app/src/main/res/drawable/charcoal_routes.png) | ○ |
| Jade Conduit | [bg_jade_conduit](app/src/main/res/raw/bg_jade_conduit_fragment_shader.glsl) | [ripple_jade_conduit](app/src/main/res/raw/ripple_jade_conduit_fragment_shader.glsl) | — | ○ |
| Crimson Window | [bg_crimson_window](app/src/main/res/raw/bg_crimson_window_fragment_shader.glsl) | [ripple_crimson_window](app/src/main/res/raw/ripple_crimson_window_fragment_shader.glsl) | — | ○ |
| Empty Arena | [bg_empty_arena](app/src/main/res/raw/bg_empty_arena_fragment_shader.glsl) | [ripple_empty_arena](app/src/main/res/raw/ripple_empty_arena_fragment_shader.glsl) | [arena_routes](app/src/main/res/drawable/arena_routes.png) | ○ |
| Bulkhead Frost | [bg_bulkhead](app/src/main/res/raw/bg_bulkhead_fragment_shader.glsl) | [ripple_bulkhead_frost](app/src/main/res/raw/ripple_bulkhead_frost_fragment_shader.glsl) | [bulkhead_routes](app/src/main/res/drawable/bulkhead_routes.png) | ○ |
| Morning Room | [bg_window_shadow](app/src/main/res/raw/bg_window_shadow_fragment_shader.glsl) | [ripple_morning_room](app/src/main/res/raw/ripple_morning_room_fragment_shader.glsl) | — | ○ |

### 素材を差し替えるとき

- **背景と一覧画像**　[drawable](app/src/main/res/drawable) の `bg_<name>.webp`（1400×3100）と `bg_<name>_thumb.webp`（298×660）は同じ構図で用意します。`<name>` は enum 名の小文字です。元の画素数で ARGB 4バイト換算すると、一覧用は1枚約0.79 MBで、背景の約22分の1です。
- **シェーダー**　画像とシェーダーで名前が異なる場合があります。例えば Splashing Ink の背景は `bg_ink_arc` で、`bg_splashing_ink` は Ash Circuit が使います。共通の頂点シェーダーは [背景用](app/src/main/res/raw/background_vertex_shader.glsl) と [波紋用](app/src/main/res/raw/ripple_vertex_shader.glsl) の2本です。
- **位置合わせ**　マスクは8テーマで使用し、各700×1550です。Silent City では R が外壁の範囲、G・B が投影倍率を表します。構図を変えたら、影が空や道路に漏れないか確認します。視差を付ける場合は、[Morning Room](app/src/main/res/raw/bg_window_shadow_fragment_shader.glsl) の `UV_MARGIN` のように画像端に移動分の余白を確保します。

## 描画とイベントの流れ

各 `WallpaperService.Engine` が単一の GL スレッドを持ちます。[EglHelper.kt](app/src/main/java/com/gadgeski/igniter/opengl/EglHelper.kt) が EGL14 のコンテキストとサーフェスを管理し、[IgniterRenderer.kt](app/src/main/java/com/gadgeski/igniter/renderer/IgniterRenderer.kt) が OpenGL ES 2.0 で描画します。

1. **テーマを読み込む**　`setTheme()` が旧リソースを解放し、[ShaderHelper.kt](app/src/main/java/com/gadgeski/igniter/opengl/ShaderHelper.kt) でプログラムを作成します。[TextureHelper.kt](app/src/main/java/com/gadgeski/igniter/opengl/TextureHelper.kt) で背景を読み込み、背景か波紋で `u_ThemeMask` が有効ならマスクも読み込みます。
2. **入力を受け取る**　Engine は傾きの最新値と、タッチ・端末の動き・解錠・電源の保留イベントを保持します。GL スレッドの `applyPendingRendererUpdates()` がまとめて Renderer に渡します。
3. **描画する**　`onDrawFrame()` が背景を描き、タッチ波紋の再生中だけ波紋をアルファ合成します。背景はテクスチャユニット0、両パスで共有するマスクは1です。描画後に `swapBuffers()` で表示します。

| 入力 | 処理と確認ポイント |
| --- | --- |
| タッチ | `ACTION_DOWN` / `ACTION_MOVE` で最新の1点から波紋を再生。最長2秒。 |
| 加速度 | 平滑化した傾きを `u_Tilt` に渡す。急な動きへの反応は `WallpaperTheme` の強度・持続時間・再発火間隔で調整する。 |
| 解錠 | 通常は `ACTION_USER_PRESENT`、Android のプレビューでは表示時に要求。`u_ShutterTime` の再生枠は2.2秒。 |
| 電源 | `ACTION_POWER_CONNECTED` / `ACTION_POWER_DISCONNECTED` を通常・プレビューともに受信。Iris Core の `u_Power` は接続3秒、切断850ミリ秒。 |

実際の解錠は通知から200ミリ秒後以降、2.5秒以内に描画できる最初のフレームで開始します。未再生の要求は同じ Engine のサーフェス再作成をまたいで保持し、画面消灯時に取り消します。プレビューは待ち時間なしで、プレビューと電源の未処理要求は1秒で失効します。Iris Core では新しい電源演出が進行中の演出を置き換え、電源演出中の解錠要求は無視されます。

### 再描画と停止

- 表示中は再描画要求、入力変化、`needsContinuousFrames()` のいずれかで描画します。背景の `u_Time` の有効性はリンク後の location で判定します。波紋、センサー由来のパルス、解錠、電源演出の再生中も描画を続けます。
- 継続描画の目標は直近の操作から2.2秒まで約60fps、8秒まで約30fps、その後は約15fpsです。電源演出中は約60fpsを維持します。`STATIC_HOLD` では約66ミリ秒ごとに入力を確認し、描画とバッファ交換を省きます。
- 非表示時はセンサーと描画ループを停止します。サーフェス破棄時にはシャッター以外の保留入力を消去し、Renderer のリソースを解放してから EGL サーフェスを破棄します。

## 変更後の検証

[ビルド手順](Readme.md#ビルドと実機確認) と [開発ガイド](AGENTS.md) を参照してください。[PendingShutterTest](app/src/test/java/com/gadgeski/igniter/PendingShutterTest.kt) は解錠要求の待ち時間、失効、電源演出との競合を検証します。GLSL のコンパイルや見た目は検証しません。

描画に問題があれば、実機で対象テーマに切り替え、Logcat の `ShaderHelper` でコンパイル・リンク結果、`IgniterRenderer` でテーマとマスクの読み込みを確認します。解錠や電源の演出はプレビューと適用後のホーム画面の両方で試し、終了後の残像とフレームモードも確認します。
