<p align="center"><img src="../images/icon.png" width="104" alt=""></p>
<h1 align="center">Hisn · حصن</h1>
<p align="center"><b>脱獄したiPhoneとiPadを、iOSの多くの既知の脆弱性から守ります。</b><br>オープンソースで、rootless脱獄向けです。iOSや脱獄環境のファイルは変更しません。</p>
<p align="center"><a href="../../README.md">English</a> · <a href="README.ar.md">العربية</a> · <a href="README.zh-Hans.md">简体中文</a> · <a href="README.zh-Hant.md">繁體中文</a> · <a href="README.es.md">Español</a> · <a href="README.fr.md">Français</a> · <a href="README.de.md">Deutsch</a> · <a href="README.it.md">Italiano</a> · <a href="README.pt-BR.md">Português</a> · <a href="README.ru.md">Русский</a> · <a href="README.tr.md">Türkçe</a> · <a href="README.hi.md">हिन्दी</a> · <a href="README.id.md">Indonesia</a> · <a href="README.vi.md">Tiếng Việt</a> · <b>日本語</b> · <a href="README.ko.md">한국어</a></p>

<p align="center">
<picture><source media="(prefers-color-scheme: dark)" srcset="../images/home-dark.png"><img src="../images/home.png" width="200" alt="「設定」のHisn"></picture>
<picture><source media="(prefers-color-scheme: dark)" srcset="../images/setup-dark.png"><img src="../images/setup.png" width="200" alt="パーソナル設定"></picture>
<picture><source media="(prefers-color-scheme: dark)" srcset="../images/levels-dark.png"><img src="../images/levels.png" width="200" alt="保護レベル"></picture>
<picture><source media="(prefers-color-scheme: dark)" srcset="../images/report-dark.png"><img src="../images/report.png" width="200" alt="脆弱性レポート"></picture>
</p>

脱獄したデバイスは古いiOSのまま使われることが多く、Appleがその後修正した脆弱性が残っています。Hisnは、Webページ、メッセージ、画像、通信に関わる脆弱性のうち数十件を遮断し、さらに多くの脆弱性を悪用しにくくします。バックグラウンドで動き続けるものはありません。

> **HisnはiOSアップデートの代わりにはなりません**。既知の脆弱性のほとんど、特にカーネルのものは、脱獄環境からは修正できません。HisnはCVEごとに、役に立つかどうかを正直に示します。

## 対応範囲

| iOS | プロセッサ |
|---|---|
| **15.0〜17.3.1** | すべて |
| **17.4〜18.7.1** | A13まで |
| **26.0〜26.0.1** | A12とA13 |

これらはDopamine 3が対応するバージョンです。テストはiOS 16.5のiPhone 14で行い、ほかのバージョンはAppleが公開しているソースを比較しました。[お使いのバージョンで動作する機能](../VERSIONS.md)

| 脆弱性の登録年 | ≤ 2021 | 2022 | 2023 | 2024 | 2025 | 2026 | 合計 |
|---|---|---|---|---|---|---|---|
| データベースにあるCVE | <!--year:2021-->83<!----> | <!--year:2022-->287<!----> | <!--year:2023-->327<!----> | <!--year:2024-->300<!----> | <!--year:2025-->343<!----> | <!--year:2026-->865<!----> | <!--total-->2205<!----> |

## ご協力のお願い

