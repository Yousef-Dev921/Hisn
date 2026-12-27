<p align="center"><img src="../images/icon.png" width="104" alt=""></p>
<h1 align="center">Hisn · حصن</h1>
<p align="center"><b>rootless脱獄向けのセキュリティTweak：<br>iOSの既知の脆弱性に対するパッチと緩和策。</b><br>iPhone・iPad · iOS 15.0〜18.7.1、26.0〜26.0.1</p>
<p align="center"><a href="#インストール"><b>インストール</b></a> · <a href="#機能">機能</a> · <a href="#保護レベル">保護レベル</a> · <a href="#制限事項">制限事項</a> · <a href="../COVERAGE.md">CVE一覧</a> · <a href="#ドキュメント">ドキュメント</a></p>
<p align="center"><sub><a href="../../README.md">English</a> · <a href="README.ar.md">العربية</a> · <a href="README.zh-Hans.md">简体中文</a> · <a href="README.zh-Hant.md">繁體中文</a> · <a href="README.es.md">Español</a> · <a href="README.fr.md">Français</a> · <a href="README.de.md">Deutsch</a> · <a href="README.it.md">Italiano</a> · <a href="README.pt-BR.md">Português (Brasil)</a> · <a href="README.ru.md">Русский</a> · <a href="README.tr.md">Türkçe</a> · <a href="README.hi.md">हिन्दी</a> · <a href="README.id.md">Bahasa Indonesia</a> · <a href="README.vi.md">Tiếng Việt</a> · <b>日本語</b> · <a href="README.ko.md">한국어</a></sub></p>

<p align="center">
<picture><source media="(prefers-color-scheme: dark)" srcset="../images/home-dark.png"><img src="../images/home.png" width="23.5%" alt="「設定」のHisn、保護が有効な状態"></picture>
<picture><source media="(prefers-color-scheme: dark)" srcset="../images/setup-dark.png"><img src="../images/setup.png" width="23.5%" alt="Webサイトの3Dゲームに関するクイックセットアップの質問"></picture>
<picture><source media="(prefers-color-scheme: dark)" srcset="../images/levels-dark.png"><img src="../images/levels.png" width="23.5%" alt="4つの保護レベルとCVEの件数"></picture>
<picture><source media="(prefers-color-scheme: dark)" srcset="../images/report-dark.png"><img src="../images/report.png" width="23.5%" alt="悪用確認済みのCVEを表示した脆弱性レポート"></picture>
</p>
<p align="center"><sub>状況 · クイックセットアップ · 保護レベル · 脆弱性レポート</sub></p>

脱獄したデバイスは古いiOSのまま使われることが多く、Appleがその後修正した脆弱性が残っています。Hisnが保護するのは、信頼できないデータを扱うiOSの部分、つまりWebKit、画像のデコード、iMessage、TLS、AirDrop、バックアップです。

対応するiOSバージョンと保護レベル全体で、Hisnが対象とするCVEの件数は次のとおりです。

<div align="center">

| 対象のCVE | ブロックまたはパッチ適用 | 対象のうち悪用確認済み |
|:---:|:---:|:---:|
| **<!--covered-->190<!---->** | **<!--stopped-->150<!---->** | **<!--xcovered-->29<!---->** |

</div>

対象のCVEのうち、ブロックもパッチ適用もされないものは緩和されます。

Where Hisn only turns a feature or a compiler off and nothing shows that this affects a CVE, that is general hardening: it is not counted as covered.

> [!IMPORTANT]
> HisnはiOSアップデートの代わりにはなりません。カーネルの脆弱性と、システムサービスのほとんどのバグは、Tweakでは修正できません。

## 機能

4つの保護レベル。通常の使用では目立った変化のないレベルから、WebページにAppleのロックダウンモードを適用するレベルまであります。すべての保護に個別のスイッチもあります。

