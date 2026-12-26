<p align="center"><img src="../images/icon.png" width="104" alt=""></p>
<h1 align="center">Hisn · حصن</h1>
<p align="center"><b>保護已越獄的 iPhone 和 iPad，抵禦許多已知的 iOS 漏洞。</b><br>開放原始碼，適用於 rootless 越獄。不會更動 iOS 和越獄環境的任何檔案。</p>
<p align="center"><a href="../../README.md">English</a> · <a href="README.ar.md">العربية</a> · <a href="README.zh-Hans.md">简体中文</a> · <b>繁體中文</b> · <a href="README.es.md">Español</a> · <a href="README.fr.md">Français</a> · <a href="README.de.md">Deutsch</a> · <a href="README.it.md">Italiano</a> · <a href="README.pt-BR.md">Português</a> · <a href="README.ru.md">Русский</a> · <a href="README.tr.md">Türkçe</a> · <a href="README.hi.md">हिन्दी</a> · <a href="README.id.md">Indonesia</a> · <a href="README.vi.md">Tiếng Việt</a> · <a href="README.ja.md">日本語</a> · <a href="README.ko.md">한국어</a></p>

<p align="center">
<picture><source media="(prefers-color-scheme: dark)" srcset="../images/home-dark.png"><img src="../images/home.png" width="200" alt="「設定」中的 Hisn"></picture>
<picture><source media="(prefers-color-scheme: dark)" srcset="../images/setup-dark.png"><img src="../images/setup.png" width="200" alt="個人化設定"></picture>
<picture><source media="(prefers-color-scheme: dark)" srcset="../images/levels-dark.png"><img src="../images/levels.png" width="200" alt="防護等級"></picture>
<picture><source media="(prefers-color-scheme: dark)" srcset="../images/report-dark.png"><img src="../images/report.png" width="200" alt="漏洞報告"></picture>
</p>

越獄的手機通常停留在舊版 iOS，因此 Apple 後來修正的漏洞在這些手機上依然存在。Hisn 封堵了其中數十個漏洞，並讓更多漏洞更難被利用，涵蓋網頁、訊息、圖片和網路連線。沒有任何東西持續在背景執行。

> **Hisn 無法取代 iOS 更新**。大多數已知漏洞無法在越獄環境中修正，核心漏洞尤其如此。針對每一個 CVE，Hisn 都會如實說明自己是否幫得上忙。

## 適用範圍

| iOS | 處理器 |
|---|---|
| **15.0 至 17.3.1** | 全部 |
| **17.4 至 18.7.1** | A13 和更早的處理器 |
| **26.0 至 26.0.1** | A12 和 A13 |

這些是 Dopamine 3 支援的版本。已在搭載 iOS 16.5 的 iPhone 14 上測試；至於其他版本，我們比對了 Apple 公開的原始碼。[你的版本上哪些功能有效](../VERSIONS.md)

| 漏洞登錄年份 | ≤ 2021 | 2022 | 2023 | 2024 | 2025 | 2026 | 總計 |
|---|---|---|---|---|---|---|---|
| 資料庫中的 CVE | <!--year:2021-->83<!----> | <!--year:2022-->287<!----> | <!--year:2023-->327<!----> | <!--year:2024-->300<!----> | <!--year:2025-->343<!----> | <!--year:2026-->865<!----> | <!--total-->2205<!----> |

## 需要你的協助

