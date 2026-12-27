<p align="center"><img src="../images/icon.png" width="104" alt=""></p>
<h1 align="center">Hisn · حصن</h1>
<p align="center"><b>rootless 탈옥용 보안 트윅:<br>알려진 iOS 취약점에 대한 패치 및 완화 조치.</b><br>iPhone 및 iPad · iOS 15.0~18.7.1, 26.0~26.0.1</p>
<p align="center"><a href="#설치"><b>설치하기</b></a> · <a href="#기능">기능</a> · <a href="#보호-수준">보호 수준</a> · <a href="#한계">한계</a> · <a href="../COVERAGE.md">CVE 목록</a> · <a href="#문서">문서</a></p>
<p align="center"><sub><a href="../../README.md">English</a> · <a href="README.ar.md">العربية</a> · <a href="README.zh-Hans.md">简体中文</a> · <a href="README.zh-Hant.md">繁體中文</a> · <a href="README.es.md">Español</a> · <a href="README.fr.md">Français</a> · <a href="README.de.md">Deutsch</a> · <a href="README.it.md">Italiano</a> · <a href="README.pt-BR.md">Português (Brasil)</a> · <a href="README.ru.md">Русский</a> · <a href="README.tr.md">Türkçe</a> · <a href="README.hi.md">हिन्दी</a> · <a href="README.id.md">Bahasa Indonesia</a> · <a href="README.vi.md">Tiếng Việt</a> · <a href="README.ja.md">日本語</a> · <b>한국어</b></sub></p>

<p align="center">
<picture><source media="(prefers-color-scheme: dark)" srcset="../images/home-dark.png"><img src="../images/home.png" width="23.5%" alt="설정의 Hisn, 보호가 활성화된 상태"></picture>
<picture><source media="(prefers-color-scheme: dark)" srcset="../images/setup-dark.png"><img src="../images/setup.png" width="23.5%" alt="웹사이트의 3D 게임에 관한 빠른 설정 질문"></picture>
<picture><source media="(prefers-color-scheme: dark)" srcset="../images/levels-dark.png"><img src="../images/levels.png" width="23.5%" alt="네 가지 보호 수준과 CVE 개수"></picture>
<picture><source media="(prefers-color-scheme: dark)" srcset="../images/report-dark.png"><img src="../images/report.png" width="23.5%" alt="실제 공격에 악용된 CVE가 표시된 취약점 보고서"></picture>
</p>
<p align="center"><sub>상태 · 빠른 설정 · 보호 수준 · 취약점 보고서</sub></p>

탈옥한 기기는 보통 이전 iOS 버전에 머물러 있어, Apple이 이후에 수정한 취약점이 그대로 남습니다. Hisn은 신뢰할 수 없는 데이터를 처리하는 iOS 영역인 WebKit, 이미지 디코딩, iMessage, TLS, AirDrop, 백업을 보호합니다.

지원하는 iOS 버전과 보호 수준 전체에서 Hisn이 대응하는 CVE 수:

<div align="center">

| 대응하는 CVE | 차단 또는 패치 | 대응하며 실제 악용된 CVE |
|:---:|:---:|:---:|
| **<!--covered-->190<!---->** | **<!--stopped-->150<!---->** | **<!--xcovered-->29<!---->** |

</div>

대응하는 CVE 중 차단하거나 패치하지 않는 것은 완화합니다.

Where Hisn only turns a feature or a compiler off and nothing shows that this affects a CVE, that is general hardening: it is not counted as covered.

> [!IMPORTANT]
> Hisn은 iOS 업데이트를 대신하지 않습니다. 커널 취약점과 대부분의 시스템 서비스 버그는 트윅으로 수정할 수 없습니다.

## 기능

네 가지 보호 수준: 일반적인 사용에서 눈에 띄는 변화가 없는 수준부터 웹 페이지에 Apple의 차단 모드를 적용하는 수준까지 있습니다. 모든 보호 기능에는 개별 스위치도 있습니다.

