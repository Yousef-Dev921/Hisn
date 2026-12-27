<p align="center"><img src="../images/icon.png" width="104" alt=""></p>
<h1 align="center">Hisn · حصن</h1>
<p align="center"><b>rootless 탈옥 환경에서 알려진 iOS 취약점에 대한 패치 및 완화 조치.</b><br>iPhone 및 iPad · iOS 15.0~18.7.1, 26.0~26.0.1</p>
<p align="center"><a href="../../README.md">English</a> · <a href="README.ar.md">العربية</a> · <a href="README.zh-Hans.md">简体中文</a> · <a href="README.zh-Hant.md">繁體中文</a> · <a href="README.es.md">Español</a> · <a href="README.fr.md">Français</a> · <a href="README.de.md">Deutsch</a> · <a href="README.it.md">Italiano</a> · <a href="README.pt-BR.md">Português</a> · <a href="README.ru.md">Русский</a> · <a href="README.tr.md">Türkçe</a> · <a href="README.hi.md">हिन्दी</a> · <a href="README.id.md">Indonesia</a> · <a href="README.vi.md">Tiếng Việt</a> · <a href="README.ja.md">日本語</a> · <b>한국어</b></p>

<p align="center">
<picture><source media="(prefers-color-scheme: dark)" srcset="../images/home-dark.png"><img src="../images/home.png" width="200" alt="설정의 Hisn"></picture>
<picture><source media="(prefers-color-scheme: dark)" srcset="../images/setup-dark.png"><img src="../images/setup.png" width="200" alt="빠른 설정"></picture>
<picture><source media="(prefers-color-scheme: dark)" srcset="../images/levels-dark.png"><img src="../images/levels.png" width="200" alt="보호 수준"></picture>
<picture><source media="(prefers-color-scheme: dark)" srcset="../images/report-dark.png"><img src="../images/report.png" width="200" alt="취약점 보고서"></picture>
</p>

탈옥한 기기는 보통 이전 iOS 버전에 머물러 있어, Apple이 이후에 수정한 취약점이 그대로 남습니다. Hisn은 지원하는 버전 전체에서 이러한 CVE 중 <!--covered-->354<!---->개에 대응합니다. <!--stopped-->159<!---->개는 차단하거나 패치하고, 나머지는 완화합니다. <!--covered-->354<!---->개 중 <!--xcovered-->34<!---->개는 실제 공격에 악용되었습니다. Hisn은 신뢰할 수 없는 데이터를 처리하는 iOS 영역인 WebKit, 이미지 디코딩, iMessage, TLS, AirDrop, 백업을 보호합니다.

> Hisn은 iOS 업데이트를 대신하지 않습니다. 커널 취약점과 대부분의 시스템 서비스 버그는 탈옥 환경에서 수정할 수 없습니다.

## 기능

- 네 가지 보호 수준: 눈에 띄는 변화가 없는 수준부터 웹 페이지에 Apple의 차단 모드를 적용하는 수준까지 있습니다. 모든 보호 기능에는 개별 스위치도 있습니다.
- WebKit 강화: 최적화 JIT 컴파일러는 모든 수준에서, JIT는 수준 3부터 완전히 꺼집니다. WebGL, Web Audio, WebRTC, XSLT 등의 기능은 수준에 따라 꺼집니다.
- TLS 인증서(CVE-2026-114015), Brotli(CVE-2026-111497), 서체 렌더링(CVE-2026-86950), iMessage(CVE-2025-43200) 등 Apple 라이브러리의 취약점에 대한 메모리 패치.
- Safari, Mail, 메신저 앱은 일반적인 이미지 포맷만 열며, WebP, TIFF, DNG 파일은 iOS가 디코딩하기 전에 검사합니다.
- 사용 중인 iOS 버전과 관련된 모든 알려진 CVE의 상태를 보여 주는 보고서. CVE <!--total-->2205<!---->개(주로 2021~2026년)의 데이터베이스를 사용합니다.
- 익스플로잇 키트 Coruna와 DarkSword의 공개된 흔적, 기본 암호, SSH 설정, 파일 권한 검사.
- 백그라운드 데몬이 없으며 시스템이나 탈옥 환경의 파일을 변경하지 않습니다. 수준 1의 Speedometer 3.0 점수는 Hisn이 없는 기기와 같습니다.
- 16개 언어로 제공되는 설정 화면과 명령줄용 `hisnctl`.

## 지원 버전

