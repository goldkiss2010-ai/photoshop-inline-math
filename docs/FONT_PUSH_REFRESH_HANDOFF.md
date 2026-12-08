# フォントのプッシュ更新 — 実機検証の申し送り

記録日：2026-12-08（JST、同日追加検証は第8節）
対象：Windows 11 / Photoshop / Paper Math UXP（現行CCX）
目的：同一Family/PostScript名のOTFをPhotoshop再起動なしで更新し、既存の数式テキストへ反映する。
関連：[次期開発方針](DEVELOPMENT_ROADMAP.md)、[現行仕様](CURRENT_SPEC.md)

この記録は実機報告と実験仮説の引き継ぎである。内部キャッシュの仕組みやAPIによる完全自動化はまだ確定していない。現行CCXには変更を加えない。

## 1. 最重要の実機報告

通常のWindowsフォントのアンインストールと再インストールの間に、対象フォントを使用したテキストレイヤーでフォント置換警告を発生させ、**実際には置換せずに警告を閉じる**と、同名の更新版をインストールした後、文字カーソルをアクティブにした際に新しい字形が表示された。

この経路ではPhotoshopの再起動も app.refreshFonts() も不要だったとの報告。

警告を発生させずにアンインストール→再インストールした場合は、同名の古い字形が残り、再起動が必要だった。

さらに、警告を発生させたレイヤーだけでなく、そのフォントを使ったレイヤー全体が更新対象になったとの報告。全レイヤーが即座に自動再描画されたのか、各レイヤーの編集時に更新されたのかは区別して追試する。

暫定仮説：欠損フォントの判定を経由することで、フォント単位のキャッシュまたは参照状態が失効し、以後の組版で新しい字形を利用できる。警告表示そのものが必要かどうかは未確定。

## 2. ここまでの検証結果

| 実験 | 観察 |
| --- | --- |
| %APPDATA%\Adobe\Fonts へOTFを配置 | 当初、起動中のPhotoshopで認識されなかった。refreshFontsもFont not found |
| Adobe共有フォルダへ配置 | 当初の試行では認識できなかった。ただし後に残存ファイルが判明したため、独立した結果とは扱わない |
| 通常のWindowsインストール | フォント認識と字形表示を確認 |
| 同名OTFの上書き＋refreshFonts | Font foundでも新しい字形に更新されない |
| 同じ文字列をJSXで書き戻す＋app.refresh() | 更新されない |
| 再起動前に新規テキストレイヤーを作成 | 古い字形のまま |
| 再起動後、既存レイヤーで文字カーソルをアクティブにする | 新字形が反映 |
| アンインストール直後のrefreshFonts | 当初Font found。共有フォルダに残存OTFあり |
| 共有フォルダのテストOTFを削除後のrefreshFonts | 再起動なしでFont not found |
| アンインストール→欠損警告→置換せず閉じる→更新版導入→文字編集 | 再起動・refreshFontsなしで新字形を確認（最重要） |
| 同じフォントを使う別レイヤー | 更新対象になるとの実機報告。再描画の詳細は未確認 |

Font foundはapp.fonts内に対象PostScript名があることを示すだけで、字形データが最新である証拠にはならない。

Adobe共有フォルダとWindowsへの通常インストールが一時的に重複していたことから、初期の試行には交絡がある。残存コピーを排除した状態で再現性を確認する。

## 3. テスト資材

既にローカルPC上に以下が作成されている。ファイルがなければ同じ条件で再生成する。

- %TEMP%\PaperMathFontTest\generate.py
- %TEMP%\PaperMathFontTest\V1.otf（ASCII A → 円）
- %TEMP%\PaperMathFontTest\V2.otf（ASCII A → 正方形）
- %TEMP%\RefreshFonts.jsx
- %TEMP%\RefreshText.jsx

共通のFamily名：Paper Math Refresh Test
共通のPostScript名：PaperMathRefreshTest-Regular
V1/V2は輪郭とバージョン（1.001/1.002）だけを変更したCFFベースのOTF。数式・PUA・GSUBに依存しない。

生成方法はuvとfonttoolsを使用する。既存のgenerate.pyがあれば次で再生成可能。

    uv run --no-project --with fonttools python "$env:TEMP\PaperMathFontTest\generate.py"

### RefreshFonts.jsx

    #target photoshop
    app.refreshFonts();
    var found = false;
    for (var i = 0; i < app.fonts.length; i++) {
        if (app.fonts[i].postScriptName === "PaperMathRefreshTest-Regular") {
            found = true;
            break;
        }
    }
    alert(found ? "Font found!" : "Font not found");

Photoshopのファイル→スクリプト→参照から実行する。

### インストール・アンインストール

PowerShellで対象OTFのプレビューを開き、インストールする。

    Start-Process "$env:TEMP\PaperMathFontTest\V1.otf"
    # または
    Start-Process "$env:TEMP\PaperMathFontTest\V2.otf"

アンインストールは次でWindowsのフォント設定を開き、Paper Math Refresh Testだけを対象にする。

    Start-Process "ms-settings:fonts"