| 분야 | Hisn이 하는 일 |
|---|---|
| **WebKit 강화** | 최적화 JIT 컴파일러는 모든 수준에서, JIT는 수준 3부터 완전히 꺼집니다. WebGL, Web Audio, WebRTC, XSLT 등의 기능은 수준에 따라 꺼집니다 |
| **패치** | TLS 인증서(CVE-2026-114015), Brotli(CVE-2026-111497), 서체 렌더링(CVE-2026-86950), iMessage(CVE-2025-43200) 등 Apple 라이브러리의 취약점에 대한 메모리 패치. Of these, only the TLS one counts as patched; the others count as mitigated, and the iMessage one rests on an outside analysis of Apple's fix. |
| **이미지** | 웹 페이지, Mail, 메시지, WhatsApp, Telegram, Signal에서는 iOS가 디코딩하기 전에 WebP, TIFF, DNG 파일을 검사합니다. iOS 17.1까지는 이곳에서 일반적인 이미지 포맷만 열립니다 |
| **취약점 보고서** | 사용 중인 iOS 버전에서 수정되지 않은 각 CVE의 상태를 보여 주는 보고서. Apple 보안 권고에 실린 CVE <!--total-->2205<!---->개(대부분 2021년 이후)의 데이터베이스를 사용합니다 |
| **보안 검사** | 익스플로잇 키트 Coruna와 익스플로잇 체인 DarkSword의 공개된 흔적, 기본 암호, SSH 설정, 파일 권한 검사 |

- 상시 실행되는 데몬이 없으며 iOS 시스템 파일을 변경하지 않습니다.
- 탈옥 환경 파일의 소유자와 권한은 `sudo hisnctl harden --fix`를 실행할 때만 바뀝니다(`--undo`로 복원).
- 일부 보호 기능은 Apple의 자체 iOS 설정을 전환하며, Hisn을 제거하면 원래대로 돌아갑니다.
- 수준 1의 Speedometer 3.0 점수는 Hisn이 없는 기기와 같습니다.
- 16개 언어로 제공되는 설정 화면과 명령줄용 `hisnctl`.

## 지원 버전

| iOS | 프로세서 |
|---|---|
| 15.0~17.3.1 | 모두 |
| 17.4~18.7.1 | A13까지 |
| 26.0~26.0.1 | A12 및 A13 |

Dopamine 3이 지원하는 버전입니다. iOS 16.5와 Dopamine 3.0.13이 설치된 iPhone 14에서 테스트했으며, palera1n(rootless)이나 RootHide 같은 다른 탈옥에서는 테스트하지 않았습니다. 다른 버전에 대한 지원은 Apple이 공개한 WebKit 소스와 SDK를 바탕으로 합니다. [버전별로 작동할 것으로 예상되는 기능](../VERSIONS.md)을 참고하십시오.

## 설치

Hisn에는 ElleKit과 PreferenceLoader를 갖춘 rootless 탈옥이 필요합니다.

