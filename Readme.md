# Igniter ⚡️

**タッチ、傾き、ロック解除に反応する Android ライブ壁紙。** 26種類のテーマから、ホーム画面に合う一枚を選べます。

| Iris Core | Silent City | Morning Room | Flower Storm |
| :---: | :---: | :---: | :---: |
| <img src="app/src/main/res/drawable/bg_iris_core_thumb.webp" width="144" alt="赤とシアンが縁取る同心円"> | <img src="app/src/main/res/drawable/bg_silent_city_thumb.webp" width="144" alt="紫の空を囲む高層ビル"> | <img src="app/src/main/res/drawable/bg_morning_room_thumb.webp" width="144" alt="窓から差す朝日と壁に映る葉影"> | <img src="app/src/main/res/drawable/bg_flower_storm_thumb.webp" width="144" alt="暗い枝の間を舞うピンクの花びら"> |

上の画像はテーマ一覧で使っている静止画です。壁紙を表示すると、OpenGL ES 2.0 と GLSL が端末の動きや操作に合わせて光や影を描きます。

## 壁紙に設定する

1. Igniter を開き、**Choose theme** をタップします。初期テーマは **Cyberpunk** です。
2. **THEME INDEX** でテーマをタップすると、その場で選択が保存されます。**DONE** で戻り、**CURRENT THEME** で選んだ絵柄を確認します。
3. **Set wallpaper** で Android のプレビューを開き、壁紙を適用します。壁紙の一覧が開いた場合は **Igniter** を選んでください。

一度適用した後は、アプリで別のテーマを選ぶだけで壁紙が切り替わります。

## 演出を試す

- **画面に触れる**　タップやスワイプのたびに、最後に触れた位置からテーマごとに色や形の違う波紋が広がります。
- **端末を傾ける**　絵柄に合わせて背景の位置や光の反射が変わります。端末を大きく動かすと、短いうねりや光の変化も楽しめます。
- **ロックを解除する**　Silent City では角ばった影がビルの外壁を上り、屋上で消えます。Morning Room では葉の影を残したまま、窓からの光が壁を横切ります。対応テーマでは Android の壁紙プレビューを開いたときにも演出が再生されます。
- **電源をつなぐ・外す**　Iris Core 専用の演出です。壁紙を表示したまま電源をつなぐと、リングが回転してシアンの光が外へ広がります。外すと赤い光が中心へ引き戻されます。

壁紙が見えない間は描画ループとセンサーを停止します。表示中も動きが落ち着くと描画頻度を下げ、静止できるテーマでは最後の一枚を保持します。

## テーマ一覧

**All** で全26テーマを表示できます。色で探すときは次の6つのフィルターを使います。

| フィルター | テーマ |
| --- | --- |
| Amber | Ember Line、Amber Iris、Morning Room、Splashing Ink |
| Cyan / Blue | Ignition Line、Cobalt Circuit、Bulkhead Frost、Abyss Tide |
| Violet | Silent City、Summer Beach、Large Paint、Violet Vent、Magenta Core、Flower Storm、Empty Arena |
| Green | Sunlight Trees、Viridian Line、Jade Conduit |
| Mono | Sparkling Sky、Iris Core、Void Hull、Ash Circuit、Night Ascent、Charcoal Drift |
| Rose | Cyberpunk、Crimson Window |

## ビルドと実機確認

Android 11（API 30）以上で、ライブ壁紙と OpenGL ES 2.0 に対応した端末が対象です。傾きの演出には加速度センサーを使います。

Android Studio でリポジトリのルートを開き、Android SDK Platform 35 を用意して Gradle を同期します。実機を選んで `app` を実行すると、上の手順で壁紙を試せます。

コマンドラインでデバッグ APK を作成し、ローカルのユニットテストを実行する場合は、ルートで次を実行します。

```sh
./gradlew :app:assembleDebug :app:testDebugUnitTest
```

Windows では `gradlew.bat` を使います。APK の出力先は `app/build/outputs/apk/debug/app-debug.apk` です。シェーダーは実行時にコンパイルされるため、描画は実機で確認してください。

## 開発資料

- [プロジェクト構成とテーマ別のシェーダー対応表](STRUCTURE.md)
- [開発ガイドと変更時のチェック項目](AGENTS.md)
- 見出しとテーマ名に使用している Jersey 15 の [SIL Open Font License 1.1](app/src/main/assets/licenses/jersey15/OFL.txt)
