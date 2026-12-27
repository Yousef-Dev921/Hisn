<p align="center"><img src="../images/icon.png" width="104" alt=""></p>
<h1 align="center">Hisn · حصن</h1>
<p align="center"><b>iOSの既知の脆弱性に対するパッチと緩和策（rootless脱獄向け）。</b><br>iPhone・iPad · iOS 15.0〜18.7.1、26.0〜26.0.1</p>
<p align="center"><a href="../../README.md">English</a> · <a href="README.ar.md">العربية</a> · <a href="README.zh-Hans.md">简体中文</a> · <a href="README.zh-Hant.md">繁體中文</a> · <a href="README.es.md">Español</a> · <a href="README.fr.md">Français</a> · <a href="README.de.md">Deutsch</a> · <a href="README.it.md">Italiano</a> · <a href="README.pt-BR.md">Português</a> · <a href="README.ru.md">Русский</a> · <a href="README.tr.md">Türkçe</a> · <a href="README.hi.md">हिन्दी</a> · <a href="README.id.md">Indonesia</a> · <a href="README.vi.md">Tiếng Việt</a> · <b>日本語</b> · <a href="README.ko.md">한국어</a></p>

<p align="center">
<picture><source media="(prefers-color-scheme: dark)" srcset="../images/home-dark.png"><img src="../images/home.png" width="200" alt="「設定」のHisn"></picture>
<picture><source media="(prefers-color-scheme: dark)" srcset="../images/setup-dark.png"><img src="../images/setup.png" width="200" alt="クイックセットアップ"></picture>
<picture><source media="(prefers-color-scheme: dark)" srcset="../images/levels-dark.png"><img src="../images/levels.png" width="200" alt="保護レベル"></picture>
<picture><source media="(prefers-color-scheme: dark)" srcset="../images/report-dark.png"><img src="../images/report.png" width="200" alt="脆弱性レポート"></picture>
</p>

脱獄したデバイスは古いiOSのまま使われることが多く、Appleがその後修正した脆弱性が残っています。Hisnは、対応バージョン全体でこうしたCVEのうち<!--covered-->354<!---->件を対象とします。<!--stopped-->159<!---->件はブロックまたはパッチを適用し、残りは緩和します。<!--covered-->354<!---->件のうち<!--xcovered-->34<!---->件は、実際に悪用されたものです。Hisnが保護するのは、信頼できないデータを扱うiOSの部分、つまりWebKit、画像のデコード、iMessage、TLS、AirDrop、バックアップです。

> HisnはiOSアップデートの代わりにはなりません。カーネルの脆弱性と、システムサービスのほとんどのバグは、脱獄環境からは修正できません。

## 機能

- 4つの保護レベル。目立った変化のないレベルから、WebページにAppleのロックダウンモードを適用するレベルまであります。すべての保護に個別のスイッチもあります。
- WebKitの強化：最適化JITコンパイラはすべてのレベルでオフ、JITはレベル3から完全にオフ。WebGL、Web Audio、WebRTC、XSLTなどの機能はレベルに応じてオフになります。
- Appleのライブラリの脆弱性に対する、メモリ上のパッチ。TLS証明書（CVE-2026-114015）、Brotli（CVE-2026-111497）、フォントのレンダリング（CVE-2026-86950）、iMessage（CVE-2025-43200）などです。
- Safari、「メール」、メッセージングAppは一般的な画像形式だけを開きます。WebP、TIFF、DNGのファイルは、iOSがデコードする前に検査します。
- お使いのiOSバージョンに関係する既知のCVEすべての状況を示すレポート。<!--total-->2205<!---->件のCVE（主に2021〜2026年）のデータベースに基づきます。
- エクスプロイトキットCorunaとDarkSwordの公開されている痕跡、初期パスワード、SSH設定、ファイルアクセス権のスキャン。
- バックグラウンドデーモンはなく、システムや脱獄環境のファイルも変更しません。レベル1のSpeedometer 3.0のスコアは、Hisnなしのデバイスと同じです。
- 16言語の設定画面と、コマンドライン用の `hisnctl`。

