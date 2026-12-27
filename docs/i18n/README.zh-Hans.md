<p align="center"><img src="../images/icon.png" width="104" alt=""></p>
<h1 align="center">Hisn · حصن</h1>
<p align="center"><b>适用于无根（rootless）越狱的已知iOS漏洞补丁和缓解措施。</b><br>iPhone和iPad · iOS 15.0至18.7.1和26.0至26.0.1</p>
<p align="center"><a href="../../README.md">English</a> · <a href="README.ar.md">العربية</a> · <b>简体中文</b> · <a href="README.zh-Hant.md">繁體中文</a> · <a href="README.es.md">Español</a> · <a href="README.fr.md">Français</a> · <a href="README.de.md">Deutsch</a> · <a href="README.it.md">Italiano</a> · <a href="README.pt-BR.md">Português</a> · <a href="README.ru.md">Русский</a> · <a href="README.tr.md">Türkçe</a> · <a href="README.hi.md">हिन्दी</a> · <a href="README.id.md">Indonesia</a> · <a href="README.vi.md">Tiếng Việt</a> · <a href="README.ja.md">日本語</a> · <a href="README.ko.md">한국어</a></p>

<p align="center">
<picture><source media="(prefers-color-scheme: dark)" srcset="../images/home-dark.png"><img src="../images/home.png" width="200" alt="“设置”中的Hisn"></picture>
<picture><source media="(prefers-color-scheme: dark)" srcset="../images/setup-dark.png"><img src="../images/setup.png" width="200" alt="快速设置"></picture>
<picture><source media="(prefers-color-scheme: dark)" srcset="../images/levels-dark.png"><img src="../images/levels.png" width="200" alt="防护级别"></picture>
<picture><source media="(prefers-color-scheme: dark)" srcset="../images/report-dark.png"><img src="../images/report.png" width="200" alt="漏洞报告"></picture>
</p>

越狱设备通常停留在旧版iOS上，Apple后来修复的漏洞在这些设备上仍然存在。在所有支持的版本中，Hisn共覆盖其中<!--covered-->354<!---->个CVE：<!--stopped-->159<!---->个已阻断或已修补，其余已缓解。这<!--covered-->354<!---->个CVE中有<!--xcovered-->34<!---->个已遭在野利用。Hisn保护iOS中处理不可信数据的部分：WebKit、图像解码、iMessage、TLS、隔空投送和备份。

> Hisn不能代替iOS更新。内核漏洞和系统服务中的大多数漏洞无法在越狱环境中修复。

## 功能

- 四个防护级别，从无明显变化到为网页启用Apple锁定模式。每项防护也都有单独的开关。
- WebKit加固：所有级别均关闭JIT优化编译器，从级别3起完全关闭JIT，并根据级别关闭WebGL、Web Audio、WebRTC、XSLT等功能。
- 在内存中修补Apple系统库的漏洞，例如TLS证书 (CVE-2026-114015)、Brotli (CVE-2026-111497)、字体渲染 (CVE-2026-86950) 和iMessage (CVE-2025-43200)。
- Safari浏览器、“邮件”和即时通讯App仅打开常见图像格式，WebP、TIFF和DNG文件会在iOS解码前进行检查。
- 漏洞报告列出你的iOS版本中每个已知CVE的状态，数据库包含<!--total-->2205<!---->个CVE（大多为2021至2026年）。
- 扫描Coruna和DarkSword漏洞利用工具包的已公开痕迹、默认密码、SSH设置和文件权限。
- 没有后台守护进程，不更改系统或越狱环境的文件。级别1的Speedometer 3.0得分与未安装Hisn的设备相同。
- 设置界面支持16种语言，并提供命令行工具 `hisnctl`。

## 支持的版本

| iOS | 处理器 |
|---|---|
| 15.0至17.3.1 | 全部 |
| 17.4至18.7.1 | A13及更早 |
| 26.0至26.0.1 | A12和A13 |

这些是Dopamine 3支持的版本。Hisn已在搭载iOS 16.5的iPhone 14上测试。对其他版本的支持基于Apple公开的WebKit源代码和SDK；[VERSIONS.md](../VERSIONS.md)列出了各版本上有效的功能。

## 安装