Adobe専用フォルダへの残存コピーを確認する。

    $paths = @(
      "$env:APPDATA\Adobe\Fonts",
      "$env:ProgramFiles\Common Files\Adobe\Fonts"
    )
    foreach ($p in $paths) {
      Get-ChildItem $p -ErrorAction SilentlyContinue |
        Where-Object { $_.Name -eq "PMRefreshTest.otf" } |
        Select-Object FullName
    }

前回、共有フォルダのPMRefreshTest.otfを削除した後にFont not foundを確認している。既存のPaper Mathプロジェクト用フォントやその他のフォントは絶対に削除しない。テスト用OTFの原本はTEMPに保持する。

## 4. 当初の次の実験計画（結果は第8節）

最初に試すのは **欠損フォント管理メニューを開く操作が、文字編集時の欠損警告と同じ効果を持つか**。

1. テストPSDを用意し、同じ書体を使った複数のテキストレイヤーを作る。別書体の対照レイヤーも残す。
2. V1またはV2のどちらかをインストールした状態で、現在の字形を記録する。
3. Photoshopを起動したまま対象テスト書体をアンインストールする。
4. 「書式（Type）→ Manage Missing Fonts（見つからないフォントの管理）」を開き、実際の置換をせず閉じる。メニューの名称・存在・利用可能状態は現行環境で確認する。
5. 反対のバージョンを通常インストールする。
6. refreshFontsも再起動もせず、新規レイヤーの字形を確認する。
7. 既存レイヤーの表示、選択のみ、文字編集、「Update All Text Layers（すべてのテキストレイヤーを更新）」が利用可能ならその実行を別々に確認する。
8. V1→V2→V1で往復し、警告なしの対照条件とも比較する。

各試行は一度に一つの条件だけ変更し、失敗後の追加操作による成功と区別する。必要なら再起動で初期状態をそろえる。実際の置換で書体属性を書き換えない。

## 5. 当初のアクション通知記録計画（結果は第8節）

Photoshopの開発者モードを有効にし、「Plugins → Development → Record Action Notifications...」相当の機能が利用できるか確認する。

欠損警告の発生・キャンセル、Manage Missing Fonts、全テキストレイヤー更新を別々に記録する。ログファイルは例えば FontRefreshLog.json とする。終了操作で記録を止め、次のチャットにログを添付して分析する。

Adobe公式 batchPlay 参照：
https://developer.adobe.com/photoshop/uxp/ps_reference/media/batchplay/

Action Managerイベントやdescriptorが取得できた場合は、まずテストPSDで単独再現を試す。警告表示が内部イベントとして記録されるとは限らない。未確認のイベント名を推測で実装しない。

公開APIとしてフォントキャッシュだけを失効させるコマンドは現時点の調査で確認できていない。app.refreshFonts() は一覧の更新であり、字形キャッシュの完全破棄を保証しない。app.purge(ALLCACHES) は履歴などに影響するため使用しない。キャッシュファイルの削除も本実験の対象外。

## 6. Paper Mathへの統合候補（実験成功後）

1. 更新版OTFを生成し、旧版の復旧用コピーを保持する。
2. 現行のプロジェクト書体名とPUA割当てを維持する。
3. 旧フォントを登録解除する。
4. 欠損判定または同等の再読み込み処理を安全に誘発する。
5. 更新版を登録する。
6. 最新字形での組版を確認し、必要に応じて対象レイヤーだけ再組版する。

フォント登録・解除の自動化、Windows API、通知、UXPからの呼び出し方法は別途検証する。中途失敗時の復旧と、旧PSDへの影響を考慮する。欠損状態で実際に別書体へ置換する処理は行わない。現行の手動インストール手順を維持する。

## 7. 当初の再開地点（現在は第8節を優先）

この文書を読んだ上で、最初は第4節の欠損フォント管理メニューの検証から再開する。成功済みのV1/V2生成や単純なrefreshFonts実験を繰り返す必要はない（資材の消失や条件変更がある場合を除く）。

重要なのは「フォントの存在を再確認するだけでは足りず、欠損認識を経由することで再起動なしの更新が可能になった」という実機観察である。これを基準に最小の操作経路を特定する。

## 8. 追加実機検証（2026-12-08、今回のスレッド）

**再開時は本節を優先する。** 第4・5節は当初の実験計画として残す。

### 観察結果