| iOS | 프로세서 |
|---|---|
| 15.0~17.3.1 | 모두 |
| 17.4~18.7.1 | A13까지 |
| 26.0~26.0.1 | A12 및 A13 |

Dopamine 3이 지원하는 버전입니다. Hisn은 iOS 16.5가 설치된 iPhone 14에서 테스트했습니다. 다른 버전에 대한 지원은 Apple이 공개한 WebKit 소스와 SDK를 바탕으로 합니다. 버전별로 작동하는 기능은 [VERSIONS.md](../VERSIONS.md)에 정리되어 있습니다.

## 설치

1. [Releases 페이지](https://github.com/Yousef-Dev921/Hisn/releases)에서 `.deb` 파일을 다운로드하여 Sileo 또는 Zebra로 설치하거나, root로 `dpkg -i`를 실행합니다.
2. 탈옥 앱에서 **Userspace 재시작**을 탭하면 실행 중인 시스템 서비스도 패치됩니다.
3. **설정 → Hisn**을 열고 수준을 선택하거나, 최대 10개의 질문으로 설정을 선택해 주는 **빠른 설정**을 사용합니다.

설정을 변경한 후에는 열려 있는 앱을 다시 열어야 합니다. 백그라운드에서 일시 정지된 앱은 Hisn이 대신 종료할 수 있습니다.

사이트나 앱이 작동하지 않으면 더 낮은 수준을 선택하거나 **고급**에서 보호 기능을 하나씩 끄십시오. `hisnctl disable`은 Hisn을 끕니다. 이미 열려 있는 앱에서는 다시 열 때까지 계속 작동합니다. Hisn이 로드되는 동안 앱이 세 번 충돌하면 Hisn이 스스로 비활성화됩니다.

## 보호 수준

| | 1 균형 | 2 강화 | 3 강력 | 4 최대 |
|---|---|---|---|---|
| 눈에 띄는 변화 | 일반 사이트에서는 없음 | 드물게 쓰는 웹 기능 꺼짐, 속도 저하 없음 | 웹 앱이 약 30% 느려짐 | 웹 사이트가 더 단순하게 보임 |
| 차단된 CVE | <!--16.5:1:blocked-->42<!----> | <!--16.5:2:blocked-->67<!----> | <!--16.5:3:blocked-->79<!----> | <!--16.5:4:blocked-->83<!----> |
| 패치된 CVE | <!--16.5:1:repaired-->6<!----> | <!--16.5:2:repaired-->5<!----> | <!--16.5:3:repaired-->5<!----> | <!--16.5:4:repaired-->5<!----> |
| 완화된 CVE | <!--16.5:1:reduced-->9<!----> | <!--16.5:2:reduced-->62<!----> | <!--16.5:3:reduced-->100<!----> | <!--16.5:4:reduced-->144<!----> |
| 실제 공격에 악용됨: 차단됨 + 패치됨 + 완화됨 | <!--16.5:1:xblocked-->8<!----> + <!--16.5:1:xrepaired-->4<!----> + <!--16.5:1:xreduced-->4<!----> | <!--16.5:2:xblocked-->8<!----> + <!--16.5:2:xrepaired-->4<!----> + <!--16.5:2:xreduced-->6<!----> | <!--16.5:3:xblocked-->9<!----> + <!--16.5:3:xrepaired-->4<!----> + <!--16.5:3:xreduced-->8<!----> | <!--16.5:4:xblocked-->10<!----> + <!--16.5:4:xrepaired-->4<!----> + <!--16.5:4:xreduced-->8<!----> |
| 테스트한 웹 기능 24개 중 작동하는 수 | 24 | 22 | 21 | 16 |
| Speedometer 3.0(Hisn 없이 15.4)¹ | 15.4 | 수준 1과 같은 JIT | 10.5 | 8.8 |

개수는 iOS 16.5 기준입니다. 이 버전에는 알려진 CVE <!--16.5:open-->1639<!---->개에 대한 Apple의 수정이 없으며, 그중 <!--16.5:xopen-->37<!---->개는 실제 공격에 악용되었습니다.

- 차단됨: 취약한 코드에 도달할 수 없거나, 형식이 잘못된 데이터가 도달하기 전에 거부됩니다.
- 패치됨: Hisn이 앱, 웹 페이지, 대부분의 시스템 서비스에서 버그를 메모리상에서 바로잡습니다. 트윅을 로드하지 않는 서비스는 여전히 취약합니다. CVE-2024-23214는 수준 1에서는 패치되고 수준 2부터는 차단됩니다.
- 완화됨: 버그를 악용하기 더 어려워지지만, 여전히 악용될 수 있습니다. 수준 3과 4에서 이 중 <!--16.5:3:general-->37<!---->개는 일반적인 강화 조치(JIT 없음, RWX 메모리 없음)로만 대응합니다.

구성요소를 끄면 그 안에 있는 아직 공개되지 않은 버그로부터도 보호됩니다. [COVERAGE.md](../COVERAGE.md)에는 모든 CVE의 수준별 상태와 그 근거가 정리되어 있습니다.

지원하는 버전에서 Hisn이 차단하거나 패치하는, 실제 공격에 악용된 CVE(사용 중인 버전에 영향을 주는 항목은 설정의 **취약점 보고서**에 표시됩니다):

| 상태 | CVE |
|---|---|
| 수준 1부터 차단됨 | <!--used:1:blocked-->CVE-2022-42856, CVE-2023-23529, CVE-2023-32439, CVE-2023-37450, CVE-2023-41993, CVE-2023-42917, CVE-2024-23222, CVE-2024-44308, CVE-2025-43529, CVE-2026-125350<!----> |
| 수준 3부터 차단됨 | <!--used:3:blocked-->CVE-2022-48503, CVE-2023-32435, CVE-2023-43010<!----> |
| 수준 4에서 차단됨 | <!--used:4:blocked-->CVE-2022-2294, CVE-2023-5217<!----> |
| 모든 수준에서 패치됨 | <!--used:1:repaired-->CVE-2022-22620, CVE-2023-32373, CVE-2025-24200, CVE-2025-43200, CVE-2026-86950, CVE-2026-111497<!----> |

<details><summary>수준별로 달라지는 점</summary>

| 수준 | 보호 | 단점 |
|---|---|---|
| 1 균형 | 모든 패치. 최적화 JIT 컴파일러 꺼짐. 일반적인 이미지 포맷만 허용(iOS 17.1까지), WebP, TIFF, DNG 검사. 웹 페이지의 IOKit 접근 불가. XSLT 없음 | 웹 페이지의 무거운 계산이 2~10배 느려집니다. 웹 페이지에서 PDF 파일이 이미지로 표시되지 않고, iMessage에서 지갑 패스의 미리보기가 자동으로 표시되지 않습니다 |
| 2 강화 | WebGL, WebGPU, Web Audio, 드물게 쓰는 웹 기능 꺼짐. 3D 모델 미리보기 없음. 컴퓨터에서 백업 복원 불가. AirDrop이 파일마다 물음 | 웹 사이트의 일부 3D 게임, 지도, 오디오 도구, 폴더 업로드가 작동하지 않고, 일부 브라우저 통화에 종단간 암호화가 적용되지 않습니다. 복원하려면 먼저 허용해야 하며, 백업하기는 계속 가능합니다 |
| 3 강력 | JIT 및 WebAssembly 꺼짐 | 무거운 계산이 4~50배 느려지고, 일부 웹 앱이 작동하지 않습니다 |
| 4 최대 | 웹 페이지에 Apple의 차단 모드 적용(iOS 16 이상). WebRTC 꺼짐. 기기가 잠긴 동안 Siri, 오늘 보기, 검색 사용 불가 | 브라우저 통화, 웹 서체, 오프라인 저장 공간을 사용할 수 없고, 일부 파일 업로드가 작동하지 않습니다. 일부 최신 사이트가 불완전하게 보입니다. 일부 계산은 최대 100배 느려집니다 |

</details>

¹ 웹 구성요소를 사용하는 하위 테스트를 제외한 값입니다. 이 테스트는 차단 모드에서 실행되지 않습니다.

## 한계

- 커널, 드라이버, 대부분의 시스템 서비스에 있는 취약점은 수정되지 않습니다. [Dopamine과 TrollStore가 사용하는 취약점](../DESIGN.md#vulnerabilities-used-by-dopamine-and-trollstore)도 여기에 포함됩니다.
- 이미 root 또는 커널 접근 권한을 가진 공격자는 Hisn을 끌 수 있습니다.
- 안전 모드에서는, 그리고 재시동한 뒤 다시 탈옥할 때까지는 보호되지 않습니다.
- iMessage를 해석하는 샌드박스 프로세스인 BlastDoor는 트윅을 로드하지 않으므로, Hisn이 그 안에서 실행되지 않습니다.
- 이미지 검사는 WhatsApp, Telegram, Signal의 알림 및 공유 확장 프로그램 같은 앱 확장 프로그램에서는 실행되지 않습니다.
- 아직 UIWebView를 사용하거나 자체 이미지 디코더를 포함한 앱에서는 해당 부분에 대응하지 않습니다.
- Coruna가 iOS 16.2~16.5.1에서 사용한 CVE-2023-43000은 수준 3부터 완화만 됩니다.
- 검사는 공개된 흔적만 찾습니다. 발견된 항목이 없더라도 기기가 한 번도 침해되지 않았다는 증거는 아닙니다.

Hisn은 일반 파일과 형식이 잘못된 파일로 테스트했으며, 실제 익스플로잇으로는 테스트하지 않았습니다. 사용 중인 iOS 버전에 Apple의 수정이 없으면 해당 CVE는 수정되지 않은 것으로 계산합니다. Apple은 버그가 언제 생겼는지 공개하지 않습니다. [TESTING.md](../TESTING.md)를 참고하십시오.

## 호환성 보고서

Hisn은 버전마다 달라지는 iOS 비공개 함수를 사용하므로 다른 기기에서 보낸 보고서를 환영합니다. 특히 iPad, A8~A11 기기, iOS 15.0~15.3, 17, 18, 26의 보고서가 필요합니다([가장 필요한 보고서](../VERSIONS.md#most-wanted-reports)).

1. Safari에서 웹 사이트를 열고 메시지 앱도 연 다음, **설정 → Hisn → Hisn 개선 돕기**로 이동합니다.
2. 텍스트를 확인합니다. 기기 모델, iOS 버전, Hisn 설정이 포함되지만 앱, 계정, 파일은 포함되지 않습니다. 자동으로 전송되는 것은 없습니다.
3. **GitHub에서 계속**을 탭합니다. GitHub 계정이 없다면 **복사 또는 공유**를 탭하고 X에서 [@yousef_dev921](https://x.com/yousef_dev921)에게 텍스트를 보내십시오.

[CVE 정정 또는 추가](https://github.com/Yousef-Dev921/Hisn/issues/new?template=claim.yml) · [문제 보고](https://github.com/Yousef-Dev921/Hisn/issues/new?template=problem.yml)

## 명령줄

```
hisnctl status            설정 및 설치된 구성요소
hisnctl level 1|2|3|4     보호 수준 설정
hisnctl verify            실행 중인 앱에서 Hisn이 작동하는지 확인
hisnctl restart           아직 이전 설정을 사용하는 일시 정지된 앱 종료
hisnctl report            이 기기의 호환성 보고서
hisnctl audit             이 iOS 버전에서 수정되지 않은 알려진 CVE
hisnctl scan              알려진 익스플로잇 키트의 흔적 검색(읽기 전용)
hisnctl check FILE        WebP, TIFF, DNG 이미지 또는 서체 검사
hisnctl harden --check    안전하지 않은 파일 권한 및 SSH 설정 찾기
hisnctl disable | enable  Hisn 끄기 또는 켜기
```

`status`, `audit`, `check`는 root 없이 작동하고, 다른 명령에는 `sudo`가 필요합니다. 대부분의 명령은 `--json`을 지원합니다.

## 빌드

Xcode가 설치된 Mac, `~/theos`에 설치한 [Theos](https://theos.dev), `~/theos/sdks`에 넣은 [theos/sdks](https://github.com/theos/sdks)의 `iPhoneOS16.5.sdk`, 그리고 `brew install ldid xz`가 필요합니다.

```
make package FINALPACKAGE=1
make test
```

[기여하기](../../CONTRIBUTING.md) · [패치 추가하기](../ADDING_A_FIX.md) · [설계](../DESIGN.md) · [CVE 데이터베이스](../../db/README.md) · [보안 정책](../../SECURITY.md) · [변경 내역](../../CHANGELOG.md)

## 크레딧

CVE 데이터는 Apple 보안 권고, WebKit 커밋, CISA KEV 목록, Google Threat Intelligence 보고서에서 가져왔습니다. `fixes/brotli`의 Brotli 디코더는 Google이 만들었습니다. Hisn과 이 디코더는 MIT 라이선스로 배포됩니다.

<p align="center">개발자: <a href="https://x.com/yousef_dev921">@yousef_dev921</a></p>
<p align="center"><sub>사우디아라비아에서 ❤️을 담아 만듦</sub></p>
