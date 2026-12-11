# Paper Math for Photoshop

LaTeXの数式を、Photoshopの本文へ文字として組み込むプラグインです。数式を1つのフォントグリフに変換し、同じテキストレイヤー上でLaTeXへ戻して編集できます。

制作物ごとに数式フォントを作り、使う式を少しずつ追加します。一度割り当てた文字コードと数式の対応を保持し、フォントと対応表を制作物のアセットとして管理します。

Paper Math turns LaTeX expressions into individual OpenType glyphs for native Photoshop text, with a persistent LaTeX/PUA mapping for reverse conversion.

**Windowsプレビュー / 0.8.2。** Windows 10・Photoshop 27.4.0で、CCX導入、UDTを使わない起動、配布ZIPを別フォルダーへ展開したセットアップ・起動・変換／復元について成功報告があります。別PCでの初回導入確認はこれからです。

## 重要：My Type Foundryとの連携と混植の設計方針（2026-12-11）

> **数式をグリフとして生成できることと、本文との混植を保証できることは別の問題である。**
>
> Photoshopへの貼り付けにおいて、欠落グリフの自動補完やクリップボードの書式継承を正式な混植仕様にしない。Paper Mathの今後の重要な役割は、[My Type Foundry](https://github.com/goldkiss2010-ai/my-type-foundry) が生成した数式フォントを、Photoshopのテキストレイヤー内の該当文字範囲に明示的に適用することである。

### 実機検証で判明したこと

2026年12月11日、Windows上で My Type Foundry の `zerokara v001 PUA-A Liga`（STIX Two Math / Formel 0.4.1、収録式 `$x^2+y^2# Paper Math for Photoshop

LaTeXの数式を、Photoshopの本文へ文字として組み込むプラグインです。数式を1つのフォントグリフに変換し、同じテキストレイヤー上でLaTeXへ戻して編集できます。

制作物ごとに数式フォントを作り、使う式を少しずつ追加します。一度割り当てた文字コードと数式の対応を保持し、フォントと対応表を制作物のアセットとして管理します。

Paper Math turns LaTeX expressions into individual OpenType glyphs for native Photoshop text, with a persistent LaTeX/PUA mapping for reverse conversion.

**Windowsプレビュー / 0.8.2。** Windows 10・Photoshop 27.4.0で、CCX導入、UDTを使わない起動、配布ZIPを別フォルダーへ展開したセットアップ・起動・変換／復元について成功報告があります。別PCでの初回導入確認はこれからです。

 と `$a+b=c# Paper Math for Photoshop

LaTeXの数式を、Photoshopの本文へ文字として組み込むプラグインです。数式を1つのフォントグリフに変換し、同じテキストレイヤー上でLaTeXへ戻して編集できます。

制作物ごとに数式フォントを作り、使う式を少しずつ追加します。一度割り当てた文字コードと数式の対応を保持し、フォントと対応表を制作物のアセットとして管理します。

Paper Math turns LaTeX expressions into individual OpenType glyphs for native Photoshop text, with a persistent LaTeX/PUA mapping for reverse conversion.

**Windowsプレビュー / 0.8.2。** Windows 10・Photoshop 27.4.0で、CCX導入、UDTを使わない起動、配布ZIPを別フォルダーへ展開したセットアップ・起動・変換／復元について成功報告があります。別PCでの初回導入確認はこれからです。

）を用いて検証した。

| 条件 | 観察結果 |
| --- | --- |
| ブラウザでOTFをFontFace APIから直接読み込む | 数式が表示された |
| Windowsに登録したフォントを起動中のブラウザで指定 | 欠字が発生。ブラウザの全ウィンドウを終了して再起動すると表示された |
| PhotoshopへPUA原稿をプレーンテキストとして貼り付け | 本文と数式が同時に表示される場合があった |
| Photoshopの本文の一部を欧文フォントへ変更 | 数式が表示されなくなった。生成フォントを再指定すると数式だけが復帰し、他の文字が非表示になる場合があった |
| 欠落グリフの保護を無効化 | 数式の自動保持が失われた |
| 検証用HTMLからプレーン／リッチテキストをコピー | 安定した混植には至らず、テキストツールの選択書体に依存するように見えた |

初回貼り付け時に混植できても、その後の書体変更で状態が崩れ、原稿の再コピーが必要になるケースがあった。ただし、クリップボード内部の文字コードが破損したことまでは確認していない。フォールバックの選択規則やブラウザの内部キャッシュ機構も未特定である。この検証は特定のWindows／Photoshop／ブラウザ環境での観察であり、全環境での不可能性を示すものではない。

### 今後の責務分離（未実装の連携方針）

My Type Foundry を数式の組版・編集・コレクション・OTF生成・PUA符号化およびLaTeX復元の中心とする。Paper MathはPhotoshop固有の接続層として、本文と数式を同じネイティブテキストレイヤー内で安定して混植するための書体適用を担当する。

- インストール済みの対象OTF（ファミリー名・PostScript名・版）を明示的に選択する。
- 対象原稿のPUA数式範囲を検出し、数式範囲だけに対象フォントを割り当てる。既存の本文書体、サイズ、色、段落書式などは維持する。
- 補助平面PUA-A（U+F0000〜U+FFFFD）はUTF-16のサロゲートペアを使う。既存Paper MathのBMP前提をそのまま流用せず、範囲をUTF-16単位で計算する。Liga方式では合字列を途中で分割しない。未知のPUAや別用途のPUAを無条件に対象としない。
- 既存の [text_ranges.js](photoshop/uxp-panel/text_ranges.js) にある `textStyleRange` / `paragraphStyleRange` の射影と `fontPostScriptName` / `fontName` の明示指定を出発点とする。適用後に書体範囲を読み戻して検証し、不正な範囲やフォント欠落時には安全に中止する。
- フォントの生成・更新直後はアプリの完全再起動が必要な場合がある。既存のフォント更新実験とは切り分けて扱う。

新しい接続モードにTeX環境・組版エンジン・フォント生成サーバーを重複して持たせる必要は原則ない。従来のPaper Mathの単独動作を廃止する決定ではなく、外部フォントを使う連携モードの設計方針である。

### 連携モードの成立条件（今後の実機検証）

- 欠落グリフの保護を無効にしても、和文・欧文と複数の数式が同じテキストレイヤーに表示される。
- 数式以外の本文書体を変更しても、数式の割り当てと表示が維持される。
- PUA-A Ligaの合字が正しく形成され、コピー・貼り付け・PSD保存と再オープン後も保持される。
- 原稿をMy Type Foundryへ戻し、元のLaTeXを復元できる。
- フォント未導入、版不一致、未知のPUA、補助平面文字を含む原稿に対して本文を破壊しない。

**混植は付加機能ではなく、プロジェクトの成立条件である。** SVG出力の充実だけでは、数式を本文と一緒に編集し、文章の流れに従って移動させるという当初の目的を代替できない。これらの成立条件を優先して検証する。

## はじめる

利用者向けの[HTMLマニュアル](https://goldkiss2010-ai.github.io/photoshop-inline-math/)を公開しています。ダウンロード、初回設定、普段の起動、数式の変換・復元、制作データの保管を一つのページにまとめています。

通常利用の配布ファイルは **`PaperMath-Windows-preview.zip`** です。[配布ページ](https://github.com/goldkiss2010-ai/photoshop-inline-math/releases)に公開されたファイル、または作者から受け取った配布ZIPを使います。GitHubが自動生成する「Source code」のZIPとは、制作データの保存先が異なります。

1. ZIPをすべて展開し、`PaperMath` フォルダー内の `FIRST_START.html` を開きます。
2. [MiKTeX](https://miktex.org/download)などのTeX環境を準備します。必要なパッケージは[導入ガイド](docs/INSTALL_WINDOWS.md)を参照してください。
3. `Setup_Paper_Math.cmd` をダブルクリックします。専用のPython環境と必要なパッケージを準備します。
4. `Install_Photoshop_Plugin.cmd` を開き、Creative Cloudでインストールします。確認画面が出ない場合は `Install_Photoshop_Plugin_Alternative.cmd` を試します。
5. `Start_Paper_Math.cmd` を開き、Photoshopの「プラグイン」→「Paper Math」を選びます。

利用時にGit、Node.js、UXP Developer Toolは必要ありません。初回セットアップにはネット接続が必要です。処理用の起動ウィンドウは作業中は開いたままにします。

## 普段の使い方

1. テキストレイヤーへ、本文と `$x_i^2$` などの数式を入力します。
2. Paper Mathで制作物用のフォントを作成または選択し、数式を変換します。
3. フォントを新規生成・更新したときは、パネルの案内に沿ってOTFをWindowsへインストールして適用します。
4. 再編集するときは、同じフォントを選んでLaTeXへ復元します。

同一レイヤーでの変換・復元が標準です。元レイヤーの複製保存も任意で選べます。QMD等のコードフェンス・インラインコードは変換対象から除外し、曖昧な数式や個別のTeX構文エラーは、その範囲を原文のまま保留します。

## フォントと制作データ

フォントの表示名変更、登録式数の確認、OTF・対応表・出所通知をまとめたZIP保存に対応します。**フォントと対応表は一組で保管**してください。別端末でPSDを表示するには、その制作物のOTFの導入が必要です。

エクスプローラーで選ぶインストール用OTFとZIP内のOTFは、`PaperMath-配布確認-a1b2c3d4.otf` のように管理画面の表示名を含むファイル名にします。中身は生成済みフォントと同じです。Photoshopのフォント一覧に出る名前と内部の識別名は、従来のASCII名を維持します。

配布用ZIPでは制作データを `%LOCALAPPDATA%\PaperMath\data` へ保存します。GitやGitHubのソースZIPから起動する場合は、その作業フォルダー内へ保存します。[保存先と更新](docs/WINDOWS_PREVIEW.md)を参照してください。

## 現在の範囲

- 対象はWindowsのPhotoshopです。TeXは別途導入し、フォントのWindows登録は手動です。
- 数式入力は `$...$`、`$$...$$`、`\(...\)`、`\[...\]` と対応する数式環境。復元は `$...$` に統一します。
- 約36,000文字のコード混在原稿の往復とPSD再オープンについて実機成功報告があります。すべての長文・書式・環境の保証ではありません。
- 数式内の改行・元の区切り記号・変換前の数式書式の完全復元、ZIPの自動読み込み、他アプリとの相互編集は現在の対象外です。
- 絵文字や一部の拡張漢字など、BMP外の文字を含むテキストレイヤーは未対応です。
- 独立したブラウザ版 [My Type Foundry](https://github.com/goldkiss2010-ai/my-type-foundry) は開発中です。現行のPhotoshop版との制作フォントの共有・相互追加にはまだ対応していません。今後の書体適用による連携方針は上記「重要」節を参照してください。ブラウザ本体・Illustrator版・過去の実験は、このPhotoshop専用リポジトリには含めません。

入力例は[混在サンプル](examples/math-input/README.md)、対応範囲は[既知の制約](docs/KNOWN_LIMITATIONS.md)、困ったときは[トラブル対処](docs/TROUBLESHOOTING.md)を参照してください。技術的な詳細は[現行仕様](docs/CURRENT_SPEC.md)、[フォント管理](docs/PROJECT_FONT_MANAGEMENT.md)、[検証状況](docs/TESTING.md)にまとめています。

## 開発と配布

```powershell
uv run --no-project --python 3.13.15 --with fonttools==4.67.0 python tools/run_partial_integration_tests.py
uv run --no-project python tools/prepare_uxp_package.py --check-ccx plugin/PaperMath.ccx
uv run --no-project python tools/build_distribution.py
```

テストにはNode.jsも必要です。通常利用には必要ありません。配布ZIPは `local-build/PaperMath-Windows-preview.zip` に生成し、編集可能なソース・CCX・テスト・ライセンス・通知を含みます。

CCX本体を変更する場合は、[作者向けパッケージ手順](docs/PACKAGE_PHOTOSHOP.md)に沿ってAdobe UXP Developer Toolで再作成します。通常の開発情報は[検証手順](docs/TESTING.md)、由来は[ORIGIN.md](docs/ORIGIN.md)、残る確認は[RELEASE_CHECKLIST.md](docs/RELEASE_CHECKLIST.md)へまとめています。マニュアルの公開設定は[Pages公開手順](https://github.com/goldkiss2010-ai/photoshop-inline-math/blob/main/PUBLISH_PAGES.md)を参照してください。

## ライセンス

原コードは **AGPL-3.0-only**。[LICENSE](LICENSE)、[適用範囲](LICENSE_SCOPE.md)、[依存の通知](THIRD_PARTY_NOTICES.md)を参照してください。生成フォントの輪郭には元フォントの条件が適用され、利用者の原稿やPSDへアプリのライセンスを一律に適用するものではありません。生成フォントには[出所通知](docs/FONT_SOURCE_NOTICES.md)を添付します。