| 操作 | 実機報告 |
| --- | --- |
| 書式 → 環境にないフォントを管理（Manage Missing Fonts）を手動で開く・置換せず閉じる | 再登録後の再組版で新字形を確認 |
| Action Notification記録 | 最初は空配列。対照操作を加えた記録では select / hide / show のみ。欠損管理のイベントは記録されなかった |
| batchPlayでmenuBarInfoを取得 | Type/Manage Missing Fonts のcommand IDは9087（当該実機） |
| core.getMenuCommandTitle / getMenuCommandState | 環境にないフォントを管理(&F)、true |
| core.performMenuCommand({commandID:9087}) | 欠損なしの状態で available:true, userCancelled:false。欠損管理画面は表示されず結果アラートのみ |
| 旧フォント解除→9087→新フォント登録→文字編集 | 更新を確認。欠損状態では複数レイヤーに黄色警告が表示された |
| 一つのテキストレイヤーのアクティブ化 | 警告が消えても古い字形のレイヤーが残る場合あり。選択／文字編集の詳細条件は未確定 |
| 全レイヤーが一度に更新されたという当初の報告 | 再現条件を切り出せず、観察違いの可能性もあるため未確定に格下げ |
| 書式→すべてのテキストレイヤーを更新 | 今回は古い字形の更新に効かなかった |
| 欠損認識と再登録後、RefreshText.jsxで同じ文字列を書き戻す | 選択されたレイヤーは更新された。手動メニューでも同様 |
| RefreshAllText.jsxで逐次再組版 | 実機で一つずつ全テストレイヤーの字形が更新された |
| 半自動PowerShellの最後でCOMからJSX実行 | New-Object -ComObject Photoshop.Application が 0x80080005 / CO_E_SERVER_EXEC_FAILURE で失敗。フォント解除、欠損認識、再登録までユーザー確認済み |
| UXP版RefreshAllText.psjs | 提案済み、実機結果はまだ未取得 |

通知記録の最小証拠（ユーザー添付JSON）:

    [
      {"_obj":"select","_target":[{"_name":"A","_ref":"layer"}],"layerID":[14],"makeVisible":false},
      {"_obj":"hide","null":[{"_enum":"ordinal","_ref":"layer"}]},
      {"_obj":"show","null":[{"_enum":"ordinal","_ref":"layer"}]}
    ]

メニュー取得結果: More from Adobe Fonts 1522 / Match Font 9123 / Font Preview Size 9115 / Manage Missing Fonts 9087。IDの版間安定性は未検証。9087の戻り値は実機ではオブジェクトであり、単純なbooleanを仮定しない。

### 安全性と実装方針

最重要の追加発見は、欠損警告がなくなっても新旧の字形が同一PSD内で混在し得ること。OSの登録状態、Photoshopのフォント参照、レイヤーの組版結果は区別する。内部キャッシュ構造は未確定。表示上の混在が保存・再オープン・書き出しでも維持されるかは未検証。

一括更新の再現条件を追うことは保留し、レイヤーを順次アクティブにして同じ文字列を書き戻す既知の経路を採用する。実機では逐次更新が見えた。最終目標はユーザー操作一回のプッシュ更新であり、内部処理が逐次でもよい。

製品版では対象をPaper Math管理の書体に限定し、既存PUA割当てを変更・再利用しない。OTFの旧版バックアップ、名前・バージョン・ハッシュの照合、失敗箇所の報告、元の選択状態の復元を設計する。文字単位の書式・混在フォント・段落・カーニング・ロック／非表示・複数文書・スマートオブジェクト等の扱いは未検証。処理数は実際の字形更新の証明ではない。テストPSDを使用し、本番PSDの保存は自動化しない。

### リポジトリ内の再現用資材

[experiments/font-push-refresh](../experiments/font-push-refresh/) に配置。

- FindFontMenu.psjs: 実機で成功したメニューID取得経路。
- InvokeMissingFonts.psjs: 実機で使用した9087呼び出しと戻り値の表示。
- RefreshAllText.jsx: 実機成功の逐次再組版を保存（単一ドキュメントガードを追加）。グループ再帰、同じ文字列の書き戻し、app.refresh、元のアクティブレイヤーへの復帰、suspendHistory。複数選択は完全には復元しない。
- RefreshAllText.psjs: 未検証のUXP移植案。executeAsModal、同一文字列の書き戻し、選択復元。JSX版のapp.refresh相当は含まない。
- Invoke-PaperMathFontRefresh.ps1: COM失敗を踏まえて今回保存した手動補助版。フォント設定／インストーラーを開き、Photoshop側のスクリプトパスをクリップボードに入れる。各段階は手動確認。新しい補助版そのものは未実機検証。完全自動化ではない。

PowerShellでリポジトリルートから実行する例:

    .\experiments\font-push-refresh\Invoke-PaperMathFontRefresh.ps1 -Version 2

OTFは従来のTEMP資材を使用。V1は円、V2は正方形。UXP再組版を検証する場合のみ -UseExperimentalUXP を付ける。

### 次の再開地点

1. 欠損認識後に新旧字形が混在しているテストPSDで、RefreshAllText.psjsを実行し、JSX版と同等に全対象レイヤーが更新されるかを目視確認する。COM再試行や再起動は不要。
2. 異なる書式を含むレイヤーで更新前後の文字書式・段落・選択状態を比較する。必要ならbatchPlayでdescriptorを比較し、書式を保持する再組版経路を検討する。
3. Windows側の登録解除と再登録をテスト書体に限定して自動化する。OS登録状態と字形更新を別々に検証し、失敗時の復旧を実装する。
4. UXPからの安全な呼び出しと一回のPush Update操作への統合を検討する。

現行CCX・本体コードは変更しない。mainへのマージは行わない。
