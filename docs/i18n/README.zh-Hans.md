<p align="center"><img src="../images/icon.png" width="104" alt=""></p>
<h1 align="center">Hisn · حصن</h1>
<p align="center"><b>保护已越狱的iPhone和iPad，抵御许多已知的iOS漏洞。</b><br>开源，适用于无根（rootless）越狱。不改动iOS和越狱环境的任何文件。</p>
<p align="center"><a href="../../README.md">English</a> · <a href="README.ar.md">العربية</a> · <b>简体中文</b> · <a href="README.zh-Hant.md">繁體中文</a> · <a href="README.es.md">Español</a> · <a href="README.fr.md">Français</a> · <a href="README.de.md">Deutsch</a> · <a href="README.it.md">Italiano</a> · <a href="README.pt-BR.md">Português</a> · <a href="README.ru.md">Русский</a> · <a href="README.tr.md">Türkçe</a> · <a href="README.hi.md">हिन्दी</a> · <a href="README.id.md">Indonesia</a> · <a href="README.vi.md">Tiếng Việt</a> · <a href="README.ja.md">日本語</a> · <a href="README.ko.md">한국어</a></p>

<p align="center">
<picture><source media="(prefers-color-scheme: dark)" srcset="../images/home-dark.png"><img src="../images/home.png" width="200" alt="“设置”中的Hisn"></picture>
<picture><source media="(prefers-color-scheme: dark)" srcset="../images/setup-dark.png"><img src="../images/setup.png" width="200" alt="个性化设置"></picture>
<picture><source media="(prefers-color-scheme: dark)" srcset="../images/levels-dark.png"><img src="../images/levels.png" width="200" alt="防护级别"></picture>
<picture><source media="(prefers-color-scheme: dark)" srcset="../images/report-dark.png"><img src="../images/report.png" width="200" alt="漏洞报告"></picture>
</p>

越狱的手机通常停留在旧版iOS上，因此Apple后来修复的漏洞在这些手机上仍然存在。Hisn封堵了其中数十个漏洞，并让更多漏洞更难被利用，涉及网页、信息、图片和网络连接。没有任何东西持续在后台运行。

> **Hisn不能代替iOS更新**。大多数已知漏洞无法在越狱环境下修复，内核漏洞尤其如此。对于每一个CVE，Hisn都会如实说明自己能否起作用。

## 适用范围

| iOS | 处理器 |
|---|---|
| **15.0至17.3.1** | 全部 |
| **17.4至18.7.1** | A13及更早 |
| **26.0至26.0.1** | A12和A13 |

这些是Dopamine 3支持的版本。已在搭载iOS 16.5的iPhone 14上测试；对于其他版本，我们对比了Apple公开的源代码。[你的版本上哪些功能有效](../VERSIONS.md)

| 漏洞登记年份 | ≤ 2021 | 2022 | 2023 | 2024 | 2025 | 2026 | 总计 |
|---|---|---|---|---|---|---|---|
| 数据库中的CVE | <!--year:2021-->83<!----> | <!--year:2022-->287<!----> | <!--year:2023-->327<!----> | <!--year:2024-->300<!----> | <!--year:2025-->343<!----> | <!--year:2026-->865<!----> | <!--total-->2205<!----> |

## 需要你的帮助