Hisnが実際に動作したデバイスは、まだ1台だけです。特に必要なのは、iPad、A8〜A11プロセッサ、iOS 15.0〜15.3、17、18、26からのレポートです。[特に必要なレポート](../VERSIONS.md#most-wanted-reports)

1. SafariでWebサイトを開き、「メッセージ」も開きます。次に**設定 → Hisn → Hisnの改善に協力**を開くと、お使いのバージョンで何が動作するかが数秒で表示されます。
2. テキストを読みます。Hisnが自動的に何かを送信することはありません。テキストにはデバイスの機種、iOSのバージョン、Hisnの設定が含まれますが、App、アカウント、ファイルの情報は含まれません。
3. **GitHubで続ける**をタップします。GitHubアカウントがない場合は、**コピーまたは共有**をタップし、Xで[@yousef_dev921](https://x.com/yousef_dev921)にテキストを送ってください。

別々の2人から問題のないレポートが1件ずつ届くと、そのバージョンは同じ種類のプロセッサについて確認済みになります。

[CVEの訂正・追加](https://github.com/Yousef-Dev921/Hisn/issues/new?template=claim.yml) · [問題の報告](https://github.com/Yousef-Dev921/Hisn/issues/new?template=problem.yml) · [修正の追加](../ADDING_A_FIX.md)

## 4つのレベル

| | 1 バランス | 2 強化 | 3 強力 | 4 最大 |
|---|---|---|---|---|
| **気付く変化** | 通常のサイトでは変化なし | あまり使われないWeb機能が停止。速度は変わらない | Web Appが約3分の1遅くなる | Webサイトの見た目がシンプルになる |
| **遮断済み** | <!--16.5:1:blocked-->41<!----> | <!--16.5:2:blocked-->66<!----> | <!--16.5:3:blocked-->79<!----> | <!--16.5:4:blocked-->83<!----> |
| **修正済み** | <!--16.5:1:repaired-->6<!----> | <!--16.5:2:repaired-->5<!----> | <!--16.5:3:repaired-->5<!----> | <!--16.5:4:repaired-->5<!----> |
| **困難化** | <!--16.5:1:reduced-->10<!----> | <!--16.5:2:reduced-->63<!----> | <!--16.5:3:reduced-->100<!----> | <!--16.5:4:reduced-->144<!----> |
| 実際の攻撃で悪用：遮断済み + 修正済み + 困難化 | <!--16.5:1:xblocked-->8<!----> + <!--16.5:1:xrepaired-->4<!----> + <!--16.5:1:xreduced-->4<!----> | <!--16.5:2:xblocked-->8<!----> + <!--16.5:2:xrepaired-->4<!----> + <!--16.5:2:xreduced-->6<!----> | <!--16.5:3:xblocked-->9<!----> + <!--16.5:3:xrepaired-->4<!----> + <!--16.5:3:xreduced-->8<!----> | <!--16.5:4:xblocked-->10<!----> + <!--16.5:4:xrepaired-->4<!----> + <!--16.5:4:xreduced-->8<!----> |
| テストした24のWeb機能のうち動作する数 | 24 | 22 | 21 | 16 |
| Speedometer 3.0（Hisnなし：15.4）¹ | 15.4 | レベル1と同じ² | 10.5 | 8.8 |

数値はiOS 16.5のものです。このバージョンで修正されていない既知のCVEは<!--16.5:open-->1639<!---->件あり、そのうち<!--16.5:xopen-->37<!---->件は実際の攻撃で悪用されました。**遮断済み**：攻撃は脆弱性に到達できません。**修正済み**：App、Webページ、Hisnが届くシステムサービスで、誤りそのものを直します。それ以外のサービスには誤りが残ります。**困難化**：攻撃に必要なものが一部失われますが、別の方法が見つかる可能性はあります。**[各レベルでのすべてのCVEと、その判断の根拠](../COVERAGE.md)**

これらの脆弱性は実際の攻撃で悪用されました。Hisnは、該当するiOSバージョンのほとんどでこれらを遮断または修正します。お使いのバージョンに関係するものは、設定内の**脆弱性レポート**で確認できます。

| 実際の攻撃で悪用 | CVE |
|---|---|
| **遮断済み** レベル1から | <!--used:1:blocked-->CVE-2022-42856, CVE-2023-23529, CVE-2023-32439, CVE-2023-37450, CVE-2023-41993, CVE-2023-42917, CVE-2024-23222, CVE-2024-44308, CVE-2025-43529, CVE-2026-125350<!----> |
| **遮断済み** レベル3から | <!--used:3:blocked-->CVE-2022-48503, CVE-2023-32435, CVE-2023-43010<!----> |
| **遮断済み** レベル4 | <!--used:4:blocked-->CVE-2022-2294, CVE-2023-5217<!----> |
| **修正済み** すべてのレベル | <!--used:1:repaired-->CVE-2022-22620, CVE-2023-32373, CVE-2025-24200, CVE-2025-43200, CVE-2026-86950, CVE-2026-111497<!----> |

<details><summary>各レベルの内容</summary>

| レベル | 追加される内容 | 失われるもの |
|---|---|---|
| **1 バランス** | iOS自体の脆弱性の修正：サーバ証明書、圧縮されたWebデータ、文字の描画、Webのアニメーション、バックアップ、iMessageの再送信、ロック中のUSB。Safari、「メール」、メッセージAppは一般的な画像形式だけを受け付けます（iOS 17.1まで）。WebP、TIFF、DNGの画像は、iOSが開く前に検査します。Webページは、ハードウェアへの直接アクセスとJavaScriptの最適化コンパイラを使えなくなります | Webページ内の重い計算は2〜10倍遅くなります。Webページ内に画像として表示されるPDFファイル、iMessageでのウォレットのパスの自動プレビュー、XSLTは使えなくなります |
| **2 強化** | WebGLとWebGPU、Web Audio、あまり使われないWeb機能、3Dモデルのプレビュー、コンピュータからのバックアップの復元を停止。AirDropはファイルごとに確認 | 一部の3Dゲームと地図、Webサイトのオーディオツールとフォルダのアップロード、ブラウザでの一部の通話のエンドツーエンド暗号化。コンピュータからの復元は、許可するまでできません。バックアップの作成は引き続きできます。自分のデバイスからのAirDropファイルに1回のタップ |
| **3 強力** | JavaScriptコンパイラを完全に停止し、WebAssemblyも停止 | 重い計算は4〜50倍遅くなり、一部のWeb Appは動作しなくなります |
| **4 最大** | WebページにAppleのロックダウンモードを適用し（iOS 16以降）、WebRTCを停止。デバイスのロック中はSiri、今日の表示、検索をオフ | ブラウザでの通話、Webフォント、オフラインストレージ、ファイルを読み取るアップロード。一部の新しいサイトは表示が不完全なままです。一部の計算は最大100倍遅くなります |

</details>

¹ Webコンポーネントを使う部分を除いた値です。この部分はAppleのロックダウンモードでは動作しません。² レベル2では測定していません。レベル1と同じコンパイラを使うためです。

**パーソナル設定**では、例えばブラウザで通話をするかどうかなど、簡単な質問に最大10答えると、Hisnが回答に合わせて設定を選びます。すべての保護には、**詳細**に個別のスイッチもあります。

## インストール

1. [Releases](https://github.com/Yousef-Dev921/Hisn/releases)ページから `.deb` をダウンロードしてSileoまたはZebraで開くか、rootで `dpkg -i` を実行します。
2. 脱獄Appで**Userspaceを再起動**を一度タップします。これで、システムサービスにも修正が適用されます。
3. **設定 → Hisn**を開き、質問に答えます。スキップすることもできます。

画面はデバイスの言語で表示されます（16言語）。設定を変更すると、バックグラウンドで一時停止中のAppを終了するボタンが表示されます。終了したAppは、次に開くと新しい設定で起動します。使用中のAppには影響しません。ただし、一時停止中のAppで保存や送信をしていないテキストは失われることがあります。

サイトやAppの動作がおかしい場合は、まず低いレベルを選んでください。`hisnctl disable` を実行すると、それ以降に開くすべてのAppでHisnがオフになります。Hisn自体が起動中に3回クラッシュした場合は自動的にオフになり、「設定」に表示されます。

## できないこと

- カーネル、ドライバ、ほとんどのシステムサービスの脆弱性を修正すること。[DopamineとTrollStore自体が利用している脆弱性](../DESIGN.md#flaws-that-the-jailbreak-and-trollstore-use-themselves)も含まれます。
- すでにデバイスを支配している攻撃者を止めること。
- AppleのUIWebViewを今も使っている少数の古いApp内のWebページや、Appが独自に持ち込む画像デコーダを保護すること。セーフモード中と、再起動後にもう一度脱獄を有効にするまでの間は、何も保護できません。
- BlastDoor（iOSがiMessageを読み取る隔離されたプロセス）の中で動作すること。
- デバイスが安全だと証明すること。安全性チェックは、公開されている既知のスパイウェアの痕跡を探すだけです。

限界の一例：iOS 16.2〜16.5.1では、スパイウェアキットCorunaはCVE-2023-43000から侵入しました。Hisnはレベル3以降でこれを困難にしますが、遮断はしません。

テストには実際のエクスプロイトを使っていません。「遮断済み」とは、問題のあるコードを含む機能がなくなっていたか、有害なデータが拒否されたことを意味し、「修正済み」とは、正しいコードが組み込まれていたことを意味します。「修正なし」は、脆弱だと証明されたという意味ではありません。Appleは脆弱性がいつ生じたかを公表しないためです。[テストの内容と方法](../TESTING.md)

<details><summary><b>コマンドライン</b></summary>

```
hisnctl status            設定とインストール済みの構成を表示
hisnctl level 1|2|3|4     レベルを選択
hisnctl verify            開いているAppでHisnが実際に有効か確認
hisnctl restart           古い設定のまま一時停止中のAppを終了（次に開くと起動）
hisnctl report            このiOSバージョンで動作する機能を、送信用のテキストで表示
hisnctl audit             お使いのiOSで未修正の既知のCVE
hisnctl scan              既知の攻撃の痕跡を検索（何も変更しない）
hisnctl check FILE        WebP、TIFF、DNGの画像やフォントを開く前に検査
hisnctl harden --check    危険なファイルアクセス権とSSH設定を確認
hisnctl disable | enable  すべてをオフまたはオン
```

`status`、`audit`、`check` はrootなしで動作します。ほかのコマンドにはroot（`sudo`）が必要です。`--json` を付けると、ほとんどのコマンドの出力が機械可読形式になります。

</details>

## ビルドと参加

Xcodeを入れたMac、`~/theos` に置いた[Theos](https://theos.dev)、`brew install ldid xz`、そして `~/theos/sdks` に置いた[theos/sdks](https://github.com/theos/sdks)の `iPhoneOS16.5.sdk` が必要です。その後、`make package FINALPACKAGE=1` を実行します。`make test` に必要なのはXcodeだけで、Macで実行できるすべてのテストを行います。

[コントリビューション](../../CONTRIBUTING.md) · [修正の追加](../ADDING_A_FIX.md) · [セキュリティ問題の報告](../../SECURITY.md) · [Hisnの仕組みと設計理由](../DESIGN.md) · [CVEデータベース](../../db/README.md) · [変更履歴](../../CHANGELOG.md)

MITライセンス（`fixes/brotli` にあるGoogleのbrotliデコーダも同じ）。データ：Appleのセキュリティアドバイザリ、WebKitのコミット、CISAの悪用された脆弱性リスト、CorunaとDarkSwordに関するGoogleのレポート。

<p align="center">デベロッパ：<a href="https://x.com/yousef_dev921">@yousef_dev921</a></p>
<p align="center"><sub>サウジアラビアで❤️を込めて制作</sub></p>
