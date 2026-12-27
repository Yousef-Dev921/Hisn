<p align="center"><img src="../images/icon.png" width="104" alt=""></p>
<h1 align="center">Hisn · حصن</h1>
<p align="center"><b>適用於 rootless 越獄的安全插件：<br>針對已知 iOS 漏洞的修補與緩解措施。</b><br>iPhone 和 iPad · iOS 15.0 至 18.7.1 和 26.0 至 26.0.1</p>
<p align="center"><a href="#安裝"><b>安裝</b></a> · <a href="#功能">功能</a> · <a href="#防護等級">防護等級</a> · <a href="#限制">限制</a> · <a href="../COVERAGE.md">CVE 清單</a> · <a href="#文件">文件</a></p>
<p align="center"><sub><a href="../../README.md">English</a> · <a href="README.ar.md">العربية</a> · <a href="README.zh-Hans.md">简体中文</a> · <b>繁體中文</b> · <a href="README.es.md">Español</a> · <a href="README.fr.md">Français</a> · <a href="README.de.md">Deutsch</a> · <a href="README.it.md">Italiano</a> · <a href="README.pt-BR.md">Português (Brasil)</a> · <a href="README.ru.md">Русский</a> · <a href="README.tr.md">Türkçe</a> · <a href="README.hi.md">हिन्दी</a> · <a href="README.id.md">Bahasa Indonesia</a> · <a href="README.vi.md">Tiếng Việt</a> · <a href="README.ja.md">日本語</a> · <a href="README.ko.md">한국어</a></sub></p>

<p align="center">
<picture><source media="(prefers-color-scheme: dark)" srcset="../images/home-dark.png"><img src="../images/home.png" width="23.5%" alt="「設定」中的 Hisn，防護已啟用"></picture>
<picture><source media="(prefers-color-scheme: dark)" srcset="../images/setup-dark.png"><img src="../images/setup.png" width="23.5%" alt="快速設定中關於網頁 3D 遊戲的問題"></picture>
<picture><source media="(prefers-color-scheme: dark)" srcset="../images/levels-dark.png"><img src="../images/levels.png" width="23.5%" alt="四個防護等級及其 CVE 數量"></picture>
<picture><source media="(prefers-color-scheme: dark)" srcset="../images/report-dark.png"><img src="../images/report.png" width="23.5%" alt="漏洞報告，列出已遭實際利用的 CVE"></picture>
</p>
<p align="center"><sub>狀態 · 快速設定 · 防護等級 · 漏洞報告</sub></p>

越獄裝置通常停留在舊版 iOS，Apple 後來修正的漏洞在這些裝置上依然存在。Hisn 保護 iOS 中處理不受信任資料的部分：WebKit、影像解碼、iMessage、TLS、AirDrop 和備份。

綜合所有支援的 iOS 版本和防護等級，Hisn 涵蓋的 CVE 數量如下：

<div align="center">

| 涵蓋的 CVE | 已阻擋或已修補 | 涵蓋且已遭實際利用 |
|:---:|:---:|:---:|
| **<!--covered-->190<!---->** | **<!--stopped-->150<!---->** | **<!--xcovered-->29<!---->** |

</div>

涵蓋的 CVE 中未被阻擋或修補的，均已緩解。

Where Hisn only turns a feature or a compiler off and nothing shows that this affects a CVE, that is general hardening: it is not counted as covered.

> [!IMPORTANT]
> Hisn 無法取代 iOS 更新。核心漏洞和系統服務中的大多數漏洞無法透過插件修正。

## 功能

四個防護等級，從正常使用時沒有明顯變化，到為網頁啟用 Apple 封閉模式。每項防護也都有獨立的開關。