到目前为止，Hisn只在一台设备上运行过。最需要的是来自iPad、A8至A11处理器，以及iOS 15.0至15.3、17、18和26的报告。[最需要的报告](../VERSIONS.md#most-wanted-reports)

1. 在Safari中打开一个网站，并打开“信息”App。然后打开**设置 → Hisn → 帮助改进Hisn**，几秒钟即可看到哪些功能在你的版本上有效。
2. 阅读文本。Hisn不会自行发送任何内容。文本中包含你的设备型号、iOS版本和Hisn的设置，但不包含任何App、账户或文件信息。
3. 轻点**在GitHub上继续**。如果没有GitHub账户，请轻点**拷贝或共享**，然后在X上把文本发送给[@yousef_dev921](https://x.com/yousef_dev921)。

来自两个不同的人、且没有问题的两份报告，即可确认该版本在一类处理器上有效。

[更正或补充CVE](https://github.com/Yousef-Dev921/Hisn/issues/new?template=claim.yml) · [报告问题](https://github.com/Yousef-Dev921/Hisn/issues/new?template=problem.yml) · [添加修复](../ADDING_A_FIX.md)

## 四个级别

| | 1 均衡 | 2 增强 | 3 强力 | 4 最高 |
|---|---|---|---|---|
| **你会注意到** | 普通网站没有变化 | 不常用的网页功能停用，速度不受影响 | 网页应用慢约三分之一 | 网站外观更简单 |
| **已封堵** | <!--16.5:1:blocked-->41<!----> | <!--16.5:2:blocked-->66<!----> | <!--16.5:3:blocked-->79<!----> | <!--16.5:4:blocked-->83<!----> |
| **已修复** | <!--16.5:1:repaired-->6<!----> | <!--16.5:2:repaired-->5<!----> | <!--16.5:3:repaired-->5<!----> | <!--16.5:4:repaired-->5<!----> |
| **增加难度** | <!--16.5:1:reduced-->10<!----> | <!--16.5:2:reduced-->63<!----> | <!--16.5:3:reduced-->100<!----> | <!--16.5:4:reduced-->144<!----> |
| 已用于实际攻击：已封堵 + 已修复 + 增加难度 | <!--16.5:1:xblocked-->8<!----> + <!--16.5:1:xrepaired-->4<!----> + <!--16.5:1:xreduced-->4<!----> | <!--16.5:2:xblocked-->8<!----> + <!--16.5:2:xrepaired-->4<!----> + <!--16.5:2:xreduced-->6<!----> | <!--16.5:3:xblocked-->9<!----> + <!--16.5:3:xrepaired-->4<!----> + <!--16.5:3:xreduced-->8<!----> | <!--16.5:4:xblocked-->10<!----> + <!--16.5:4:xrepaired-->4<!----> + <!--16.5:4:xreduced-->8<!----> |
| 测试的24项网页功能中仍可使用的项数 | 24 | 22 | 21 | 16 |
| Speedometer 3.0（未安装Hisn时：15.4）¹ | 15.4 | 与级别1相同² | 10.5 | 8.8 |

数字适用于iOS 16.5。该版本有<!--16.5:open-->1639<!---->个已知CVE未修复，其中<!--16.5:xopen-->37<!---->个已用于实际攻击。**已封堵**：攻击无法触及漏洞。**已修复**：Hisn在App、网页以及它能触及的系统服务中直接修正错误本身；其他服务中的错误仍然存在。**增加难度**：攻击会失去某些所需条件，但仍可能找到其他途径。**[每个级别下的每一个CVE及其判断依据](../COVERAGE.md)**

这些漏洞曾用于实际攻击。在存在这些漏洞的大多数iOS版本上，Hisn会将其封堵或修复；设置中的**漏洞报告**会显示哪些与你的版本有关。

| 已用于实际攻击 | CVE |
|---|---|
| **已封堵** 级别1起 | <!--used:1:blocked-->CVE-2022-42856, CVE-2023-23529, CVE-2023-32439, CVE-2023-37450, CVE-2023-41993, CVE-2023-42917, CVE-2024-23222, CVE-2024-44308, CVE-2025-43529, CVE-2026-125350<!----> |
| **已封堵** 级别3起 | <!--used:3:blocked-->CVE-2022-48503, CVE-2023-32435, CVE-2023-43010<!----> |
| **已封堵** 级别4 | <!--used:4:blocked-->CVE-2022-2294, CVE-2023-5217<!----> |
| **已修复** 所有级别 | <!--used:1:repaired-->CVE-2022-22620, CVE-2023-32373, CVE-2025-24200, CVE-2025-43200, CVE-2026-86950, CVE-2026-111497<!----> |

<details><summary>各级别的作用</summary>

| 级别 | 新增内容 | 你将失去 |
|---|---|---|
| **1 均衡** | 修复iOS自身的漏洞：服务器证书、压缩的网页数据、文字绘制、网页动画、备份、重新发送的iMessage信息、手机锁定时的USB。Safari浏览器、“邮件”和信息类App仅接受常见图片格式（至iOS 17.1）。WebP、TIFF和DNG图片会在iOS打开前进行检查。网页无法再直接访问硬件，也无法使用JavaScript的优化编译器 | 网页中的大量计算慢2到10倍。网页中以图片形式显示的PDF文件、iMessage信息中钱包凭证的自动预览，以及XSLT |
| **2 增强** | 停用WebGL和WebGPU、Web Audio、不常用的网页功能、3D模型预览，以及通过电脑恢复备份，隔空投送在接收每个文件前询问 | 部分3D游戏和地图，以及网站上的音频工具和文件夹上传，还有部分浏览器通话的端到端加密。在你允许之前，无法通过电脑恢复；仍可照常备份。接收自己设备的隔空投送文件需轻点一下 |
| **3 强力** | 完全停用JavaScript编译器，并停用WebAssembly | 大量计算慢4到50倍，少数网页应用无法使用 |
| **4 最高** | 为网页启用Apple锁定模式（iOS 16及以上版本），并停用WebRTC。手机锁定时关闭Siri、“今天”视图和搜索 | 浏览器内通话、网页字体、离线存储，以及需要读取文件的上传。部分新式网站会一直显示不完整。部分计算最多慢100倍 |

</details>

¹ 不含使用Web组件的部分，因为这些部分无法在Apple锁定模式下运行。² 未在级别2下测试，因为它与级别1使用相同的编译器。

**个性化设置**最多提出十个简单的问题，例如你是否在浏览器中通话，然后根据你的回答选择设置。每项防护在**高级**中也都有单独的开关。

## 安装

1. 从[Releases](https://github.com/Yousef-Dev921/Hisn/releases)页面下载 `.deb` 文件，在Sileo或Zebra中打开，或以root身份运行 `dpkg -i`。
2. 在越狱App中轻点一次**重启用户空间**，让系统服务也获得修复。
3. 打开**设置 → Hisn**并回答问题，也可以跳过。

页面会使用你手机的语言（支持16种语言）。更改设置后，Hisn会提供一个按钮，用来关闭在后台暂停的App。再次打开时，它们会使用新设置启动。正在使用的App不受影响。不过，已暂停的App中尚未保存或发送的文本可能会丢失。

如果某个网站或App工作异常，请先选择较低的级别。`hisnctl disable` 会让Hisn在此后打开的所有App中停用。如果Hisn自身在启动时崩溃三次，它会自行关闭，“设置”中会告知你。

## 它做不到什么

- 修复内核、驱动程序和大多数系统服务中的漏洞，其中包括[Dopamine和TrollStore自身所利用的漏洞](../DESIGN.md#flaws-that-the-jailbreak-and-trollstore-use-themselves)。
- 阻止已经控制手机的攻击者。
- 保护少数仍在使用Apple的UIWebView的旧App中的网页，保护App自带的图片解码器，或在手机处于安全模式时提供任何保护。手机重启后，在你重新激活越狱之前，同样没有保护。
- 在BlastDoor内部运行，即iOS读取iMessage信息的隔离进程。
- 证明手机是干净的。安全检查只查找已公开的已知间谍软件痕迹。

关于局限的一个例子：在iOS 16.2至16.5.1上，间谍工具包Coruna通过CVE-2023-43000入侵。Hisn从级别3起会增加其难度，但无法封堵。

测试中未使用任何真实的漏洞利用程序：“已封堵”表示含有缺陷代码的功能已不存在或有害数据被拒绝，“已修复”表示修正后的代码已就位。“未修复”不代表已证实存在漏洞，因为Apple不会说明漏洞从何时开始存在。[测试了什么、如何测试](../TESTING.md)

<details><summary><b>命令行</b></summary>

```
hisnctl status            查看设置和已安装的组件
hisnctl level 1|2|3|4     选择防护级别
hisnctl verify            Hisn是否确实在打开的App中生效
hisnctl restart           关闭仍在使用旧设置的已暂停App（再次打开时启动）
hisnctl report            以可发送的文本列出在此iOS版本上有效的功能
hisnctl audit             你的iOS版本未修复的已知CVE
hisnctl scan              查找已知攻击的痕迹（不做任何更改）
hisnctl check FILE        打开WebP、TIFF、DNG图片或字体前先检查
hisnctl harden --check    有风险的文件权限和SSH设置
hisnctl disable | enable  关闭或开启全部功能
```

`status`、`audit` 和 `check` 无需root权限，其他命令需要（`sudo`）。加上 `--json` 后，大多数命令会生成机器可读的输出。

</details>

## 构建与参与

需要装有Xcode的Mac、位于 `~/theos` 的[Theos](https://theos.dev)、`brew install ldid xz`，以及放在 `~/theos/sdks` 中、来自[theos/sdks](https://github.com/theos/sdks)的 `iPhoneOS16.5.sdk`。然后运行 `make package FINALPACKAGE=1`。`make test` 只需要Xcode，会运行所有可在Mac上完成的测试。

[参与贡献](../../CONTRIBUTING.md) · [添加修复](../ADDING_A_FIX.md) · [报告安全问题](../../SECURITY.md) · [Hisn的工作原理与设计理由](../DESIGN.md) · [CVE数据库](../../db/README.md) · [更新记录](../../CHANGELOG.md)

MIT许可证，`fixes/brotli` 中Google的brotli解码器也采用该许可证。数据来源：Apple安全公告、WebKit提交记录、CISA已被利用漏洞清单，以及Google关于Coruna和DarkSword的报告。

<p align="center">开发者：<a href="https://x.com/yousef_dev921">@yousef_dev921</a></p>
<p align="center"><sub>用❤️制作于沙特阿拉伯</sub></p>