1. [최신 릴리스](https://github.com/Yousef-Dev921/Hisn/releases/latest)에서 `.deb` 파일을 다운로드하여 Sileo 또는 Zebra로 설치하거나, root로 `dpkg -i`를 실행합니다.
2. 탈옥 앱에서 **Userspace 재시작**을 탭하면 실행 중인 시스템 서비스도 패치됩니다.
3. **설정 → Hisn**을 열고 수준을 선택하거나, 최대 10개의 질문으로 설정을 선택해 주는 **빠른 설정**을 사용합니다.

설정을 변경한 후에는 열려 있는 앱을 다시 열어야 합니다. 백그라운드에서 일시 정지된 앱은 Hisn이 대신 종료할 수 있습니다.

### 문제 해결

- 사이트나 앱이 작동하지 않으면 더 낮은 수준을 선택하거나 **고급**에서 보호 기능을 하나씩 끄십시오.
- `sudo hisnctl disable`은 Hisn을 끕니다. 이미 열려 있는 앱에서는 다시 열 때까지 Hisn이 계속 작동합니다.
- Hisn의 시작 과정 때문에 24시간 안에 충돌이 세 번 발생하면 Hisn이 스스로 꺼집니다.
- WhatsApp, Telegram, Signal을 제외한 App Store 앱과 사이드로드한 앱의 충돌은 세지 않습니다. 앱이 보호를 끌 수 없게 하기 위해서입니다. 이런 앱이 열리지 않게 되면 **설정 → Hisn**에서 **보호**를 끄거나 `sudo hisnctl disable`을 실행하십시오.

### 제거

Sileo 또는 Zebra에서 Hisn을 제거한 다음 Userspace를 재시작합니다. 제거하면 Hisn이 변경한 iOS 설정도 원래대로 돌아갑니다. `hisnctl harden --fix`를 실행한 적이 있고 이전 파일 권한을 되돌리려면, Hisn을 제거하기 전에 `sudo hisnctl harden --undo`를 실행하십시오.

> [!WARNING]
> 탈옥을 제거하기 전에 Hisn을 제거하십시오. 그렇지 않으면 수준 4에서는 웹 페이지용 차단 모드가 켜진 채로, 잠금 화면의 Siri, 오늘 보기, 검색이 꺼진 채로 남고, 수준 2부터는 AirDrop이 계속 파일마다 묻습니다.

## 보호 수준

| | 1 균형 | 2 강화 | 3 강력 | 4 최대 |
|---|---|---|---|---|
| 눈에 띄는 변화 | 일반 사이트에서는 없음 | 웹 사이트의 3D 및 오디오 도구 꺼짐, AirDrop이 항상 물음, 컴퓨터에서 복원 불가 | 웹 앱이 약 30% 느려짐 | 웹 사이트가 더 단순하게 보임 |
| 차단된 CVE | <!--16.5:1:blocked-->42<!----> | <!--16.5:2:blocked-->65<!----> | <!--16.5:3:blocked-->77<!----> | <!--16.5:4:blocked-->81<!----> |
| 패치된 CVE | <!--16.5:1:repaired-->1<!----> | <!--16.5:2:repaired-->1<!----> | <!--16.5:3:repaired-->1<!----> | <!--16.5:4:repaired-->1<!----> |
| 완화된 CVE | <!--16.5:1:reduced-->14<!----> | <!--16.5:2:reduced-->20<!----> | <!--16.5:3:reduced-->22<!----> | <!--16.5:4:reduced-->35<!----> |
| 실제 공격에 악용됨: 차단됨 + 패치됨 + 완화됨 | <!--16.5:1:xblocked-->8<!----> + <!--16.5:1:xrepaired-->0<!----> + <!--16.5:1:xreduced-->8<!----> | <!--16.5:2:xblocked-->8<!----> + <!--16.5:2:xrepaired-->0<!----> + <!--16.5:2:xreduced-->9<!----> | <!--16.5:3:xblocked-->8<!----> + <!--16.5:3:xrepaired-->0<!----> + <!--16.5:3:xreduced-->11<!----> | <!--16.5:4:xblocked-->9<!----> + <!--16.5:4:xrepaired-->0<!----> + <!--16.5:4:xreduced-->12<!----> |
| CVEs with general hardening only (not counted) | <!--16.5:1:general-->0<!----> | <!--16.5:2:general-->36<!----> | <!--16.5:3:general-->71<!----> | <!--16.5:4:general-->88<!----> |
| 테스트한 웹 기능 24개 중 작동하는 수 | 24 | 22 | 21 | 16 |
| Speedometer 3.0(Hisn 없이 15.4)¹ | 15.4 | 수준 1과 같은 JIT | 10.5 | 8.8 |

개수는 iOS 16.5 기준입니다. 이 버전에는 알려진 CVE <!--16.5:open-->1641<!---->개에 대한 Apple의 수정이 없으며, 그중 <!--16.5:xopen-->37<!---->개는 실제 공격에 악용되었습니다.

¹ 웹 컴포넌트를 사용하는 하위 테스트를 제외한 값입니다. 이 테스트는 차단 모드에서 실행되지 않습니다.

<details><summary><b>수준별로 달라지는 점</b></summary>

| 수준 | 보호 | 단점 |
|---|---|---|
| 1 균형 | 모든 패치. 최적화 JIT 컴파일러 꺼짐. 일반적인 이미지 포맷만 허용(iOS 17.1까지), WebP, TIFF, DNG 검사. 웹 페이지의 IOKit 접근 불가(iOS 16 이상). XSLT 없음 | 웹 페이지의 무거운 계산이 2~10배 느려집니다. 웹 페이지에서 PDF 파일이 이미지로 표시되지 않고(iOS 16 이상), iMessage에서 지갑 패스, 시계 페이스, 주문의 미리보기가 자동으로 표시되지 않습니다. 일부 오래된 XML 페이지의 스타일이 사라집니다(XSLT) |
| 2 강화 | WebGL, WebGPU, Web Audio, 드물게 쓰는 웹 기능 꺼짐. 3D 모델(USDZ, Reality) 미리보기 없음. 컴퓨터에서 백업 복원 불가. AirDrop이 파일마다 수락 여부를 물음 | 웹 사이트의 일부 3D 게임, 지도, 오디오 도구, 폴더 업로드가 작동하지 않고, 일부 브라우저 통화에 종단간 암호화가 적용되지 않습니다. 복원하려면 먼저 허용해야 하며, 백업은 계속 할 수 있습니다 |
| 3 강력 | JIT 및 WebAssembly 꺼짐 | 무거운 계산이 4~50배 느려지고, 일부 웹 앱이 작동하지 않습니다 |
| 4 최대 | 웹 페이지에 Apple의 차단 모드 적용(iOS 16 이상). WebRTC 꺼짐. 기기가 잠긴 동안 Siri, 오늘 보기, 검색 사용 불가 | 브라우저 통화, 대부분의 웹 서체(SVG 이미지 안의 서체는 로드됨), 오프라인 저장 공간을 사용할 수 없고, 일부 파일 업로드가 작동하지 않습니다. 수식은 일반 텍스트로 표시되고, 흔하지 않은 비디오 및 이미지 포맷은 로드되지 않습니다. 일부 최신 사이트가 불완전하게 보입니다. 일부 계산은 최대 100배 느려집니다 |

</details>

### 상태의 의미

| 상태 | 의미 |
|---|---|
| 차단됨 | Hisn이 대응하는 공격 경로로는 취약한 코드에 도달할 수 없거나, 형식이 잘못된 데이터가 도달하기 전에 거부됩니다 |
| 패치됨 | Hisn이 앱, 웹 페이지, 대부분의 시스템 서비스의 메모리에서 버그를 바로잡습니다. 트윅을 로드하지 않는 서비스는 여전히 취약합니다 |
| Mitigated | Harder to attack, not fixed. Hisn closes one way to the bug, or removes something that an attack on it needs, and something known about this CVE shows that this matters. An attack may still work |
| General hardening | Hisn has turned off a feature or a compiler, but nothing shows that this makes any difference for this bug. It is not counted as mitigated or covered: treat the CVE as open |

구성요소를 끄면 그 안에 있는 아직 공개되지 않은 버그로부터도 보호될 수 있습니다. [CVE 목록](../COVERAGE.md)에는 Hisn이 대응하거나 탐지할 수 있는 모든 CVE의 수준별 상태와 근거, 그리고 iOS 16.5에서 대응하지 않는, 실제 공격에 악용된 CVE가 정리되어 있습니다. `hisnctl audit --all`은 사용 중인 iOS 버전에서 수정되지 않은 모든 CVE를 보여 줍니다.

<details><summary><b>Hisn이 차단하거나 패치하는, 실제 공격에 악용된 CVE</b></summary>

지원하는 버전 기준입니다. 사용 중인 버전에 영향을 주는 항목은 설정의 **취약점 보고서**에 표시됩니다.

| 상태 | CVE |
|---|---|
| 수준 1부터 차단됨 | <!--used:1:blocked-->CVE-2022-42856, CVE-2023-23529, CVE-2023-32439, CVE-2023-37450, CVE-2023-41993, CVE-2023-42917, CVE-2024-23222, CVE-2024-44308, CVE-2025-43529, CVE-2026-125350<!----> |
| 수준 3부터 차단됨 | <!--used:3:blocked-->CVE-2022-48503, CVE-2023-32435<!----> |
| 수준 4에서 차단됨 | <!--used:4:blocked-->CVE-2022-2294, CVE-2023-5217<!----> |
| 모든 수준에서 패치됨 | <!--used:1:repaired-->CVE-2022-22620, CVE-2023-32373<!----> |

</details>

## 한계

- 커널, 드라이버, 대부분의 시스템 서비스에 있는 취약점은 수정되지 않습니다. [Dopamine과 TrollStore가 사용하는 취약점](../DESIGN.md#vulnerabilities-used-by-dopamine-and-trollstore)도 여기에 포함됩니다.
- 이미 앱 샌드박스 밖에서 코드를 실행하고 있거나 root 또는 커널 접근 권한을 가진 공격자는 Hisn을 끌 수 있습니다.
- 안전 모드에서는, 그리고 재시동한 뒤 다시 탈옥할 때까지는 보호되지 않습니다.
- iMessage를 해석하는 샌드박스 프로세스인 BlastDoor는 트윅을 로드하지 않으므로, Hisn이 그 안에서 실행되지 않습니다.
- WebKit's GPU process, which likely draws the text of web pages, does not load tweaks. The font patch (CVE-2026-86950) does not reach it.
- In apps, the Brotli patch (CVE-2026-111497) replaces only streamed decompression; the one-call function keeps Apple's decoder.
- 이미지 검사는 WhatsApp, Telegram, Signal의 알림 및 공유 확장 프로그램 같은 앱 확장 프로그램에서는 실행되지 않습니다.
- 아직 UIWebView를 사용하거나 자체 이미지 디코더를 포함한 앱에서는 해당 부분에 대응하지 않습니다.
- AirDrop: Hisn은 인증서 버그(CVE-2026-114015)를 패치하지만, 알 수 없는 발신자도 사용할 수 있는 두 번째 방법(2026년 12월 기준 Apple의 수정 없음)에는 대응하지 않으며, AirDrop 키를 이미 도난당한 경우에는 도움이 되지 않습니다. 사용하지 않을 때는 AirDrop을 ‘수신 끔’으로 설정하십시오([자세한 내용](../DESIGN.md#airdrop)).
- CVE-2023-43000, used by Coruna on iOS 16.2 to 16.5.1, is not covered: from level 3 there is only general hardening, which is not counted.
- 검사는 공개된 흔적만 찾습니다. 발견된 항목이 없더라도 기기가 한 번도 침해되지 않았다는 증거는 아닙니다.

Hisn은 일반 파일과 형식이 잘못된 파일로 테스트했으며, 실제 익스플로잇으로는 테스트하지 않았습니다. 사용 중인 iOS 버전에 Apple의 수정이 없으면 해당 CVE는 수정되지 않은 것으로 계산합니다. Apple은 버그가 언제 생겼는지 공개하지 않습니다. [Hisn의 테스트 방법](../TESTING.md)을 참고하십시오.

## 호환성 보고서

Hisn은 버전마다 달라지는 iOS 비공개 함수를 사용하므로 다른 기기에서 보낸 보고서를 환영합니다. 특히 iPad, A8~A11 기기, iOS 15.0~15.3, 17, 18, 26의 보고서가 필요합니다([가장 필요한 보고서](../VERSIONS.md#most-wanted-reports)).

1. Safari에서 웹 사이트를 열고 메시지 앱도 연 다음, **설정 → Hisn → Hisn 개선 돕기**로 이동합니다.
2. 텍스트를 확인합니다. 기기 모델과 프로세서, iOS 및 탈옥 버전, Hisn 설정, 사용 중인 기기에서 작동하는 기능이 포함되지만 앱 이름, 계정, 파일은 포함되지 않습니다. 자동으로 전송되는 것은 없습니다.
3. **GitHub에서 계속**을 탭합니다. GitHub 계정이 없다면 **복사 또는 공유**를 탭하고 X에서 [@yousef_dev921](https://x.com/yousef_dev921)에게 텍스트를 보내십시오.

양식: [호환성 보고서](https://github.com/Yousef-Dev921/Hisn/issues/new?template=version.yml) · [CVE 정정 또는 추가](https://github.com/Yousef-Dev921/Hisn/issues/new?template=claim.yml) · [문제 보고](https://github.com/Yousef-Dev921/Hisn/issues/new?template=problem.yml)

## 명령줄

| 명령 | 하는 일 |
|---|---|
| `hisnctl status` | 설정 및 설치된 구성요소 |
| `hisnctl level 1\|2\|3\|4` | 보호 수준 설정 |
| `hisnctl verify` | 실행 중인 앱에서 Hisn이 작동하는지 확인 |
| `hisnctl restart` | 아직 이전 설정을 사용하는 일시 정지된 앱 종료 |
| `hisnctl report` | 이 기기의 호환성 보고서 |
| `hisnctl audit` | 이 iOS 버전에서 수정되지 않은 알려진 CVE |
| `hisnctl scan` | 알려진 익스플로잇 체인의 흔적 검색(읽기 전용) |
| `hisnctl check FILE` | WebP, TIFF, DNG 이미지 또는 서체 검사 |
| `hisnctl harden --check` | 안전하지 않은 파일 권한, 기본 암호, 위험한 SSH 설정, 디버그 서버 찾기 |
| `hisnctl harden --fix` | 탈옥 환경 파일의 소유자와 권한 변경 |
| `hisnctl harden --undo` | 이전 소유자와 권한 복원 |
| `hisnctl disable \| enable` | Hisn 끄기 또는 켜기 |

`status`, `audit`, `check`는 root 없이 작동하고, 다른 명령에는 `sudo`가 필요합니다. 대부분의 명령은 `--json`을 지원합니다.

## 빌드

Xcode가 설치된 Mac, `~/theos`에 설치한 [Theos](https://theos.dev), `~/theos/sdks`에 넣은 [theos/sdks](https://github.com/theos/sdks)의 `iPhoneOS16.5.sdk`, 그리고 `brew install ldid xz`가 필요합니다.

```sh
make package FINALPACKAGE=1
make test
```

## 문서

| 페이지 | 내용 |
|---|---|
| [CVE 목록](../COVERAGE.md) | Hisn이 대응하거나 탐지할 수 있는 모든 CVE와 수준별 상태 및 근거 |
| [지원 버전](../VERSIONS.md) | iOS 버전별로 작동할 것으로 예상되는 기능과 필요한 보고서 |
| [설계](../DESIGN.md) | Hisn의 작동 방식 |
| [테스트](../TESTING.md) | 무엇을 어떻게 테스트했는지, 테스트하지 않은 것은 무엇인지 |
| [CVE 데이터베이스](../../db/README.md) | 데이터 출처와 상태별 규칙 |
| [패치 추가하기](../ADDING_A_FIX.md) | 패치나 보호 기능을 추가하는 방법 |
| [기여하기](../../CONTRIBUTING.md) | 돕고, 빌드하고, 테스트하는 방법 |
| [보안 정책](../../SECURITY.md) | Hisn의 취약점을 비공개로 신고하는 방법 |
| [변경 내역](../../CHANGELOG.md) | 버전별 변경 사항 |
| [라이선스](../../LICENSE) | MIT |

## 크레딧

CVE 데이터는 Apple 보안 권고, WebKit 커밋, CISA KEV 목록, Google Threat Intelligence와 Kaspersky의 보고서에서 가져왔습니다. 여러 패치는 [Calif](https://calif.io/research/airdrop)(AirDrop 및 서체 렌더링), BoringSSLCertFix와 cve-2026-114015-fix의 제작자(TLS 인증서), Quarkslab(CVE-2025-24200), jaybird1291(CVE-2025-43200)의 공개 연구를 바탕으로 합니다. 종료 로그 검사는 Kaspersky의 iShutdown 방식을 따릅니다. `fixes/brotli`의 Brotli 디코더는 Google이 만들었습니다. Hisn과 이 디코더는 [MIT 라이선스](../../LICENSE)로 배포됩니다.

<p align="center">개발자: <a href="https://x.com/yousef_dev921">@yousef_dev921</a></p>
<p align="center"><sub>사우디아라비아에서 ❤️을 담아 만듦</sub></p>