| 領域 | Hisn 的作用 |
|---|---|
| **WebKit 強化** | 所有等級皆關閉 JIT 最佳化編譯器，從等級 3 起完全關閉 JIT，並依等級關閉 WebGL、Web Audio、WebRTC、XSLT 等功能 |
| **修補程式** | 在記憶體中修補 Apple 系統函式庫的漏洞，例如 TLS 憑證（CVE-2026-114015）、Brotli（CVE-2026-111497）、字體渲染（CVE-2026-86950）和 iMessage（CVE-2025-43200）。 Of these, only the TLS one counts as patched; the others count as mitigated, and the iMessage one rests on an outside analysis of Apple's fix. |
| **影像** | 在網頁、「郵件」、「訊息」、WhatsApp、Telegram 和 Signal 中，WebP、TIFF 和 DNG 檔案會在 iOS 解碼前先經過檢查。在 iOS 17.1 及更早版本上，這些地方只能打開常見的影像格式 |
| **漏洞報告** | 漏洞報告列出你的 iOS 版本未修正的每個 CVE 的狀態，資料庫包含 Apple 安全性公告中的 <!--total-->2205<!----> 個 CVE（大多為 2021 年起） |
| **安全掃描** | 掃描 Coruna 漏洞攻擊套件和 DarkSword 漏洞攻擊鏈的已公開跡象、預設密碼、SSH 設定和檔案權限 |

- 沒有持續執行的常駐程式，也不更動任何 iOS 系統檔案。
- 只有執行 `sudo hisnctl harden --fix` 時，越獄環境檔案的擁有者和權限才會更改（可用 `--undo` 還原）。
- 部分防護會更改 Apple 自己的 iOS 設定，移除 Hisn 時會改回原狀。
- 等級 1 的 Speedometer 3.0 分數與未安裝 Hisn 的裝置相同。
- 設定介面支援 16 種語言，並提供命令列工具 `hisnctl`。

## 支援的版本

| iOS | 處理器 |
|---|---|
| 15.0 至 17.3.1 | 全部 |
| 17.4 至 18.7.1 | A13 和更早的處理器 |
| 26.0 至 26.0.1 | A12 和 A13 |

這些是 Dopamine 3 支援的版本。Hisn 已在搭載 iOS 16.5 和 Dopamine 3.0.13 的 iPhone 14 上測試；其他越獄工具，例如 palera1n（rootless）和 RootHide，未經測試。對其他版本的支援是依據 Apple 公開的 WebKit 原始碼和 SDK；請參閱[各版本上預期可用的功能](../VERSIONS.md)。

## 安裝

Hisn 需要具備 ElleKit 和 PreferenceLoader 的 rootless 越獄。