到目前為止，Hisn 只在一部裝置上執行過。最需要的是來自 iPad、A8 至 A11 處理器，以及 iOS 15.0 至 15.3、17、18 和 26 的報告。[最需要的報告](../VERSIONS.md#most-wanted-reports)

1. 在 Safari 中打開一個網站，並打開「訊息」App。接著打開**設定 → Hisn → 協助改進 Hisn**，幾秒鐘就能看到哪些功能在你的版本上有效。
2. 閱讀文字。Hisn 不會自行傳送任何內容。文字中包含你的裝置型號、iOS 版本和 Hisn 的設定，但不包含任何 App、帳號或檔案資訊。
3. 點一下**在 GitHub 上繼續**。如果沒有 GitHub 帳號，請點一下**拷貝或分享**，然後在 X 上將文字傳送給 [@yousef_dev921](https://x.com/yousef_dev921)。

來自兩個不同的人、且沒有問題的兩份報告，即可確認該版本在一類處理器上有效。

[更正或補充 CVE](https://github.com/Yousef-Dev921/Hisn/issues/new?template=claim.yml) · [回報問題](https://github.com/Yousef-Dev921/Hisn/issues/new?template=problem.yml) · [新增修正](../ADDING_A_FIX.md)

## 四個等級

| | 1 均衡 | 2 加強 | 3 強力 | 4 最高 |
|---|---|---|---|---|
| **你會注意到** | 一般網站沒有變化 | 少用的網頁功能停用，速度不受影響 | 網頁 App 約慢三分之一 | 網站外觀較簡單 |
| **已封堵** | <!--16.5:1:blocked-->41<!----> | <!--16.5:2:blocked-->66<!----> | <!--16.5:3:blocked-->79<!----> | <!--16.5:4:blocked-->83<!----> |
| **已修復** | <!--16.5:1:repaired-->6<!----> | <!--16.5:2:repaired-->5<!----> | <!--16.5:3:repaired-->5<!----> | <!--16.5:4:repaired-->5<!----> |
| **提高難度** | <!--16.5:1:reduced-->10<!----> | <!--16.5:2:reduced-->63<!----> | <!--16.5:3:reduced-->100<!----> | <!--16.5:4:reduced-->144<!----> |
| 曾用於實際攻擊：已封堵 + 已修復 + 提高難度 | <!--16.5:1:xblocked-->8<!----> + <!--16.5:1:xrepaired-->4<!----> + <!--16.5:1:xreduced-->4<!----> | <!--16.5:2:xblocked-->8<!----> + <!--16.5:2:xrepaired-->4<!----> + <!--16.5:2:xreduced-->6<!----> | <!--16.5:3:xblocked-->9<!----> + <!--16.5:3:xrepaired-->4<!----> + <!--16.5:3:xreduced-->8<!----> | <!--16.5:4:xblocked-->10<!----> + <!--16.5:4:xrepaired-->4<!----> + <!--16.5:4:xreduced-->8<!----> |
| 測試的 24 項網頁功能中仍可使用的項數 | 24 | 22 | 21 | 16 |
| Speedometer 3.0（未安裝 Hisn 時：15.4）¹ | 15.4 | 與等級 1 相同² | 10.5 | 8.8 |

數字適用於 iOS 16.5。該版本有 <!--16.5:open-->1639<!----> 個已知 CVE 未修正，其中 <!--16.5:xopen-->37<!----> 個曾用於實際攻擊。**已封堵**：攻擊無法觸及漏洞。**已修復**：Hisn 在 App、網頁以及它能觸及的系統服務中直接修正錯誤本身；其他服務中的錯誤依然存在。**提高難度**：攻擊會失去某些必要條件，但仍可能找到其他途徑。**[每個等級下的每一個 CVE 及其判斷依據](../COVERAGE.md)**

這些漏洞曾用於實際攻擊。在存在這些漏洞的大多數 iOS 版本上，Hisn 會將其封堵或修復；設定中的**漏洞報告**會顯示哪些與你的版本有關。

| 曾用於實際攻擊 | CVE |
|---|---|
| **已封堵** 等級 1 起 | <!--used:1:blocked-->CVE-2022-42856, CVE-2023-23529, CVE-2023-32439, CVE-2023-37450, CVE-2023-41993, CVE-2023-42917, CVE-2024-23222, CVE-2024-44308, CVE-2025-43529, CVE-2026-125350<!----> |
| **已封堵** 等級 3 起 | <!--used:3:blocked-->CVE-2022-48503, CVE-2023-32435, CVE-2023-43010<!----> |
| **已封堵** 等級 4 | <!--used:4:blocked-->CVE-2022-2294, CVE-2023-5217<!----> |
| **已修復** 所有等級 | <!--used:1:repaired-->CVE-2022-22620, CVE-2023-32373, CVE-2025-24200, CVE-2025-43200, CVE-2026-86950, CVE-2026-111497<!----> |

<details><summary>各等級的作用</summary>

| 等級 | 新增內容 | 你會失去 |
|---|---|---|
| **1 均衡** | 修正 iOS 本身的漏洞：伺服器憑證、壓縮的網頁資料、文字繪製、網頁動畫、備份、重新傳送的 iMessage 訊息、手機鎖定時的 USB。Safari、「郵件」和訊息類 App 僅接受常見圖片格式（至 iOS 17.1）。WebP、TIFF 和 DNG 圖片會在 iOS 打開前進行檢查。網頁無法再直接取用硬體，也無法使用 JavaScript 的最佳化編譯器 | 網頁中的大量運算慢 2 到 10 倍。網頁中以圖片形式顯示的 PDF 檔案、iMessage 訊息中錢包票卡的自動預覽，以及 XSLT |
| **2 加強** | 停用 WebGL 和 WebGPU、Web Audio、少用的網頁功能、3D 模型預覽，以及透過電腦回復備份，AirDrop 在接收每個檔案前詢問 | 部分 3D 遊戲和地圖，以及網站上的音訊工具和檔案夾上傳，還有部分瀏覽器通話的端對端加密。在你允許之前，無法透過電腦回復；仍可照常備份。接收自己裝置的 AirDrop 檔案需點一下 |
| **3 強力** | 完全停用 JavaScript 編譯器，並停用 WebAssembly | 大量運算慢 4 到 50 倍，少數網頁 App 無法使用 |
| **4 最高** | 為網頁啟用 Apple 封閉模式（iOS 16 或以上版本），並停用 WebRTC。手機鎖定時關閉 Siri、「今天」顯示方式和搜尋 | 瀏覽器中的通話、網頁字體、離線儲存空間，以及需要讀取檔案的上傳。部分新式網站會一直顯示不完整。部分運算最多慢 100 倍 |

</details>

¹ 不含使用 Web 元件的部分，因為這些部分無法在 Apple 封閉模式下執行。² 未在等級 2 下測試，因為它與等級 1 使用相同的編譯器。

**個人化設定**最多提出十個簡單的問題，例如你是否在瀏覽器中通話，然後依你的回答選擇設定。每項防護在**進階**中也都有獨立的開關。

## 安裝

1. 從 [Releases](https://github.com/Yousef-Dev921/Hisn/releases) 頁面下載 `.deb` 檔案，以 Sileo 或 Zebra 打開，或以 root 身分執行 `dpkg -i`。
2. 在越獄 App 中點一次 **Reboot Userspace**，讓系統服務也獲得修正。
3. 打開**設定 → Hisn** 並回答問題，也可以略過。

頁面會使用你手機的語言（支援 16 種語言）。更改設定後，Hisn 會提供一個按鈕，用來關閉在背景暫停的 App。再次打開時，它們會以新設定啟動。使用中的 App 不受影響。不過，已暫停的 App 中尚未儲存或傳送的文字可能會遺失。

如果某個網站或 App 運作異常，請先選擇較低的等級。`hisnctl disable` 會讓 Hisn 在此後打開的所有 App 中停用。如果 Hisn 本身在啟動時當掉三次，它會自行關閉，「設定」中會告知你。

## 它做不到的事

- 修正核心、驅動程式或多數系統服務中的漏洞，其中包括 [Dopamine 和 TrollStore 本身所利用的漏洞](../DESIGN.md#flaws-that-the-jailbreak-and-trollstore-use-themselves)。
- 阻擋已經控制手機的攻擊者。
- 保護少數仍在使用 Apple 的 UIWebView 的舊 App 中的網頁、保護 App 自帶的圖片解碼器，或在手機處於安全模式時提供任何保護。手機重新啟動後，在你重新啟用越獄之前，同樣沒有保護。
- 在 BlastDoor 內部運作，也就是 iOS 讀取 iMessage 訊息的隔離程序。
- 證明手機是乾淨的。安全檢查只會尋找已公開的已知間諜軟體跡象。

關於限制的一個例子：在 iOS 16.2 至 16.5.1 上，間諜工具包 Coruna 透過 CVE-2023-43000 入侵。Hisn 從等級 3 起會提高其難度，但無法封堵。

測試時未使用任何真實的漏洞利用程式：「已封堵」代表含有瑕疵程式碼的功能已不存在或有害資料遭到拒絕，「已修復」代表修正後的程式碼已就位。「未修正」不代表已證實存在漏洞，因為 Apple 不會說明漏洞從何時開始存在。[測試了什麼、如何測試](../TESTING.md)

<details><summary><b>命令列</b></summary>

```
hisnctl status            查看設定和已安裝的元件
hisnctl level 1|2|3|4     選擇防護等級
hisnctl verify            Hisn 是否確實在開啟中的 App 裡生效
hisnctl restart           關閉仍在使用舊設定的已暫停 App（再次打開時啟動）
hisnctl report            以可傳送的文字列出在此 iOS 版本上有效的功能
hisnctl audit             你的 iOS 版本未修正的已知 CVE
hisnctl scan              尋找已知攻擊的跡象（不做任何更改）
hisnctl check FILE        打開 WebP、TIFF、DNG 圖片或字體前先檢查
hisnctl harden --check    有風險的檔案權限和 SSH 設定
hisnctl disable | enable  關閉或開啟全部功能
```

`status`、`audit` 和 `check` 不需要 root 權限，其他指令則需要（`sudo`）。加上 `--json` 後，大多數指令會輸出機器可讀的格式。

</details>

## 建置與參與

需要裝有 Xcode 的 Mac、位於 `~/theos` 的 [Theos](https://theos.dev)、`brew install ldid xz`，以及放在 `~/theos/sdks` 中、來自 [theos/sdks](https://github.com/theos/sdks) 的 `iPhoneOS16.5.sdk`。然後執行 `make package FINALPACKAGE=1`。`make test` 只需要 Xcode，會執行所有可在 Mac 上進行的測試。

[參與貢獻](../../CONTRIBUTING.md) · [新增修正](../ADDING_A_FIX.md) · [回報安全性問題](../../SECURITY.md) · [Hisn 的運作原理與設計理由](../DESIGN.md) · [CVE 資料庫](../../db/README.md) · [更動紀錄](../../CHANGELOG.md)

MIT 授權條款，`fixes/brotli` 中 Google 的 brotli 解碼器也適用。資料來源：Apple 安全性公告、WebKit 提交紀錄、CISA 的已遭利用漏洞清單，以及 Google 關於 Coruna 和 DarkSword 的報告。

<p align="center">開發者：<a href="https://x.com/yousef_dev921">@yousef_dev921</a></p>
<p align="center"><sub>用 ❤️ 製作於沙烏地阿拉伯</sub></p>
