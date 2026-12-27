<p align="center"><img src="../images/icon.png" width="104" alt=""></p>
<h1 align="center">Hisn · حصن</h1>
<p align="center"><b>面向无根（rootless）越狱的安全插件：<br>针对已知iOS漏洞的补丁和缓解措施。</b><br>iPhone和iPad · iOS 15.0至18.7.1和26.0至26.0.1</p>
<p align="center"><a href="#安装"><b>安装</b></a> · <a href="#功能">功能</a> · <a href="#防护级别">防护级别</a> · <a href="#局限">局限</a> · <a href="../COVERAGE.md">CVE列表</a> · <a href="#文档">文档</a></p>
<p align="center"><sub><a href="../../README.md">English</a> · <a href="README.ar.md">العربية</a> · <b>简体中文</b> · <a href="README.zh-Hant.md">繁體中文</a> · <a href="README.es.md">Español</a> · <a href="README.fr.md">Français</a> · <a href="README.de.md">Deutsch</a> · <a href="README.it.md">Italiano</a> · <a href="README.pt-BR.md">Português (Brasil)</a> · <a href="README.ru.md">Русский</a> · <a href="README.tr.md">Türkçe</a> · <a href="README.hi.md">हिन्दी</a> · <a href="README.id.md">Bahasa Indonesia</a> · <a href="README.vi.md">Tiếng Việt</a> · <a href="README.ja.md">日本語</a> · <a href="README.ko.md">한국어</a></sub></p>

<p align="center">
<picture><source media="(prefers-color-scheme: dark)" srcset="../images/home-dark.png"><img src="../images/home.png" width="23.5%" alt="“设置”中的Hisn，防护已启用"></picture>
<picture><source media="(prefers-color-scheme: dark)" srcset="../images/setup-dark.png"><img src="../images/setup.png" width="23.5%" alt="快速设置中关于网页3D游戏的问题"></picture>
<picture><source media="(prefers-color-scheme: dark)" srcset="../images/levels-dark.png"><img src="../images/levels.png" width="23.5%" alt="四个防护级别及其CVE数量"></picture>
<picture><source media="(prefers-color-scheme: dark)" srcset="../images/report-dark.png"><img src="../images/report.png" width="23.5%" alt="漏洞报告，列出已遭在野利用的CVE"></picture>
</p>
<p align="center"><sub>状态 · 快速设置 · 防护级别 · 漏洞报告</sub></p>

越狱设备通常停留在旧版iOS上，Apple后来修复的漏洞在这些设备上仍然存在。Hisn保护iOS中处理不可信数据的部分：WebKit、图像解码、iMessage、TLS、隔空投送和备份。

综合所有支持的iOS版本和防护级别，Hisn覆盖的CVE数量如下：

<div align="center">

| 覆盖的CVE | 已阻断或已修补 | 覆盖且已遭在野利用 |
|:---:|:---:|:---:|
| **<!--covered-->190<!---->** | **<!--stopped-->150<!---->** | **<!--xcovered-->29<!---->** |

</div>

覆盖的CVE中未被阻断或修补的，均已缓解。

Where Hisn only turns a feature or a compiler off and nothing shows that this affects a CVE, that is general hardening: it is not counted as covered.

> [!IMPORTANT]
> Hisn不能代替iOS更新。内核漏洞和系统服务中的大多数漏洞无法通过插件修复。

## 功能

四个防护级别，从正常使用时无明显变化，到为网页启用Apple锁定模式。每项防护也都有单独的开关。

