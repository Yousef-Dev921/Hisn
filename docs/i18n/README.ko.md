<p align="center"><img src="../images/icon.png" width="104" alt=""></p>
<h1 align="center">Hisn · حصن</h1>
<p align="center"><b>탈옥한 iPhone과 iPad를 알려진 여러 iOS 취약점으로부터 보호합니다.</b><br>오픈 소스이며 rootless 탈옥용입니다. iOS와 탈옥 환경의 파일은 변경하지 않습니다.</p>
<p align="center"><a href="../../README.md">English</a> · <a href="README.ar.md">العربية</a> · <a href="README.zh-Hans.md">简体中文</a> · <a href="README.zh-Hant.md">繁體中文</a> · <a href="README.es.md">Español</a> · <a href="README.fr.md">Français</a> · <a href="README.de.md">Deutsch</a> · <a href="README.it.md">Italiano</a> · <a href="README.pt-BR.md">Português</a> · <a href="README.ru.md">Русский</a> · <a href="README.tr.md">Türkçe</a> · <a href="README.hi.md">हिन्दी</a> · <a href="README.id.md">Indonesia</a> · <a href="README.vi.md">Tiếng Việt</a> · <a href="README.ja.md">日本語</a> · <b>한국어</b></p>

<p align="center">
<picture><source media="(prefers-color-scheme: dark)" srcset="../images/home-dark.png"><img src="../images/home.png" width="200" alt="설정의 Hisn"></picture>
<picture><source media="(prefers-color-scheme: dark)" srcset="../images/setup-dark.png"><img src="../images/setup.png" width="200" alt="맞춤 설정"></picture>
<picture><source media="(prefers-color-scheme: dark)" srcset="../images/levels-dark.png"><img src="../images/levels.png" width="200" alt="보호 수준"></picture>
<picture><source media="(prefers-color-scheme: dark)" srcset="../images/report-dark.png"><img src="../images/report.png" width="200" alt="취약점 보고서"></picture>
</p>

탈옥한 휴대전화는 보통 이전 iOS 버전에 머물러 있어, Apple이 이후에 수정한 취약점이 그대로 남습니다. Hisn은 웹 페이지, 메시지, 사진, 연결과 관련된 취약점 중 수십 개를 차단하고, 더 많은 취약점을 악용하기 어렵게 만듭니다. 백그라운드에서 계속 실행되는 것은 없습니다.

> **Hisn은 iOS 업데이트를 대신하지 않습니다**. 알려진 취약점 대부분, 특히 커널의 취약점은 탈옥 환경에서 수정할 수 없습니다. Hisn은 모든 CVE에 대해 도움이 되는지 솔직하게 알려 줍니다.

## 지원 범위

| iOS | 프로세서 |
|---|---|
| **15.0~17.3.1** | 모두 |
| **17.4~18.7.1** | A13까지 |
| **26.0~26.0.1** | A12 및 A13 |

Dopamine 3이 지원하는 버전입니다. iOS 16.5가 설치된 iPhone 14에서 테스트했으며, 다른 버전은 Apple이 공개한 소스를 비교했습니다. [사용 중인 버전에서 작동하는 기능](../VERSIONS.md)

| 취약점 등록 연도 | ≤ 2021 | 2022 | 2023 | 2024 | 2025 | 2026 | 전체 |
|---|---|---|---|---|---|---|---|
| 데이터베이스의 CVE | <!--year:2021-->83<!----> | <!--year:2022-->287<!----> | <!--year:2023-->327<!----> | <!--year:2024-->300<!----> | <!--year:2025-->343<!----> | <!--year:2026-->865<!----> | <!--total-->2205<!----> |

## 도움이 필요합니다