1. 从[Releases页面](https://github.com/Yousef-Dev921/Hisn/releases)下载 `.deb` 文件，用Sileo或Zebra安装，或以root身份运行 `dpkg -i`。
2. 在越狱App中轻点**重启用户空间**，让正在运行的系统服务也得到修补。
3. 打开**设置 → Hisn**并选择级别，或通过**快速设置**回答最多10个问题，由它选择设置。

更改设置后，需要重新打开已打开的App。Hisn可以替你关闭在后台挂起的App。

如果某个网站或App无法正常工作，请选择较低的级别，或在**高级**中关闭单项防护。`hisnctl disable` 会关闭Hisn；已打开的App在重新打开之前仍受保护。如果加载Hisn时App崩溃三次，它会自行停用。

## 防护级别

| | 1 均衡 | 2 增强 | 3 强力 | 4 最高 |
|---|---|---|---|---|
| 可察觉的变化 | 普通网站无变化 | 停用不常用的网页功能，速度不受影响 | 网页应用慢约30% | 网站外观更简单 |
| 已阻断的CVE | <!--16.5:1:blocked-->42<!----> | <!--16.5:2:blocked-->67<!----> | <!--16.5:3:blocked-->79<!----> | <!--16.5:4:blocked-->83<!----> |
| 已修补的CVE | <!--16.5:1:repaired-->6<!----> | <!--16.5:2:repaired-->5<!----> | <!--16.5:3:repaired-->5<!----> | <!--16.5:4:repaired-->5<!----> |
| 已缓解的CVE | <!--16.5:1:reduced-->9<!----> | <!--16.5:2:reduced-->62<!----> | <!--16.5:3:reduced-->100<!----> | <!--16.5:4:reduced-->144<!----> |
| 已遭在野利用：已阻断 + 已修补 + 已缓解 | <!--16.5:1:xblocked-->8<!----> + <!--16.5:1:xrepaired-->4<!----> + <!--16.5:1:xreduced-->4<!----> | <!--16.5:2:xblocked-->8<!----> + <!--16.5:2:xrepaired-->4<!----> + <!--16.5:2:xreduced-->6<!----> | <!--16.5:3:xblocked-->9<!----> + <!--16.5:3:xrepaired-->4<!----> + <!--16.5:3:xreduced-->8<!----> | <!--16.5:4:xblocked-->10<!----> + <!--16.5:4:xrepaired-->4<!----> + <!--16.5:4:xreduced-->8<!----> |
| 测试的24项网页功能中可用的项数 | 24 | 22 | 21 | 16 |
| Speedometer 3.0（未安装Hisn时为15.4）¹ | 15.4 | JIT与级别1相同 | 10.5 | 8.8 |

计数适用于iOS 16.5。该版本缺少Apple对<!--16.5:open-->1639<!---->个已知CVE的修复，其中<!--16.5:xopen-->37<!---->个已遭在野利用。

- 已阻断：无法触及存在漏洞的代码，或格式异常的数据在到达该代码之前就被拒绝。
- 已修补：Hisn在App、网页和大多数系统服务的内存中修正错误。不加载插件的服务仍存在漏洞。CVE-2024-23214在级别1为已修补，从级别2起为已阻断。
- 已缓解：漏洞更难被利用，但仍有可能被利用。在级别3和4，其中<!--16.5:3:general-->37<!---->个仅由通用加固覆盖（无JIT，无RWX内存）。

关闭某个组件还能防范其中尚未公开的漏洞。[COVERAGE.md](../COVERAGE.md)列出了每个CVE在各级别的状态及其依据。

以下是Hisn在支持的版本上阻断或修补的已遭在野利用的CVE（设置中的**漏洞报告**会显示影响你的版本的CVE）：

| 状态 | CVE |
|---|---|
| 从级别1起阻断 | <!--used:1:blocked-->CVE-2022-42856, CVE-2023-23529, CVE-2023-32439, CVE-2023-37450, CVE-2023-41993, CVE-2023-42917, CVE-2024-23222, CVE-2024-44308, CVE-2025-43529, CVE-2026-125350<!----> |
| 从级别3起阻断 | <!--used:3:blocked-->CVE-2022-48503, CVE-2023-32435, CVE-2023-43010<!----> |
| 在级别4阻断 | <!--used:4:blocked-->CVE-2022-2294, CVE-2023-5217<!----> |
| 在所有级别修补 | <!--used:1:repaired-->CVE-2022-22620, CVE-2023-32373, CVE-2025-24200, CVE-2025-43200, CVE-2026-86950, CVE-2026-111497<!----> |

<details><summary>各级别的具体更改</summary>

| 级别 | 防护 | 代价 |
|---|---|---|
| 1 均衡 | 所有补丁。关闭JIT优化编译器。仅限常见图像格式（至iOS 17.1），并检查WebP、TIFF和DNG。网页无法访问IOKit。关闭XSLT | 网页中的大量计算慢2到10倍。网页中无法将PDF文件用作图像，iMessage不会自动预览钱包凭证 |
| 2 增强 | 关闭WebGL、WebGPU、Web Audio和不常用的网页功能。不预览3D模型。无法通过电脑恢复备份。隔空投送在接收每个文件前询问 | 网站上的部分3D游戏、地图、音频工具和文件夹上传无法使用，部分浏览器通话没有端对端加密。恢复备份前需先允许；仍可照常备份 |
| 3 强力 | 关闭JIT和WebAssembly | 大量计算慢4到50倍，少数网页应用无法使用 |
| 4 最高 | 为网页启用Apple锁定模式（iOS 16及更高版本）。关闭WebRTC。设备锁定时关闭Siri、“今天”视图和搜索 | 无法在浏览器中通话，没有网页字体，没有离线存储，部分上传功能无法使用。部分新式网站显示不完整。部分计算最多慢100倍 |

</details>

¹ 不含使用Web组件的子测试，这些子测试无法在锁定模式下运行。

## 局限

- 不修复内核、驱动程序和大多数系统服务中的漏洞，其中包括[Dopamine和TrollStore所利用的漏洞](../DESIGN.md#vulnerabilities-used-by-dopamine-and-trollstore)。
- 已取得root或内核权限的攻击者可以关闭Hisn。
- 在安全模式下，以及重启后到重新越狱之前，没有任何防护。
- BlastDoor（解析iMessage信息的沙盒进程）不加载插件，因此Hisn不在其中运行。
- 图像检查不在App扩展中运行，例如WhatsApp、Telegram和Signal的通知扩展和共享扩展。
- 仍在使用UIWebView或自带图像解码器的App，其相应部分不在覆盖范围内。
- Coruna在iOS 16.2至16.5.1上使用的CVE-2023-43000仅能缓解，且从级别3起才有效。
- 扫描仅查找已公开的痕迹。未发现痕迹并不能证明设备从未被入侵。

Hisn使用正常文件和格式异常的文件进行了测试，未使用真实的漏洞利用程序。如果你的iOS版本缺少Apple的修复，相应的CVE即计为未修复；Apple不会公布漏洞是何时引入的。参见[TESTING.md](../TESTING.md)。

## 兼容性报告

Hisn使用的iOS私有函数会随版本变化，因此欢迎提交来自其他设备的报告，尤其是iPad、A8至A11设备，以及iOS 15.0至15.3、17、18和26（[最需要的报告](../VERSIONS.md#most-wanted-reports)）。

1. 在Safari浏览器中打开一个网站，并打开“信息”，然后前往**设置 → Hisn → 帮助改进Hisn**。
2. 检查文本。其中包含你的设备型号、iOS版本和Hisn设置，但不包含任何App、账户或文件信息。不会自动发送任何内容。
3. 轻点**在GitHub上继续**。如果没有GitHub账户，请轻点**拷贝或共享**，然后在X上将文本发送给[@yousef_dev921](https://x.com/yousef_dev921)。

[更正或添加CVE](https://github.com/Yousef-Dev921/Hisn/issues/new?template=claim.yml) · [报告问题](https://github.com/Yousef-Dev921/Hisn/issues/new?template=problem.yml)

## 命令行

```
hisnctl status            查看设置和已安装的组件
hisnctl level 1|2|3|4     设置防护级别
hisnctl verify            检查Hisn是否在运行中的App里生效
hisnctl restart           关闭仍在使用旧设置的已挂起App
hisnctl report            生成此设备的兼容性报告
hisnctl audit             列出此iOS版本未修复的已知CVE
hisnctl scan              查找已知漏洞利用工具包的痕迹（只读）
hisnctl check FILE        检查WebP、TIFF或DNG图像或字体
hisnctl harden --check    查找不安全的文件权限和SSH设置
hisnctl disable | enable  关闭或开启Hisn
```

`status`、`audit` 和 `check` 无需root权限；其他命令需要 `sudo`。大多数命令支持 `--json`。

## 构建

需要装有Xcode的Mac、位于 `~/theos` 的[Theos](https://theos.dev)、放在 `~/theos/sdks` 中来自[theos/sdks](https://github.com/theos/sdks)的 `iPhoneOS16.5.sdk`，以及 `brew install ldid xz`。

```
make package FINALPACKAGE=1
make test
```

[参与贡献](../../CONTRIBUTING.md) · [添加补丁](../ADDING_A_FIX.md) · [设计](../DESIGN.md) · [CVE数据库](../../db/README.md) · [安全政策](../../SECURITY.md) · [更新日志](../../CHANGELOG.md)

## 致谢

CVE数据来自Apple安全公告、WebKit提交记录、CISA KEV清单和Google威胁情报报告。`fixes/brotli` 中的Brotli解码器由Google开发。Hisn和该解码器均以MIT许可证发布。

<p align="center">开发者：<a href="https://x.com/yousef_dev921">@yousef_dev921</a></p>
<p align="center"><sub>用❤️制作于沙特阿拉伯</sub></p>