| 领域 | Hisn的作用 |
|---|---|
| **WebKit加固** | 所有级别均关闭JIT优化编译器，从级别3起完全关闭JIT，并根据级别关闭WebGL、Web Audio、WebRTC、XSLT等功能 |
| **补丁** | 在内存中修补Apple系统库的漏洞，例如TLS证书 (CVE-2026-114015)、Brotli (CVE-2026-111497)、字体渲染 (CVE-2026-86950) 和iMessage (CVE-2025-43200)。 Of these, only the TLS one counts as patched; the others count as mitigated, and the iMessage one rests on an outside analysis of Apple's fix. |
| **图像** | 在网页、“邮件”、“信息”、WhatsApp、Telegram和Signal中，WebP、TIFF和DNG文件会在iOS解码前进行检查。在iOS 17.1及更早版本上，这些地方只能打开常见图像格式 |
| **漏洞报告** | 漏洞报告列出你的iOS版本未修复的每个CVE的状态，数据库包含Apple安全公告中的<!--total-->2205<!---->个CVE（大多为2021年起） |
| **安全扫描** | 扫描Coruna漏洞利用工具包和DarkSword漏洞利用链的已公开痕迹、默认密码、SSH设置和文件权限 |

- 没有持续运行的守护进程，也不更改任何iOS系统文件。
- 只有运行 `sudo hisnctl harden --fix` 时，越狱环境文件的所有者和权限才会更改（可用 `--undo` 还原）。
- 部分防护会更改Apple自带的iOS设置，移除Hisn时会改回原样。
- 级别1的Speedometer 3.0得分与未安装Hisn的设备相同。
- 设置界面支持16种语言，并提供命令行工具 `hisnctl`。

## 支持的版本

| iOS | 处理器 |
|---|---|
| 15.0至17.3.1 | 全部 |
| 17.4至18.7.1 | A13及更早 |
| 26.0至26.0.1 | A12和A13 |

这些是Dopamine 3支持的版本。Hisn已在搭载iOS 16.5和Dopamine 3.0.13的iPhone 14上测试；其他越狱工具，例如palera1n（无根）和RootHide，未经测试。对其他版本的支持基于Apple公开的WebKit源代码和SDK；参见[各版本上预期可用的功能](../VERSIONS.md)。

## 安装

Hisn需要带有ElleKit和PreferenceLoader的无根（rootless）越狱。