1. 從[最新版本](https://github.com/Yousef-Dev921/Hisn/releases/latest)下載 `.deb` 檔案，以 Sileo 或 Zebra 安裝，或以 root 身分執行 `dpkg -i`。
2. 在越獄 App 中點一下**重新啟動使用者空間**，讓執行中的系統服務也獲得修補。
3. 打開**設定 → Hisn** 並選擇等級，或透過**快速設定**回答最多 10 個問題，由它選擇設定。

更改設定後，已開啟的 App 需要關閉後重新打開。Hisn 可以替你關閉在背景暫停的 App。

### 疑難排解

- 如果某個網站或 App 無法正常運作，請選擇較低的等級，或在**進階**中關閉單項防護。
- `sudo hisnctl disable` 會關閉 Hisn；已開啟的 App 在重新打開之前仍受保護。
- 如果 24 小時內因 Hisn 啟動而發生三次當機，它會自行停用。
- App Store 和側載 App（WhatsApp、Telegram 和 Signal 除外）的當機不列入計算，以免某個 App 能藉此關掉防護；如果其中某個 App 打不開，請在**設定 → Hisn** 中關閉**防護**，或執行 `sudo hisnctl disable`。

### 解除安裝

在 Sileo 或 Zebra 中移除 Hisn，然後重新啟動使用者空間。移除時，Hisn 更改過的 iOS 設定也會改回原狀。如果你執行過 `hisnctl harden --fix`，並想恢復原本的檔案權限，請在移除 Hisn 之前執行 `sudo hisnctl harden --undo`。

> [!WARNING]
> 請在移除越獄之前先移除 Hisn。否則，等級 4 會讓網頁封閉模式保持開啟，並讓鎖定畫面上的 Siri、「今天概覽」和搜尋保持關閉；從等級 2 起，AirDrop 會繼續在接收每個檔案前詢問。

## 防護等級

| | 1 均衡 | 2 加強 | 3 強力 | 4 最高 |
|---|---|---|---|---|
| 可察覺的變化 | 一般網站沒有變化 | 網站上的 3D 和音訊工具停用，AirDrop 一律詢問，無法透過電腦回復備份 | 網頁 App 約慢 30% | 網站外觀較簡單 |
| 已阻擋的 CVE | <!--16.5:1:blocked-->42<!----> | <!--16.5:2:blocked-->65<!----> | <!--16.5:3:blocked-->77<!----> | <!--16.5:4:blocked-->81<!----> |
| 已修補的 CVE | <!--16.5:1:repaired-->1<!----> | <!--16.5:2:repaired-->1<!----> | <!--16.5:3:repaired-->1<!----> | <!--16.5:4:repaired-->1<!----> |
| 已緩解的 CVE | <!--16.5:1:reduced-->14<!----> | <!--16.5:2:reduced-->20<!----> | <!--16.5:3:reduced-->22<!----> | <!--16.5:4:reduced-->35<!----> |
| 已遭實際利用：已阻擋 + 已修補 + 已緩解 | <!--16.5:1:xblocked-->8<!----> + <!--16.5:1:xrepaired-->0<!----> + <!--16.5:1:xreduced-->8<!----> | <!--16.5:2:xblocked-->8<!----> + <!--16.5:2:xrepaired-->0<!----> + <!--16.5:2:xreduced-->9<!----> | <!--16.5:3:xblocked-->8<!----> + <!--16.5:3:xrepaired-->0<!----> + <!--16.5:3:xreduced-->11<!----> | <!--16.5:4:xblocked-->9<!----> + <!--16.5:4:xrepaired-->0<!----> + <!--16.5:4:xreduced-->12<!----> |
| CVEs with general hardening only (not counted) | <!--16.5:1:general-->0<!----> | <!--16.5:2:general-->36<!----> | <!--16.5:3:general-->71<!----> | <!--16.5:4:general-->88<!----> |
| 測試的 24 項網頁功能中可用的項數 | 24 | 22 | 21 | 16 |
| Speedometer 3.0（未安裝 Hisn 時為 15.4）¹ | 15.4 | JIT 與等級 1 相同 | 10.5 | 8.8 |

計數適用於 iOS 16.5。該版本缺少 Apple 對 <!--16.5:open-->1641<!----> 個已知 CVE 的修正，其中 <!--16.5:xopen-->37<!----> 個已遭實際利用。

¹ 不含使用 Web 元件的子測試，這些子測試無法在封閉模式下執行。

<details><summary><b>各等級的具體更動</b></summary>

| 等級 | 防護 | 代價 |
|---|---|---|
| 1 均衡 | 所有修補程式。關閉 JIT 最佳化編譯器。僅限常見影像格式（iOS 17.1 及更早版本），並檢查 WebP、TIFF 和 DNG。網頁無法存取 IOKit（iOS 16 或以上版本）。關閉 XSLT | 網頁中的大量運算慢 2 到 10 倍。網頁中無法將 PDF 檔案當作圖片使用（iOS 16 或以上版本），iMessage 不會自動預覽錢包票卡、錶面和訂單。部分舊 XML 網頁會失去樣式（XSLT） |
| 2 加強 | 關閉 WebGL、WebGPU、Web Audio 和少用的網頁功能。不預覽 3D 模型（USDZ、Reality）。無法透過電腦回復備份。AirDrop 在接收每個檔案前詢問 | 網站上的部分 3D 遊戲、地圖、音訊工具和檔案夾上傳無法使用，部分瀏覽器通話沒有端對端加密。回復備份前需先允許；仍可照常備份 |
| 3 強力 | 關閉 JIT 和 WebAssembly | 大量運算慢 4 到 50 倍，少數網頁 App 無法使用 |
| 4 最高 | 為網頁啟用 Apple 封閉模式（iOS 16 或以上版本）。關閉 WebRTC。裝置鎖定時關閉 Siri、「今天概覽」和搜尋 | 無法在瀏覽器中通話，大多數網頁字體無法載入（SVG 影像內的字體仍會載入），沒有離線儲存空間，部分上傳功能無法使用。數學公式會以純文字顯示，較少見的影片和影像格式無法載入。部分新式網站顯示不完整。部分運算最多慢 100 倍 |

</details>

### 狀態的意義

| 狀態 | 意義 |
|---|---|
| 已阻擋 | 無法透過 Hisn 涵蓋的攻擊路徑觸及含有漏洞的程式碼，或格式異常的資料在到達該程式碼之前就遭到拒絕 |
| 已修補 | Hisn 在 App、網頁和多數系統服務的記憶體中修正錯誤。不載入插件的服務仍有漏洞 |
| Mitigated | Harder to attack, not fixed. Hisn closes one way to the bug, or removes something that an attack on it needs, and something known about this CVE shows that this matters. An attack may still work |
| General hardening | Hisn has turned off a feature or a compiler, but nothing shows that this makes any difference for this bug. It is not counted as mitigated or covered: treat the CVE as open |

關閉某個元件也可能防範其中尚未公開的漏洞。[CVE 清單](../COVERAGE.md) 列出了 Hisn 涵蓋或能偵測的每個 CVE 在各等級的狀態及其依據，以及它在 iOS 16.5 上未涵蓋但已遭實際利用的 CVE。`hisnctl audit --all` 會列出你的 iOS 版本未修正的所有 CVE。

<details><summary><b>Hisn 阻擋或修補的已遭實際利用的 CVE</b></summary>

以支援的版本為準。設定中的**漏洞報告**會顯示影響你的版本的 CVE。

| 狀態 | CVE |
|---|---|
| 從等級 1 起阻擋 | <!--used:1:blocked-->CVE-2022-42856, CVE-2023-23529, CVE-2023-32439, CVE-2023-37450, CVE-2023-41993, CVE-2023-42917, CVE-2024-23222, CVE-2024-44308, CVE-2025-43529, CVE-2026-125350<!----> |
| 從等級 3 起阻擋 | <!--used:3:blocked-->CVE-2022-48503, CVE-2023-32435<!----> |
| 在等級 4 阻擋 | <!--used:4:blocked-->CVE-2022-2294, CVE-2023-5217<!----> |
| 在所有等級修補 | <!--used:1:repaired-->CVE-2022-22620, CVE-2023-32373<!----> |

</details>

## 限制

- 不修正核心、驅動程式和多數系統服務中的漏洞，其中包括 [Dopamine 和 TrollStore 所利用的漏洞](../DESIGN.md#vulnerabilities-used-by-dopamine-and-trollstore)。
- 已能在 App 沙盒之外執行程式碼，或已取得 root 或核心權限的攻擊者，可以關閉 Hisn。
- 在安全模式下，以及重新開機後到重新越獄之前，沒有任何防護。
- BlastDoor（解析 iMessage 訊息的沙盒程序）不載入插件，因此 Hisn 不在其中執行。
- WebKit's GPU process, which likely draws the text of web pages, does not load tweaks. The font patch (CVE-2026-86950) does not reach it.
- In apps, the Brotli patch (CVE-2026-111497) replaces only streamed decompression; the one-call function keeps Apple's decoder.
- 影像檢查不會在 App 延伸功能中執行，例如 WhatsApp、Telegram 和 Signal 的通知與分享延伸功能。
- 仍在使用 UIWebView 或自帶影像解碼器的 App，其相應部分不在涵蓋範圍內。
- AirDrop：Hisn 修補了憑證漏洞（CVE-2026-114015），但沒有處理另一種陌生傳送者也能使用的攻擊手法（截至 2026 年 12 月 Apple 尚未修正）；如果你的 AirDrop 金鑰已經遭竊，Hisn 也無能為力。不使用 AirDrop 時，請設為「關閉接收」（[詳細資訊](../DESIGN.md#airdrop)）。
- CVE-2023-43000, used by Coruna on iOS 16.2 to 16.5.1, is not covered: from level 3 there is only general hardening, which is not counted.
- 掃描只會尋找已公開的跡象。未發現跡象並不能證明裝置從未遭到入侵。

Hisn 使用正常檔案和格式異常的檔案進行了測試，未使用真實的漏洞攻擊程式。如果你的 iOS 版本缺少 Apple 的修正，相應的 CVE 即計為未修正；Apple 不會公布漏洞是何時引入的。請參閱 [Hisn 的測試方式](../TESTING.md)。

## 相容性報告

Hisn 使用的 iOS 私有函式會隨版本變化，因此歡迎提交來自其他裝置的報告，尤其是 iPad、A8 至 A11 裝置，以及 iOS 15.0 至 15.3、17、18 和 26（[最需要的報告](../VERSIONS.md#most-wanted-reports)）。

1. 在 Safari 中打開一個網站，並打開「訊息」，然後前往**設定 → Hisn → 協助改進 Hisn**。
2. 檢查文字。其中包含你的裝置型號和處理器、iOS 和越獄版本、Hisn 設定，以及哪些功能在你的裝置上可運作，但不包含任何 App 名稱、帳號或檔案。不會自動傳送任何內容。
3. 點一下**在 GitHub 上繼續**。如果沒有 GitHub 帳號，請點一下**拷貝或分享**，然後在 X 上將文字傳送給 [@yousef_dev921](https://x.com/yousef_dev921)。

表單： [相容性報告](https://github.com/Yousef-Dev921/Hisn/issues/new?template=version.yml) · [更正或加入 CVE](https://github.com/Yousef-Dev921/Hisn/issues/new?template=claim.yml) · [回報問題](https://github.com/Yousef-Dev921/Hisn/issues/new?template=problem.yml)

## 命令列

| 指令 | 作用 |
|---|---|
| `hisnctl status` | 查看設定和已安裝的元件 |
| `hisnctl level 1\|2\|3\|4` | 設定防護等級 |
| `hisnctl verify` | 檢查 Hisn 是否在執行中的 App 裡運作 |
| `hisnctl restart` | 關閉仍在使用舊設定的已暫停 App |
| `hisnctl report` | 產生此裝置的相容性報告 |
| `hisnctl audit` | 列出此 iOS 版本未修正的已知 CVE |
| `hisnctl scan` | 尋找已知漏洞攻擊鏈的跡象（唯讀） |
| `hisnctl check FILE` | 檢查 WebP、TIFF 或 DNG 影像或字體 |
| `hisnctl harden --check` | 尋找不安全的檔案權限、預設密碼、有風險的 SSH 設定和除錯伺服器 |
| `hisnctl harden --fix` | 更改越獄環境檔案的擁有者和權限 |
| `hisnctl harden --undo` | 還原原本的擁有者和權限 |
| `hisnctl disable \| enable` | 關閉或開啟 Hisn |

`status`、`audit` 和 `check` 不需要 root 權限；其他指令需要 `sudo`。大多數指令支援 `--json`。

## 建置

需要裝有 Xcode 的 Mac、位於 `~/theos` 的 [Theos](https://theos.dev)、放在 `~/theos/sdks` 中來自 [theos/sdks](https://github.com/theos/sdks) 的 `iPhoneOS16.5.sdk`，以及 `brew install ldid xz`。

```sh
make package FINALPACKAGE=1
make test
```

## 文件

| 頁面 | 內容 |
|---|---|
| [CVE 清單](../COVERAGE.md) | Hisn 涵蓋或能偵測的每個 CVE，及其在各等級的狀態和依據 |
| [支援的版本](../VERSIONS.md) | 各 iOS 版本上預期可用的功能，以及需要哪些報告 |
| [設計](../DESIGN.md) | Hisn 的運作方式 |
| [測試](../TESTING.md) | 測試了什麼、如何測試，以及哪些未測試 |
| [CVE 資料庫](../../db/README.md) | 資料來源和各狀態的判定規則 |
| [新增修補程式](../ADDING_A_FIX.md) | 如何新增修補程式或防護 |
| [參與貢獻](../../CONTRIBUTING.md) | 如何協助、建置和測試 |
| [安全政策](../../SECURITY.md) | 如何私下回報 Hisn 的漏洞 |
| [更新日誌](../../CHANGELOG.md) | 各版本的變更 |
| [授權](../../LICENSE) | MIT |

## 致謝

CVE 資料來自 Apple 安全性公告、WebKit 提交紀錄、CISA KEV 清單，以及 Google 威脅情報和 Kaspersky 的報告。有幾個修補程式是以下列公開研究為基礎：[Calif](https://calif.io/research/airdrop)（AirDrop 和字體渲染）、BoringSSLCertFix 和 cve-2026-114015-fix 的作者（TLS 憑證）、Quarkslab（CVE-2025-24200）以及 jaybird1291（CVE-2025-43200）；關機記錄檢查沿用 Kaspersky 的 iShutdown 方法。`fixes/brotli` 中的 Brotli 解碼器由 Google 開發。Hisn 和該解碼器均以 [MIT 授權條款](../../LICENSE)發布。

<p align="center">開發者：<a href="https://x.com/yousef_dev921">@yousef_dev921</a></p>
<p align="center"><sub>用 ❤️ 製作於沙烏地阿拉伯</sub></p>