## 対応バージョン

| iOS | プロセッサ |
|---|---|
| 15.0〜17.3.1 | すべて |
| 17.4〜18.7.1 | A13まで |
| 26.0〜26.0.1 | A12とA13 |

これらはDopamine 3が対応するバージョンです。HisnはiOS 16.5のiPhone 14でテストしました。ほかのバージョンへの対応は、Appleが公開しているWebKitのソースとSDKに基づいています。各バージョンで動作する機能は[VERSIONS.md](../VERSIONS.md)にまとめています。

## インストール

1. [Releasesページ](https://github.com/Yousef-Dev921/Hisn/releases)から `.deb` をダウンロードしてSileoまたはZebraでインストールするか、rootで `dpkg -i` を実行します。
2. 脱獄Appで**Userspaceを再起動**をタップします。これで、実行中のシステムサービスにもパッチが適用されます。
3. **設定 → Hisn**を開いてレベルを選ぶか、**クイックセットアップ**で最大10問の質問に答えて設定を選びます。

設定を変更したあとは、開いているAppを開き直す必要があります。バックグラウンドで一時停止中のAppは、Hisnから終了できます。

サイトやAppが動作しなくなった場合は、低いレベルを選ぶか、**詳細**で個別の保護をオフにしてください。`hisnctl disable` を実行するとHisnがオフになります。すでに開いているAppでは、開き直すまで有効です。Hisnの読み込み中にAppが3回クラッシュすると、Hisnは自動的に無効になります。

## 保護レベル

| | 1 バランス | 2 強化 | 3 強力 | 4 最大 |
|---|---|---|---|---|
| 目立った変化 | 通常のサイトではなし | あまり使われないWeb機能をオフ、速度低下なし | Web Appが約30%遅くなる | Webサイトの見た目がシンプルになる |
| ブロック済みのCVE | <!--16.5:1:blocked-->42<!----> | <!--16.5:2:blocked-->67<!----> | <!--16.5:3:blocked-->79<!----> | <!--16.5:4:blocked-->83<!----> |
| パッチ適用済みのCVE | <!--16.5:1:repaired-->6<!----> | <!--16.5:2:repaired-->5<!----> | <!--16.5:3:repaired-->5<!----> | <!--16.5:4:repaired-->5<!----> |
| 緩和済みのCVE | <!--16.5:1:reduced-->9<!----> | <!--16.5:2:reduced-->62<!----> | <!--16.5:3:reduced-->100<!----> | <!--16.5:4:reduced-->144<!----> |
| 悪用確認済み：ブロック済み + パッチ適用済み + 緩和済み | <!--16.5:1:xblocked-->8<!----> + <!--16.5:1:xrepaired-->4<!----> + <!--16.5:1:xreduced-->4<!----> | <!--16.5:2:xblocked-->8<!----> + <!--16.5:2:xrepaired-->4<!----> + <!--16.5:2:xreduced-->6<!----> | <!--16.5:3:xblocked-->9<!----> + <!--16.5:3:xrepaired-->4<!----> + <!--16.5:3:xreduced-->8<!----> | <!--16.5:4:xblocked-->10<!----> + <!--16.5:4:xrepaired-->4<!----> + <!--16.5:4:xreduced-->8<!----> |
| テストした24のWeb機能のうち動作する数 | 24 | 22 | 21 | 16 |
| Speedometer 3.0（Hisnなしで15.4）¹ | 15.4 | JITはレベル1と同じ | 10.5 | 8.8 |

件数はiOS 16.5のものです。このバージョンには、既知のCVEのうち<!--16.5:open-->1639<!---->件に対するAppleの修正がなく、そのうち<!--16.5:xopen-->37<!---->件は実際に悪用されています。

- ブロック済み：脆弱なコードに到達できないか、不正な形式のデータが到達前に拒否されます。
- パッチ適用済み：App、Webページ、ほとんどのシステムサービスで、Hisnがメモリ上でバグを修正します。Tweakを読み込まないサービスは脆弱なままです。CVE-2024-23214はレベル1ではパッチ適用済み、レベル2以上ではブロック済みです。
- 緩和済み：バグの悪用は難しくなりますが、悪用される可能性は残ります。レベル3と4では、このうち<!--16.5:3:general-->37<!---->件は全般的な強化（JITなし、RWXメモリなし）だけで対応しています。

コンポーネントをオフにすると、その中にあるまだ公開されていないバグからも保護されます。[COVERAGE.md](../COVERAGE.md)には、すべてのCVEについて、各レベルでの状況とその根拠を記載しています。

対応バージョンでHisnがブロックまたはパッチを適用する、悪用確認済みのCVE（お使いのバージョンに影響するものは、「設定」の**脆弱性レポート**に表示されます）：

| 状況 | CVE |
|---|---|
| レベル1からブロック | <!--used:1:blocked-->CVE-2022-42856, CVE-2023-23529, CVE-2023-32439, CVE-2023-37450, CVE-2023-41993, CVE-2023-42917, CVE-2024-23222, CVE-2024-44308, CVE-2025-43529, CVE-2026-125350<!----> |
| レベル3からブロック | <!--used:3:blocked-->CVE-2022-48503, CVE-2023-32435, CVE-2023-43010<!----> |
| レベル4でブロック | <!--used:4:blocked-->CVE-2022-2294, CVE-2023-5217<!----> |
| すべてのレベルでパッチを適用 | <!--used:1:repaired-->CVE-2022-22620, CVE-2023-32373, CVE-2025-24200, CVE-2025-43200, CVE-2026-86950, CVE-2026-111497<!----> |

<details><summary>各レベルで変わること</summary>

| レベル | 保護 | デメリット |
|---|---|---|
| 1 バランス | すべてのパッチ。最適化JITコンパイラはオフ。一般的な画像形式のみ（iOS 17.1まで）、WebP、TIFF、DNGは検査。WebページからIOKitへのアクセスなし。XSLTなし | Webページ内の重い計算は2〜10倍遅くなります。Webページ内で画像として使われているPDFは表示されず、iMessageでウォレットのパスは自動的にプレビューされません |
| 2 強化 | WebGL、WebGPU、Web Audio、あまり使われないWeb機能をオフ。3Dモデルのプレビューなし。コンピュータからのバックアップの復元なし。AirDropはファイルごとに確認 | Webサイトの一部の3Dゲーム、地図、オーディオツール、フォルダのアップロードは動作せず、ブラウザでの一部の通話はエンドツーエンドで暗号化されません。復元するには先に許可が必要です。バックアップの作成は引き続きできます |
| 3 強力 | JITとWebAssemblyをオフ | 重い計算は4〜50倍遅くなり、一部のWeb Appは動作しません |
| 4 最大 | WebページにAppleのロックダウンモードを適用（iOS 16以降）。WebRTCをオフ。デバイスのロック中はSiri、今日の表示、検索なし | ブラウザでの通話、Webフォント、オフラインストレージは使えず、一部のアップロードは動作しません。一部の新しいサイトは表示が不完全になります。一部の計算は最大100倍遅くなります |

</details>

¹ Webコンポーネントを使うサブテストを除いた値です。このサブテストはロックダウンモードでは動作しません。

## 制限事項

- カーネル、ドライバ、ほとんどのシステムサービスの脆弱性は修正されません。[DopamineとTrollStoreが利用する脆弱性](../DESIGN.md#vulnerabilities-used-by-dopamine-and-trollstore)も含まれます。
- すでにrootまたはカーネルへのアクセス権を持つ攻撃者は、Hisnをオフにできます。
- セーフモード中と、再起動後にもう一度脱獄するまでの間は保護されません。
- iMessageを解析するサンドボックス化されたプロセス、BlastDoorはTweakを読み込まないため、Hisnはそこでは動作しません。
- 画像の検査は、WhatsApp、Telegram、Signalの通知や共有の機能拡張など、Appの機能拡張の中では動作しません。
- 今もUIWebViewを使っているAppや、独自の画像デコーダを持つAppでは、その部分は対象外です。
- CorunaがiOS 16.2〜16.5.1で使用したCVE-2023-43000は、レベル3から緩和されるだけです。
- スキャンが探すのは、公開されている痕跡だけです。何も検出されなくても、デバイスが一度も侵害されていないという証明にはなりません。

Hisnのテストには通常のファイルと不正な形式のファイルを使い、実際のエクスプロイトは使っていません。お使いのiOSバージョンにAppleの修正がないCVEは、未修正として数えます。Appleは、バグがいつ生じたかを公表していません。詳しくは[TESTING.md](../TESTING.md)をご覧ください。

## 互換性レポート

Hisnは、バージョンによって変わるiOSの非公開関数を使用しています。そのため、ほかのデバイスからのレポートを歓迎します。特に、iPad、A8〜A11のデバイス、iOS 15.0〜15.3、17、18、26からのレポートが必要です（[特に必要なレポート](../VERSIONS.md#most-wanted-reports)）。

1. SafariでWebサイトを開き、「メッセージ」も開いてから、**設定 → Hisn → Hisnの改善に協力**に進みます。
2. テキストを確認します。デバイスの機種、iOSのバージョン、Hisnの設定が含まれますが、App、アカウント、ファイルの情報は含まれません。自動的に送信されるものはありません。
3. **GitHubで続ける**をタップします。GitHubアカウントがない場合は、**コピーまたは共有**をタップし、Xで[@yousef_dev921](https://x.com/yousef_dev921)にテキストを送ってください。

[CVEの訂正・追加](https://github.com/Yousef-Dev921/Hisn/issues/new?template=claim.yml) · [問題を報告](https://github.com/Yousef-Dev921/Hisn/issues/new?template=problem.yml)

## コマンドライン

```
hisnctl status            設定とインストール済みの構成要素
hisnctl level 1|2|3|4     保護レベルを設定
hisnctl verify            実行中のAppでHisnが有効か確認
hisnctl restart           以前の設定のまま一時停止中のAppを終了
hisnctl report            このデバイスの互換性レポート
hisnctl audit             このiOSバージョンで修正されていない既知のCVE
hisnctl scan              既知のエクスプロイトキットの痕跡を検索（読み取りのみ）
hisnctl check FILE        WebP、TIFF、DNGの画像またはフォントを検査
hisnctl harden --check    安全でないファイルアクセス権とSSH設定を検出
hisnctl disable | enable  Hisnをオフまたはオンにする
```

`status`、`audit`、`check` はrootなしで動作します。ほかのコマンドには `sudo` が必要です。ほとんどのコマンドは `--json` に対応しています。

## ビルド

Xcodeを入れたMac、`~/theos` に置いた[Theos](https://theos.dev)、`~/theos/sdks` に置いた[theos/sdks](https://github.com/theos/sdks)の `iPhoneOS16.5.sdk`、そして `brew install ldid xz` が必要です。

```
make package FINALPACKAGE=1
make test
```

[コントリビューション](../../CONTRIBUTING.md) · [パッチの追加](../ADDING_A_FIX.md) · [設計](../DESIGN.md) · [CVEデータベース](../../db/README.md) · [セキュリティポリシー](../../SECURITY.md) · [変更履歴](../../CHANGELOG.md)

## クレジット

CVEのデータは、Appleのセキュリティアドバイザリ、WebKitのコミット、CISA KEVリスト、Google Threat Intelligenceのレポートに基づいています。`fixes/brotli` のBrotliデコーダはGoogleによるものです。Hisnとこのデコーダは、MITライセンスで公開されています。

<p align="center">デベロッパ：<a href="https://x.com/yousef_dev921">@yousef_dev921</a></p>
<p align="center"><sub>サウジアラビアで❤️を込めて制作</sub></p>