지금까지 Hisn은 기기 한 대에서만 실행되었습니다. 특히 iPad, A8~A11 프로세서, iOS 15.0~15.3, 17, 18, 26의 보고서가 필요합니다. [가장 필요한 보고서](../VERSIONS.md#most-wanted-reports)

1. Safari에서 웹 사이트를 열고 메시지 앱도 엽니다. 그런 다음 **설정 → Hisn → Hisn 개선 돕기**를 열면 사용 중인 버전에서 무엇이 작동하는지 몇 초 안에 보여 줍니다.
2. 텍스트를 읽어 봅니다. Hisn은 스스로 아무것도 보내지 않습니다. 텍스트에는 기기 모델, iOS 버전, Hisn 설정이 포함되지만 앱, 계정, 파일은 포함되지 않습니다.
3. **GitHub에서 계속**을 탭합니다. GitHub 계정이 없다면 **복사 또는 공유**를 탭하고 X에서 [@yousef_dev921](https://x.com/yousef_dev921)에게 텍스트를 보내 주세요.

서로 다른 두 사람이 보낸 문제없는 보고서 두 개가 모이면, 해당 버전이 한 종류의 프로세서에 대해 확인됩니다.

[CVE 수정 또는 추가](https://github.com/Yousef-Dev921/Hisn/issues/new?template=claim.yml) · [문제 신고](https://github.com/Yousef-Dev921/Hisn/issues/new?template=problem.yml) · [수정 추가하기](../ADDING_A_FIX.md)

## 네 가지 수준

| | 1 균형 | 2 강화 | 3 강력 | 4 최대 |
|---|---|---|---|---|
| **체감되는 변화** | 일반 사이트에서는 없음 | 드물게 쓰는 웹 기능 중지, 속도 저하 없음 | 웹 앱이 약 3분의 1 느려짐 | 웹 사이트가 더 단순하게 보임 |
| **차단됨** | <!--16.5:1:blocked-->41<!----> | <!--16.5:2:blocked-->66<!----> | <!--16.5:3:blocked-->79<!----> | <!--16.5:4:blocked-->83<!----> |
| **수정됨** | <!--16.5:1:repaired-->6<!----> | <!--16.5:2:repaired-->5<!----> | <!--16.5:3:repaired-->5<!----> | <!--16.5:4:repaired-->5<!----> |
| **공격 어려워짐** | <!--16.5:1:reduced-->10<!----> | <!--16.5:2:reduced-->63<!----> | <!--16.5:3:reduced-->100<!----> | <!--16.5:4:reduced-->144<!----> |
| 실제 공격에 사용됨: 차단됨 + 수정됨 + 공격 어려워짐 | <!--16.5:1:xblocked-->8<!----> + <!--16.5:1:xrepaired-->4<!----> + <!--16.5:1:xreduced-->4<!----> | <!--16.5:2:xblocked-->8<!----> + <!--16.5:2:xrepaired-->4<!----> + <!--16.5:2:xreduced-->6<!----> | <!--16.5:3:xblocked-->9<!----> + <!--16.5:3:xrepaired-->4<!----> + <!--16.5:3:xreduced-->8<!----> | <!--16.5:4:xblocked-->10<!----> + <!--16.5:4:xrepaired-->4<!----> + <!--16.5:4:xreduced-->8<!----> |
| 테스트한 웹 기능 24개 중 작동하는 수 | 24 | 22 | 21 | 16 |
| Speedometer 3.0(Hisn 없이: 15.4)¹ | 15.4 | 수준 1과 같음² | 10.5 | 8.8 |

숫자는 iOS 16.5 기준입니다. 이 버전에서 수정되지 않은 알려진 CVE는 <!--16.5:open-->1639<!---->개이며, 그중 <!--16.5:xopen-->37<!---->개는 실제 공격에 사용되었습니다. **차단됨**: 공격이 취약점에 도달할 수 없습니다. **수정됨**: 앱, 웹 페이지, Hisn이 닿을 수 있는 시스템 서비스에서 오류 자체를 바로잡습니다. 나머지 서비스에는 오류가 남습니다. **공격 어려워짐**: 공격에 필요한 것이 일부 사라지지만, 다른 방법을 찾을 수도 있습니다. **[모든 수준의 모든 CVE와 그 판단 근거](../COVERAGE.md)**

다음 취약점은 실제 공격에 사용되었습니다. Hisn은 이 취약점이 있는 대부분의 iOS 버전에서 이를 차단하거나 수정합니다. 사용 중인 버전과 관련된 항목은 설정의 **취약점 보고서**에서 볼 수 있습니다.

| 실제 공격에 사용됨 | CVE |
|---|---|
| **차단됨** 수준 1부터 | <!--used:1:blocked-->CVE-2022-42856, CVE-2023-23529, CVE-2023-32439, CVE-2023-37450, CVE-2023-41993, CVE-2023-42917, CVE-2024-23222, CVE-2024-44308, CVE-2025-43529, CVE-2026-125350<!----> |
| **차단됨** 수준 3부터 | <!--used:3:blocked-->CVE-2022-48503, CVE-2023-32435, CVE-2023-43010<!----> |
| **차단됨** 수준 4 | <!--used:4:blocked-->CVE-2022-2294, CVE-2023-5217<!----> |
| **수정됨** 모든 수준 | <!--used:1:repaired-->CVE-2022-22620, CVE-2023-32373, CVE-2025-24200, CVE-2025-43200, CVE-2026-86950, CVE-2026-111497<!----> |

<details><summary>수준별 내용</summary>

| 수준 | 추가되는 항목 | 잃는 것 |
|---|---|---|
| **1 균형** | iOS 자체의 취약점 수정: 서버 인증서, 압축된 웹 데이터, 글자 그리기, 웹 애니메이션, 백업, iMessage 다시 보내기, 잠긴 휴대전화의 USB. Safari, Mail, 메시지 앱은 일반적인 사진 포맷만 허용합니다(iOS 17.1까지). WebP, TIFF, DNG 사진은 iOS가 열기 전에 검사합니다. 웹 페이지는 하드웨어에 직접 접근할 수 없고 JavaScript의 최적화 컴파일러도 쓸 수 없습니다 | 웹 페이지의 무거운 계산이 2~10배 느려집니다. 웹 페이지 안에 그림으로 표시되는 PDF 파일, iMessage의 지갑 패스 자동 미리보기, XSLT가 작동하지 않습니다 |
| **2 강화** | WebGL과 WebGPU, Web Audio, 드물게 쓰는 웹 기능, 3D 모델 미리보기, 컴퓨터에서 백업 복원하기를 중지, AirDrop이 파일마다 물음 | 일부 3D 게임과 지도, 웹 사이트의 오디오 도구와 폴더 업로드, 일부 브라우저 통화의 종단간 암호화. 컴퓨터에서 복원하기는 허용하기 전까지 할 수 없으며, 백업하기는 계속 가능합니다. 내 기기에서 보낸 AirDrop 파일에 탭 한 번 |
| **3 강력** | JavaScript 컴파일러를 완전히 끄고 WebAssembly도 끔 | 무거운 계산이 4~50배 느려지고 일부 웹 앱이 작동하지 않습니다 |
| **4 최대** | 웹 페이지에 Apple의 차단 모드를 적용하고(iOS 16 이상) WebRTC를 끔. 휴대전화가 잠긴 동안 Siri, 오늘 보기, 검색을 끔 | 브라우저 통화, 웹 서체, 오프라인 저장 공간, 파일을 읽는 업로드. 일부 최신 사이트는 계속 불완전하게 표시됩니다. 일부 계산은 최대 100배 느려집니다 |

</details>

¹ 웹 구성요소로 만든 부분을 제외한 값입니다. 이 부분은 Apple의 차단 모드에서 작동하지 않습니다. ² 수준 2에서는 측정하지 않았습니다. 수준 1과 같은 컴파일러를 사용하기 때문입니다.

**맞춤 설정**은 브라우저에서 통화를 하는지와 같은 간단한 질문을 최대 10개까지 묻고, 답변에 맞춰 설정을 선택합니다. 모든 보호 기능은 **고급**에 개별 스위치도 있습니다.

## 설치

1. [Releases](https://github.com/Yousef-Dev921/Hisn/releases) 페이지에서 `.deb` 파일을 다운로드하여 Sileo 또는 Zebra에서 열거나, root로 `dpkg -i`를 실행합니다.
2. 탈옥 앱에서 **Userspace 재시작**을 한 번 탭하면 시스템 서비스에도 수정이 적용됩니다.
3. **설정 → Hisn**을 열고 질문에 답합니다. 건너뛰어도 됩니다.

화면은 휴대전화의 언어로 표시됩니다(16개 언어). 설정을 변경하면 백그라운드에서 일시 정지된 앱을 종료하는 버튼이 표시됩니다. 종료된 앱은 다시 열면 새 설정으로 시작됩니다. 사용 중인 앱은 건드리지 않습니다. 다만 일시 정지된 앱에서 저장하거나 보내지 않은 텍스트는 사라질 수 있습니다.

사이트나 앱이 이상하게 작동하면 먼저 더 낮은 수준을 선택하십시오. `hisnctl disable`은 그 이후에 여는 모든 앱에서 Hisn을 끕니다. Hisn 자체가 시작 중에 세 번 충돌하면 스스로 꺼지며, 설정에서 이를 알려 줍니다.

## 할 수 없는 것

- 커널, 드라이버, 대부분의 시스템 서비스에 있는 취약점 수정. [Dopamine과 TrollStore가 직접 이용하는 취약점](../DESIGN.md#flaws-that-the-jailbreak-and-trollstore-use-themselves)도 여기에 포함됩니다.
- 이미 휴대전화를 장악한 공격자 차단.
- Apple의 UIWebView를 아직 사용하는 소수의 오래된 앱 안의 웹 페이지와, 앱이 자체적으로 포함한 사진 디코더 보호. 안전 모드에서는, 그리고 재시동한 뒤 탈옥을 다시 활성화할 때까지는 어떤 것도 보호하지 못합니다.
- iOS가 iMessage를 읽는 격리된 프로세스인 BlastDoor 안에서의 작동.
- 휴대전화가 깨끗하다는 증명. 안전 점검은 알려진 스파이웨어의 공개된 흔적만 찾습니다.

한계의 예: iOS 16.2~16.5.1에서 스파이웨어 키트 Coruna는 CVE-2023-43000을 통해 들어왔습니다. Hisn은 수준 3부터 이를 어렵게 만들지만 차단하지는 못합니다.

테스트에는 실제 익스플로잇을 사용하지 않았습니다. ‘차단됨’은 결함이 있는 코드가 들어 있는 기능이 없어졌거나 유해한 데이터가 거부되었다는 뜻이고, ‘수정됨’은 바로잡은 코드가 제자리에 있었다는 뜻입니다. ‘수정 없음’은 취약하다고 입증되었다는 뜻이 아닙니다. Apple은 취약점이 언제 생겼는지 밝히지 않기 때문입니다. [무엇을 어떻게 테스트했는지](../TESTING.md)

<details><summary><b>명령줄</b></summary>

```
hisnctl status            설정과 설치된 구성요소 표시
hisnctl level 1|2|3|4     수준 선택
hisnctl verify            열린 앱에서 Hisn이 실제로 작동하는지 확인
hisnctl restart           아직 이전 설정을 쓰는 일시 정지된 앱 종료(다시 열면 시작됨)
hisnctl report            이 iOS 버전에서 작동하는 기능을 보낼 수 있는 텍스트로 표시
hisnctl audit             사용 중인 iOS 버전에서 수정되지 않은 알려진 CVE
hisnctl scan              알려진 공격의 흔적 검색(아무것도 변경하지 않음)
hisnctl check FILE        WebP, TIFF, DNG 사진이나 서체를 열기 전에 검사
hisnctl harden --check    위험한 파일 권한과 SSH 설정 확인
hisnctl disable | enable  모든 기능 끄기 또는 켜기
```

`status`, `audit`, `check`는 root 없이 작동하고, 다른 명령에는 root(`sudo`)가 필요합니다. `--json`을 사용하면 대부분의 명령이 기계가 읽을 수 있는 형식으로 출력합니다.

</details>

## 빌드 및 참여

Xcode가 설치된 Mac, `~/theos`에 설치한 [Theos](https://theos.dev), `brew install ldid xz`, 그리고 `~/theos/sdks`에 넣은 [theos/sdks](https://github.com/theos/sdks)의 `iPhoneOS16.5.sdk`가 필요합니다. 그런 다음 `make package FINALPACKAGE=1`을 실행합니다. `make test`는 Xcode만 있으면 되며, Mac에서 할 수 있는 모든 테스트를 실행합니다.

[기여하기](../../CONTRIBUTING.md) · [수정 추가하기](../ADDING_A_FIX.md) · [보안 문제 신고](../../SECURITY.md) · [Hisn의 작동 방식과 그 이유](../DESIGN.md) · [CVE 데이터베이스](../../db/README.md) · [변경 내역](../../CHANGELOG.md)

MIT 라이선스이며, `fixes/brotli`에 있는 Google의 brotli 디코더도 같습니다. 데이터: Apple 보안 권고, WebKit 커밋, CISA의 악용된 취약점 목록, Coruna와 DarkSword에 관한 Google 보고서.

<p align="center">개발자: <a href="https://x.com/yousef_dev921">@yousef_dev921</a></p>
<p align="center"><sub>사우디아라비아에서 ❤️을 담아 만듦</sub></p>