| 分野 | Hisnがすること |
|---|---|
| **WebKitの強化** | 最適化JITコンパイラはすべてのレベルでオフ、JITはレベル3から完全にオフ。WebGL、Web Audio、WebRTC、XSLTなどの機能はレベルに応じてオフになります |
| **パッチ** | Appleのライブラリの脆弱性に対する、メモリ上のパッチ。TLS証明書（CVE-2026-114015）、Brotli（CVE-2026-111497）、フォントのレンダリング（CVE-2026-86950）、iMessage（CVE-2025-43200）などです。 Of these, only the TLS one counts as patched; the others count as mitigated, and the iMessage one rests on an outside analysis of Apple's fix. |
| **画像** | Webページ、「メール」、「メッセージ」、WhatsApp、Telegram、Signalでは、WebP、TIFF、DNGのファイルを、iOSがデコードする前に検査します。iOS 17.1までは、これらの場所では一般的な画像形式だけを開きます |
| **脆弱性レポート** | お使いのiOSバージョンで修正されていない各CVEの状況を示すレポート。Appleのセキュリティアドバイザリに掲載された<!--total-->2205<!---->件のCVE（主に2021年以降）のデータベースに基づきます |
| **セキュリティスキャン** | エクスプロイトキットCorunaとエクスプロイトチェーンDarkSwordの公開されている痕跡、初期パスワード、SSH設定、ファイルアクセス権のスキャン |

- 常駐するデーモンはなく、iOSのシステムファイルも変更しません。
- 脱獄環境のファイルの所有者とアクセス権が変わるのは、`sudo hisnctl harden --fix` を実行した場合だけです（`--undo` で元に戻せます）。
- 一部の保護はApple標準のiOSの設定を切り替えますが、Hisnを削除すると元に戻ります。
- レベル1のSpeedometer 3.0のスコアは、Hisnなしのデバイスと同じです。
- 16言語の設定画面と、コマンドライン用の `hisnctl`。

## 対応バージョン

| iOS | プロセッサ |
|---|---|
| 15.0〜17.3.1 | すべて |
| 17.4〜18.7.1 | A13まで |
| 26.0〜26.0.1 | A12とA13 |

これらはDopamine 3が対応するバージョンです。iOS 16.5とDopamine 3.0.13のiPhone 14でテストしました。palera1n（rootless）やRootHideなど、ほかの脱獄ではテストしていません。ほかのバージョンへの対応は、Appleが公開しているWebKitのソースとSDKに基づいています。詳しくは[各バージョンで動作が想定される機能](../VERSIONS.md)をご覧ください。

## インストール

Hisnには、ElleKitとPreferenceLoaderを備えたrootless脱獄が必要です。