1. 从[最新版本](https://github.com/Yousef-Dev921/Hisn/releases/latest)下载 `.deb` 文件，用Sileo或Zebra安装，或以root身份运行 `dpkg -i`。
2. 在越狱App中轻点**重启用户空间**，让正在运行的系统服务也得到修补。
3. 打开**设置 → Hisn**并选择级别，或通过**快速设置**回答最多10个问题，由它选择设置。

更改设置后，已打开的App需要关闭后重新打开。Hisn可以替你关闭在后台挂起的App。

### 故障排除

- 如果某个网站或App无法正常工作，请选择较低的级别，或在**高级**中关闭单项防护。
- `sudo hisnctl disable` 会关闭Hisn；已打开的App在重新打开之前仍受保护。
- 如果24小时内因Hisn启动而发生三次崩溃，它会自行停用。
- App Store和侧载App（WhatsApp、Telegram和Signal除外）的崩溃不计算在内，以免某个App能借此关掉防护；如果其中某个App无法打开，请在**设置 → Hisn**中关闭**防护**，或运行 `sudo hisnctl disable`。

### 卸载

在Sileo或Zebra中移除Hisn，然后重启用户空间。移除时，Hisn更改过的iOS设置也会改回原样。如果你运行过 `hisnctl harden --fix` 并想恢复原来的文件权限，请在移除Hisn之前运行 `sudo hisnctl harden --undo`。

> [!WARNING]
> 请在移除越狱之前先移除Hisn。否则，级别4会让网页锁定模式保持开启，并让锁定屏幕上的Siri、“今天”视图和搜索保持关闭；从级别2起，隔空投送会继续在接收每个文件前询问。

## 防护级别

| | 1 均衡 | 2 增强 | 3 强力 | 4 最高 |
|---|---|---|---|---|
| 可察觉的变化 | 普通网站无变化 | 网站上的3D和音频工具停用，隔空投送始终询问，无法通过电脑恢复备份 | 网页应用慢约30% | 网站外观更简单 |
| 已阻断的CVE | <!--16.5:1:blocked-->42<!----> | <!--16.5:2:blocked-->65<!----> | <!--16.5:3:blocked-->77<!----> | <!--16.5:4:blocked-->81<!----> |
| 已修补的CVE | <!--16.5:1:repaired-->1<!----> | <!--16.5:2:repaired-->1<!----> | <!--16.5:3:repaired-->1<!----> | <!--16.5:4:repaired-->1<!----> |
| 已缓解的CVE | <!--16.5:1:reduced-->14<!----> | <!--16.5:2:reduced-->20<!----> | <!--16.5:3:reduced-->22<!----> | <!--16.5:4:reduced-->35<!----> |
| 已遭在野利用：已阻断 + 已修补 + 已缓解 | <!--16.5:1:xblocked-->8<!----> + <!--16.5:1:xrepaired-->0<!----> + <!--16.5:1:xreduced-->8<!----> | <!--16.5:2:xblocked-->8<!----> + <!--16.5:2:xrepaired-->0<!----> + <!--16.5:2:xreduced-->9<!----> | <!--16.5:3:xblocked-->8<!----> + <!--16.5:3:xrepaired-->0<!----> + <!--16.5:3:xreduced-->11<!----> | <!--16.5:4:xblocked-->9<!----> + <!--16.5:4:xrepaired-->0<!----> + <!--16.5:4:xreduced-->12<!----> |
| CVEs with general hardening only (not counted) | <!--16.5:1:general-->0<!----> | <!--16.5:2:general-->36<!----> | <!--16.5:3:general-->71<!----> | <!--16.5:4:general-->88<!----> |
| 测试的24项网页功能中可用的项数 | 24 | 22 | 21 | 16 |
| Speedometer 3.0（未安装Hisn时为15.4）¹ | 15.4 | JIT与级别1相同 | 10.5 | 8.8 |

计数适用于iOS 16.5。该版本缺少Apple对<!--16.5:open-->1641<!---->个已知CVE的修复，其中<!--16.5:xopen-->37<!---->个已遭在野利用。

¹ 不含使用Web组件的子测试，这些子测试无法在锁定模式下运行。

<details><summary><b>各级别的具体更改</b></summary>

| 级别 | 防护 | 代价 |
|---|---|---|
| 1 均衡 | 所有补丁。关闭JIT优化编译器。仅限常见图像格式（iOS 17.1及更早版本），并检查WebP、TIFF和DNG。网页无法访问IOKit（iOS 16及更高版本）。关闭XSLT | 网页中的大量计算慢2到10倍。网页中无法将PDF文件用作图像（iOS 16及更高版本），iMessage不会自动预览钱包凭证、表盘和订单。部分旧XML页面会失去样式 (XSLT) |
| 2 增强 | 关闭WebGL、WebGPU、Web Audio和不常用的网页功能。不预览3D模型（USDZ、Reality）。无法通过电脑恢复备份。隔空投送在接收每个文件前询问 | 网站上的部分3D游戏、地图、音频工具和文件夹上传无法使用，部分浏览器通话没有端对端加密。恢复备份前需先允许；仍可照常备份 |
| 3 强力 | 关闭JIT和WebAssembly | 大量计算慢4到50倍，少数网页应用无法使用 |
| 4 最高 | 为网页启用Apple锁定模式（iOS 16及更高版本）。关闭WebRTC。设备锁定时关闭Siri、“今天”视图和搜索 | 无法在浏览器中通话，大多数网页字体无法载入（SVG图像内的字体仍会载入），没有离线存储，部分上传功能无法使用。数学公式显示为纯文本，不太常见的视频和图像格式无法载入。部分新式网站显示不完整。部分计算最多慢100倍 |

</details>

### 状态的含义

| 状态 | 含义 |
|---|---|
| 已阻断 | 无法通过Hisn覆盖的攻击路径触及存在漏洞的代码，或格式异常的数据在到达该代码之前就被拒绝 |
| 已修补 | Hisn在App、网页和大多数系统服务的内存中修正错误。不加载插件的服务仍存在漏洞 |
| Mitigated | Harder to attack, not fixed. Hisn closes one way to the bug, or removes something that an attack on it needs, and something known about this CVE shows that this matters. An attack may still work |
| General hardening | Hisn has turned off a feature or a compiler, but nothing shows that this makes any difference for this bug. It is not counted as mitigated or covered: treat the CVE as open |

关闭某个组件还可能防范其中尚未公开的漏洞。[CVE列表](../COVERAGE.md)列出了Hisn能覆盖或检测的每个CVE在各级别的状态及其依据，以及它在iOS 16.5上未覆盖的已遭在野利用的CVE。`hisnctl audit --all` 列出你的iOS版本未修复的所有CVE。

<details><summary><b>Hisn阻断或修补的已遭在野利用的CVE</b></summary>

以支持的版本为准。设置中的**漏洞报告**会显示影响你的版本的CVE。

| 状态 | CVE |
|---|---|
| 从级别1起阻断 | <!--used:1:blocked-->CVE-2022-42856, CVE-2023-23529, CVE-2023-32439, CVE-2023-37450, CVE-2023-41993, CVE-2023-42917, CVE-2024-23222, CVE-2024-44308, CVE-2025-43529, CVE-2026-125350<!----> |
| 从级别3起阻断 | <!--used:3:blocked-->CVE-2022-48503, CVE-2023-32435<!----> |
| 在级别4阻断 | <!--used:4:blocked-->CVE-2022-2294, CVE-2023-5217<!----> |
| 在所有级别修补 | <!--used:1:repaired-->CVE-2022-22620, CVE-2023-32373<!----> |

</details>

## 局限

- 不修复内核、驱动程序和大多数系统服务中的漏洞，其中包括[Dopamine和TrollStore所利用的漏洞](../DESIGN.md#vulnerabilities-used-by-dopamine-and-trollstore)。
- 已能在App沙盒之外运行代码，或已取得root或内核权限的攻击者，可以关闭Hisn。
- 在安全模式下，以及重启后到重新越狱之前，没有任何防护。
- BlastDoor（解析iMessage信息的沙盒进程）不加载插件，因此Hisn不在其中运行。
- WebKit's GPU process, which likely draws the text of web pages, does not load tweaks. The font patch (CVE-2026-86950) does not reach it.
- In apps, the Brotli patch (CVE-2026-111497) replaces only streamed decompression; the one-call function keeps Apple's decoder.
- 图像检查不在App扩展中运行，例如WhatsApp、Telegram和Signal的通知扩展和共享扩展。
- 仍在使用UIWebView或自带图像解码器的App，其相应部分不在覆盖范围内。
- 隔空投送：Hisn修补了证书漏洞 (CVE-2026-114015)，但没有应对另一种陌生发送者也能使用的攻击手法（截至2026年12月Apple尚未修复）；如果你的隔空投送密钥已经被窃取，Hisn也无能为力。不使用隔空投送时，请将其设为“接收关闭”（[详情](../DESIGN.md#airdrop)）。
- CVE-2023-43000, used by Coruna on iOS 16.2 to 16.5.1, is not covered: from level 3 there is only general hardening, which is not counted.
- 扫描仅查找已公开的痕迹。未发现痕迹并不能证明设备从未被入侵。

Hisn使用正常文件和格式异常的文件进行了测试，未使用真实的漏洞利用程序。如果你的iOS版本缺少Apple的修复，相应的CVE即计为未修复；Apple不会公布漏洞是何时引入的。参见[Hisn是如何测试的](../TESTING.md)。

## 兼容性报告

Hisn使用的iOS私有函数会随版本变化，因此欢迎提交来自其他设备的报告，尤其是iPad、A8至A11设备，以及iOS 15.0至15.3、17、18和26（[最需要的报告](../VERSIONS.md#most-wanted-reports)）。

1. 在Safari浏览器中打开一个网站，并打开“信息”，然后前往**设置 → Hisn → 帮助改进Hisn**。
2. 检查文本。其中包含你的设备型号和处理器、iOS和越狱版本、Hisn设置，以及哪些功能在你的设备上可用，但不包含任何App名称、账户或文件。不会自动发送任何内容。
3. 轻点**在GitHub上继续**。如果没有GitHub账户，请轻点**拷贝或共享**，然后在X上将文本发送给[@yousef_dev921](https://x.com/yousef_dev921)。

表单： [兼容性报告](https://github.com/Yousef-Dev921/Hisn/issues/new?template=version.yml) · [更正或添加CVE](https://github.com/Yousef-Dev921/Hisn/issues/new?template=claim.yml) · [报告问题](https://github.com/Yousef-Dev921/Hisn/issues/new?template=problem.yml)

## 命令行

| 命令 | 作用 |
|---|---|
| `hisnctl status` | 查看设置和已安装的组件 |
| `hisnctl level 1\|2\|3\|4` | 设置防护级别 |
| `hisnctl verify` | 检查Hisn是否在运行中的App里生效 |
| `hisnctl restart` | 关闭仍在使用旧设置的已挂起App |
| `hisnctl report` | 生成此设备的兼容性报告 |
| `hisnctl audit` | 列出此iOS版本未修复的已知CVE |
| `hisnctl scan` | 查找已知漏洞利用链的痕迹（只读） |
| `hisnctl check FILE` | 检查WebP、TIFF或DNG图像或字体 |
| `hisnctl harden --check` | 查找不安全的文件权限、默认密码、有风险的SSH设置和调试服务器 |
| `hisnctl harden --fix` | 更改越狱环境文件的所有者和权限 |
| `hisnctl harden --undo` | 还原原来的所有者和权限 |
| `hisnctl disable \| enable` | 关闭或开启Hisn |

`status`、`audit` 和 `check` 无需root权限；其他命令需要 `sudo`。大多数命令支持 `--json`。

## 构建

需要装有Xcode的Mac、位于 `~/theos` 的[Theos](https://theos.dev)、放在 `~/theos/sdks` 中来自[theos/sdks](https://github.com/theos/sdks)的 `iPhoneOS16.5.sdk`，以及 `brew install ldid xz`。

```sh
make package FINALPACKAGE=1
make test
```

## 文档

| 页面 | 内容 |
|---|---|
| [CVE列表](../COVERAGE.md) | Hisn能覆盖或检测的每个CVE，及其在各级别的状态和依据 |
| [支持的版本](../VERSIONS.md) | 各iOS版本上预期可用的功能，以及需要哪些报告 |
| [设计](../DESIGN.md) | Hisn的工作原理 |
| [测试](../TESTING.md) | 测试了什么、如何测试，以及哪些未测试 |
| [CVE数据库](../../db/README.md) | 数据来源和各状态的判定规则 |
| [添加补丁](../ADDING_A_FIX.md) | 如何添加补丁或防护 |
| [参与贡献](../../CONTRIBUTING.md) | 如何协助、构建和测试 |
| [安全政策](../../SECURITY.md) | 如何私下报告Hisn中的漏洞 |
| [更新日志](../../CHANGELOG.md) | 每个版本的变化 |
| [许可证](../../LICENSE) | MIT |

## 致谢

CVE数据来自Apple安全公告、WebKit提交记录、CISA KEV清单，以及Google威胁情报和Kaspersky的报告。有几个补丁基于以下公开研究：[Calif](https://calif.io/research/airdrop)（隔空投送和字体渲染）、BoringSSLCertFix和cve-2026-114015-fix的作者（TLS证书）、Quarkslab (CVE-2025-24200) 以及jaybird1291 (CVE-2025-43200)；关机日志检查沿用Kaspersky的iShutdown方法。`fixes/brotli` 中的Brotli解码器由Google开发。Hisn和该解码器均以[MIT许可证](../../LICENSE)发布。

<p align="center">开发者：<a href="https://x.com/yousef_dev921">@yousef_dev921</a></p>
<p align="center"><sub>用❤️制作于沙特阿拉伯</sub></p>