1. [最新のリリース](https://github.com/Yousef-Dev921/Hisn/releases/latest)から `.deb` をダウンロードしてSileoまたはZebraでインストールするか、rootで `dpkg -i` を実行します。
2. 脱獄Appで**Userspaceを再起動**をタップします。これで、実行中のシステムサービスにもパッチが適用されます。
3. **設定 → Hisn**を開いてレベルを選ぶか、**クイックセットアップ**で最大10問の質問に答えて設定を選びます。

設定を変更したあとは、開いているAppを開き直す必要があります。バックグラウンドで一時停止中のAppは、Hisnから終了できます。

### トラブルシューティング

- サイトやAppが動作しなくなった場合は、低いレベルを選ぶか、**詳細**で個別の保護をオフにしてください。
- `sudo hisnctl disable` を実行するとHisnがオフになります。すでに開いているAppでは、開き直すまでHisnが有効なままです。
- Hisnの起動処理が原因で24時間以内に3回クラッシュが起きると、Hisnは自動的にオフになります。
- WhatsApp、Telegram、Signal以外の、App Storeから入手したAppやサイドロードしたAppのクラッシュは数えません。Appが保護をオフに切り替えられないようにするためです。そのようなAppが開かなくなった場合は、**設定 → Hisn**で**保護**をオフにするか、`sudo hisnctl disable` を実行してください。

### アンインストール

SileoまたはZebraでHisnを削除してから、Userspaceを再起動します。削除すると、Hisnが変更したiOSの設定も元に戻ります。`hisnctl harden --fix` を実行していて、以前のファイルアクセス権に戻したい場合は、Hisnを削除する前に `sudo hisnctl harden --undo` を実行してください。

> [!WARNING]
> 脱獄環境を削除する前に、Hisnを削除してください。そうしないと、レベル4ではWebページのロックダウンモードがオンのまま、ロック画面のSiri、今日の表示、検索がオフのまま残り、レベル2以上ではAirDropがファイルごとに確認を求め続けます。

## 保護レベル

| | 1 バランス | 2 強化 | 3 強力 | 4 最大 |
|---|---|---|---|---|
| 目立った変化 | 通常のサイトではなし | Webサイトの3Dとオーディオツールがオフ、AirDropは常に確認、コンピュータから復元不可 | Web Appが約30%遅くなる | Webサイトの見た目がシンプルになる |
| ブロック済みのCVE | <!--16.5:1:blocked-->42<!----> | <!--16.5:2:blocked-->65<!----> | <!--16.5:3:blocked-->77<!----> | <!--16.5:4:blocked-->81<!----> |
| パッチ適用済みのCVE | <!--16.5:1:repaired-->1<!----> | <!--16.5:2:repaired-->1<!----> | <!--16.5:3:repaired-->1<!----> | <!--16.5:4:repaired-->1<!----> |
| 緩和済みのCVE | <!--16.5:1:reduced-->14<!----> | <!--16.5:2:reduced-->20<!----> | <!--16.5:3:reduced-->22<!----> | <!--16.5:4:reduced-->35<!----> |
| 悪用確認済み：ブロック済み + パッチ適用済み + 緩和済み | <!--16.5:1:xblocked-->8<!----> + <!--16.5:1:xrepaired-->0<!----> + <!--16.5:1:xreduced-->8<!----> | <!--16.5:2:xblocked-->8<!----> + <!--16.5:2:xrepaired-->0<!----> + <!--16.5:2:xreduced-->9<!----> | <!--16.5:3:xblocked-->8<!----> + <!--16.5:3:xrepaired-->0<!----> + <!--16.5:3:xreduced-->11<!----> | <!--16.5:4:xblocked-->9<!----> + <!--16.5:4:xrepaired-->0<!----> + <!--16.5:4:xreduced-->12<!----> |
| CVEs with general hardening only (not counted) | <!--16.5:1:general-->0<!----> | <!--16.5:2:general-->36<!----> | <!--16.5:3:general-->71<!----> | <!--16.5:4:general-->88<!----> |
| テストした24のWeb機能のうち動作する数 | 24 | 22 | 21 | 16 |
| Speedometer 3.0（Hisnなしで15.4）¹ | 15.4 | JITはレベル1と同じ | 10.5 | 8.8 |

件数はiOS 16.5のものです。このバージョンには、既知のCVEのうち<!--16.5:open-->1641<!---->件に対するAppleの修正がなく、そのうち<!--16.5:xopen-->37<!---->件は実際に悪用されています。

¹ Webコンポーネントを使うサブテストを除いた値です。このサブテストはロックダウンモードでは動作しません。

<details><summary><b>各レベルで変わること</b></summary>

| レベル | 保護 | デメリット |
|---|---|---|
| 1 バランス | すべてのパッチ。最適化JITコンパイラはオフ。一般的な画像形式のみ（iOS 17.1まで）、WebP、TIFF、DNGは検査。WebページからIOKitへのアクセスなし（iOS 16以降）。XSLTなし | Webページ内の重い計算は2〜10倍遅くなります。Webページ内で画像として使われているPDFは表示されず（iOS 16以降）、iMessageでウォレットのパス、文字盤、注文は自動的にプレビューされません。一部の古いXMLページでスタイルが失われます（XSLT） |
| 2 強化 | WebGL、WebGPU、Web Audio、あまり使われないWeb機能をオフ。3Dモデル（USDZ、Reality）のプレビューなし。コンピュータからのバックアップの復元なし。AirDropはファイルごとに受け入れの確認が必要 | Webサイトの一部の3Dゲーム、地図、オーディオツール、フォルダのアップロードは動作せず、ブラウザでの一部の通話はエンドツーエンドで暗号化されません。復元するには先に許可が必要です。バックアップの作成は引き続きできます |
| 3 強力 | JITとWebAssemblyをオフ | 重い計算は4〜50倍遅くなり、一部のWeb Appは動作しません |
| 4 最大 | WebページにAppleのロックダウンモードを適用（iOS 16以降）。WebRTCをオフ。デバイスのロック中はSiri、今日の表示、検索なし | ブラウザでの通話、ほとんどのWebフォント（SVG画像内のフォントは読み込まれます）、オフラインストレージは使えず、一部のアップロードは動作しません。数式はプレーンテキストで表示され、あまり一般的でないビデオと画像の形式は読み込まれません。最新の技術を使う一部のサイトは表示が不完全になります。一部の計算は最大100倍遅くなります |

</details>

### 状況の意味

| 状況 | 意味 |
|---|---|
| ブロック済み | Hisnが対応する攻撃経路からは脆弱なコードに到達できないか、不正な形式のデータが到達前に拒否されます |
| パッチ適用済み | App、Webページ、ほとんどのシステムサービスで、Hisnがメモリ上でバグを修正します。Tweakを読み込まないサービスは脆弱なままです |
| Mitigated | Harder to attack, not fixed. Hisn closes one way to the bug, or removes something that an attack on it needs, and something known about this CVE shows that this matters. An attack may still work |
| General hardening | Hisn has turned off a feature or a compiler, but nothing shows that this makes any difference for this bug. It is not counted as mitigated or covered: treat the CVE as open |

コンポーネントをオフにすると、その中にあるまだ公開されていないバグからも保護できる場合があります。[CVE一覧](../COVERAGE.md)には、Hisnが対応または検出できるすべてのCVEについて各レベルでの状況とその根拠を記載し、iOS 16.5で対応していない悪用確認済みのCVEも掲載しています。`hisnctl audit --all` を実行すると、お使いのiOSバージョンで修正されていないすべてのCVEが一覧表示されます。

<details><summary><b>Hisnがブロックまたはパッチを適用する、悪用確認済みのCVE</b></summary>

対応バージョンが対象です。お使いのバージョンに影響するものは、「設定」の**脆弱性レポート**に表示されます。

| 状況 | CVE |
|---|---|
| レベル1からブロック | <!--used:1:blocked-->CVE-2022-42856, CVE-2023-23529, CVE-2023-32439, CVE-2023-37450, CVE-2023-41993, CVE-2023-42917, CVE-2024-23222, CVE-2024-44308, CVE-2025-43529, CVE-2026-125350<!----> |
| レベル3からブロック | <!--used:3:blocked-->CVE-2022-48503, CVE-2023-32435<!----> |
| レベル4でブロック | <!--used:4:blocked-->CVE-2022-2294, CVE-2023-5217<!----> |
| すべてのレベルでパッチを適用 | <!--used:1:repaired-->CVE-2022-22620, CVE-2023-32373<!----> |

</details>

## 制限事項

- カーネル、ドライバ、ほとんどのシステムサービスの脆弱性は修正されません。[DopamineとTrollStoreが利用する脆弱性](../DESIGN.md#vulnerabilities-used-by-dopamine-and-trollstore)も含まれます。
- すでにAppのサンドボックス外でコードを実行している攻撃者、またはrootやカーネルへのアクセス権を持つ攻撃者は、Hisnをオフにできます。
- セーフモード中と、再起動後にもう一度脱獄するまでの間は保護されません。
- iMessageを解析するサンドボックス化されたプロセス、BlastDoorはTweakを読み込まないため、Hisnはそこでは動作しません。
- WebKit's GPU process, which likely draws the text of web pages, does not load tweaks. The font patch (CVE-2026-86950) does not reach it.
- In apps, the Brotli patch (CVE-2026-111497) replaces only streamed decompression; the one-call function keeps Apple's decoder.
- 画像の検査は、WhatsApp、Telegram、Signalの通知や共有の機能拡張など、Appの機能拡張の中では動作しません。
- 今もUIWebViewを使っているAppや、独自の画像デコーダを持つAppでは、その部分は対象外です。
- AirDrop：Hisnは証明書のバグ（CVE-2026-114015）にはパッチを適用しますが、見知らぬ送信者でも使える2つ目の手法（2026年12月の時点でAppleの修正なし）には対応していません。また、AirDropの鍵がすでに盗まれている場合は、防ぐことができません。使わないときは、AirDropを「受信しない」に設定してください（[詳細](../DESIGN.md#airdrop)）。
- CVE-2023-43000, used by Coruna on iOS 16.2 to 16.5.1, is not covered: from level 3 there is only general hardening, which is not counted.
- スキャンが探すのは、公開されている痕跡だけです。何も検出されなくても、デバイスが一度も侵害されていないという証明にはなりません。

Hisnのテストには通常のファイルと不正な形式のファイルを使い、実際のエクスプロイトは使っていません。お使いのiOSバージョンにAppleの修正がないCVEは、未修正として数えます。Appleは、バグがいつ生じたかを公表していません。詳しくは[Hisnのテスト方法](../TESTING.md)をご覧ください。

## 互換性レポート

Hisnは、バージョンによって変わるiOSの非公開関数を使用しています。そのため、ほかのデバイスからのレポートを歓迎します。特に、iPad、A8〜A11のデバイス、iOS 15.0〜15.3、17、18、26からのレポートが必要です（[特に必要なレポート](../VERSIONS.md#most-wanted-reports)）。

1. SafariでWebサイトを開き、「メッセージ」も開いてから、**設定 → Hisn → Hisnの改善に協力**に進みます。
2. テキストを確認します。デバイスの機種とプロセッサ、iOSと脱獄のバージョン、Hisnの設定、このデバイスで何が動作するかが含まれますが、App名、アカウント、ファイルは含まれません。自動的に送信されるものはありません。
3. **GitHubで続ける**をタップします。GitHubアカウントがない場合は、**コピーまたは共有**をタップし、Xで[@yousef_dev921](https://x.com/yousef_dev921)にテキストを送ってください。

フォーム： [互換性レポート](https://github.com/Yousef-Dev921/Hisn/issues/new?template=version.yml) · [CVEの訂正・追加](https://github.com/Yousef-Dev921/Hisn/issues/new?template=claim.yml) · [問題を報告](https://github.com/Yousef-Dev921/Hisn/issues/new?template=problem.yml)

## コマンドライン

| コマンド | 内容 |
|---|---|
| `hisnctl status` | 設定とインストール済みの構成要素 |
| `hisnctl level 1\|2\|3\|4` | 保護レベルを設定 |
| `hisnctl verify` | 実行中のAppでHisnが有効か確認 |
| `hisnctl restart` | 以前の設定のまま一時停止中のAppを終了 |
| `hisnctl report` | このデバイスの互換性レポート |
| `hisnctl audit` | このiOSバージョンで修正されていない既知のCVE |
| `hisnctl scan` | 既知のエクスプロイトチェーンの痕跡を検索（読み取りのみ） |
| `hisnctl check FILE` | WebP、TIFF、DNGの画像またはフォントを検査 |
| `hisnctl harden --check` | 安全でないファイルアクセス権、初期パスワード、危険なSSH設定、デバッグサーバを検出 |
| `hisnctl harden --fix` | 脱獄環境のファイルの所有者とアクセス権を変更 |
| `hisnctl harden --undo` | 以前の所有者とアクセス権に戻す |
| `hisnctl disable \| enable` | Hisnをオフまたはオンにする |

`status`、`audit`、`check` はrootなしで動作します。ほかのコマンドには `sudo` が必要です。ほとんどのコマンドは `--json` に対応しています。

## ビルド

Xcodeを入れたMac、`~/theos` に置いた[Theos](https://theos.dev)、`~/theos/sdks` に置いた[theos/sdks](https://github.com/theos/sdks)の `iPhoneOS16.5.sdk`、そして `brew install ldid xz` が必要です。

```sh
make package FINALPACKAGE=1
make test
```

## ドキュメント

| ページ | 内容 |
|---|---|
| [CVE一覧](../COVERAGE.md) | Hisnが対応または検出できるすべてのCVEと、各レベルでの状況とその根拠 |
| [対応バージョン](../VERSIONS.md) | 各iOSバージョンで動作が想定される機能と、求めているレポート |
| [設計](../DESIGN.md) | Hisnの仕組み |
| [テスト](../TESTING.md) | 何をどのようにテストしたか、テストしていないものは何か |
| [CVEデータベース](../../db/README.md) | データの出どころと各状況の判定ルール |
| [パッチの追加](../ADDING_A_FIX.md) | パッチや保護を追加する方法 |
| [コントリビューション](../../CONTRIBUTING.md) | 協力、ビルド、テストの方法 |
| [セキュリティポリシー](../../SECURITY.md) | Hisnの脆弱性を非公開で報告する方法 |
| [変更履歴](../../CHANGELOG.md) | 各バージョンの変更点 |
| [ライセンス](../../LICENSE) | MIT |

## クレジット

CVEのデータは、Appleのセキュリティアドバイザリ、WebKitのコミット、CISA KEVリスト、Google Threat IntelligenceとKasperskyのレポートに基づいています。いくつかのパッチは、[Calif](https://calif.io/research/airdrop)（AirDropとフォントのレンダリング）、BoringSSLCertFixとcve-2026-114015-fixの作者（TLS証明書）、Quarkslab（CVE-2025-24200）、jaybird1291（CVE-2025-43200）が公開している研究に基づいています。システム終了ログの検査は、KasperskyのiShutdownの手法に従っています。`fixes/brotli` のBrotliデコーダはGoogleによるものです。Hisnとこのデコーダは、[MITライセンス](../../LICENSE)で公開されています。

<p align="center">デベロッパ：<a href="https://x.com/yousef_dev921">@yousef_dev921</a></p>
<p align="center"><sub>サウジアラビアで❤️を込めて制作</sub></p>
