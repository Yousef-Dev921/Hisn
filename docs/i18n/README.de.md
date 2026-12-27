<p align="center"><img src="../images/icon.png" width="104" alt=""></p>
<h1 align="center">Hisn · حصن</h1>
<p align="center"><b>Patches und Mitigationen für bekannte iOS-Schwachstellen auf rootless Jailbreaks.</b><br>iPhone und iPad · iOS 15.0 bis 18.7.1 und 26.0 bis 26.0.1</p>
<p align="center"><a href="../../README.md">English</a> · <a href="README.ar.md">العربية</a> · <a href="README.zh-Hans.md">简体中文</a> · <a href="README.zh-Hant.md">繁體中文</a> · <a href="README.es.md">Español</a> · <a href="README.fr.md">Français</a> · <b>Deutsch</b> · <a href="README.it.md">Italiano</a> · <a href="README.pt-BR.md">Português</a> · <a href="README.ru.md">Русский</a> · <a href="README.tr.md">Türkçe</a> · <a href="README.hi.md">हिन्दी</a> · <a href="README.id.md">Indonesia</a> · <a href="README.vi.md">Tiếng Việt</a> · <a href="README.ja.md">日本語</a> · <a href="README.ko.md">한국어</a></p>

<p align="center">
<picture><source media="(prefers-color-scheme: dark)" srcset="../images/home-dark.png"><img src="../images/home.png" width="200" alt="Hisn in den Einstellungen"></picture>
<picture><source media="(prefers-color-scheme: dark)" srcset="../images/setup-dark.png"><img src="../images/setup.png" width="200" alt="Schnelleinrichtung"></picture>
<picture><source media="(prefers-color-scheme: dark)" srcset="../images/levels-dark.png"><img src="../images/levels.png" width="200" alt="Schutzstufe"></picture>
<picture><source media="(prefers-color-scheme: dark)" srcset="../images/report-dark.png"><img src="../images/report.png" width="200" alt="Schwachstellenbericht"></picture>
</p>

Geräte mit Jailbreak bleiben meist auf einer alten iOS-Version. Schwachstellen, die Apple seitdem behoben hat, bleiben dort offen. Hisn deckt über alle unterstützten Versionen hinweg <!--covered-->354<!----> dieser CVEs ab: <!--stopped-->159<!----> sind blockiert oder gepatcht, die übrigen mitigiert. <!--xcovered-->34<!----> der <!--covered-->354<!----> wurden aktiv ausgenutzt. Hisn schützt die Teile von iOS, die nicht vertrauenswürdige Daten verarbeiten: WebKit, das Dekodieren von Bildern, iMessage, TLS, AirDrop und Backups.

> Hisn ersetzt keine iOS-Updates. Schwachstellen im Kernel und die meisten Fehler in Systemdiensten lassen sich von einem Jailbreak aus nicht beheben.

## Funktionen

- Vier Schutzstufen, von „keine spürbare Änderung“ bis zu Apples Blockierungsmodus für Webseiten. Jede Schutzfunktion hat außerdem einen eigenen Schalter.
- WebKit-Härtung: Optimierende JIT-Compiler sind auf jeder Stufe aus, ab Stufe 3 ist JIT vollständig aus. WebGL, Web Audio, WebRTC, XSLT und andere Funktionen sind je nach Stufe aus.
- Patches im Arbeitsspeicher für Schwachstellen in Apples Bibliotheken, zum Beispiel bei TLS-Zertifikaten (CVE-2026-114015), Brotli (CVE-2026-111497), Schriftdarstellung (CVE-2026-86950) und iMessage (CVE-2025-43200).
- Safari, Mail und Messenger öffnen nur gängige Bildformate. WebP-, TIFF- und DNG-Dateien werden geprüft, bevor iOS sie dekodiert.
- Ein Bericht mit dem Status jeder bekannten CVE für deine iOS-Version, aus einer Datenbank mit <!--total-->2205<!----> CVEs (überwiegend 2021 bis 2026).
- Ein Scan nach veröffentlichten Spuren der Exploit-Kits Coruna und DarkSword, Standardpasswörtern, SSH-Einstellungen und Dateirechten.
- Kein Daemon im Hintergrund und keine Änderungen an Dateien des Systems oder des Jailbreaks. Stufe 1 erreicht in Speedometer 3.0 denselben Wert wie ein Gerät ohne Hisn.
- Einstellungen in 16 Sprachen und `hisnctl` für die Befehlszeile.

## Unterstützte Versionen

| iOS | Prozessoren |
|---|---|
| 15.0 bis 17.3.1 | alle |
| 17.4 bis 18.7.1 | bis A13 |
| 26.0 bis 26.0.1 | A12 und A13 |

Das sind die Versionen, die Dopamine 3 unterstützt. Hisn wurde auf einem iPhone 14 mit iOS 16.5 getestet. Die Unterstützung der anderen Versionen beruht auf Apples veröffentlichtem WebKit-Quellcode und den SDKs. [VERSIONS.md](../VERSIONS.md) listet auf, was unter welcher Version funktioniert.

## Installation

1. Lade die `.deb`-Datei von der [Releases-Seite](https://github.com/Yousef-Dev921/Hisn/releases) und installiere sie mit Sileo oder Zebra, oder führe `dpkg -i` als root aus.
2. Tippe in deiner Jailbreak-App auf **Userspace-Neustart**, damit auch laufende Systemdienste gepatcht werden.
3. Öffne **Einstellungen → Hisn** und wähle eine Stufe, oder lass die **Schnelleinrichtung** die Einstellungen mit höchstens 10 Fragen wählen.

Nach einer Änderung müssen geöffnete Apps neu geöffnet werden. Im Hintergrund pausierte Apps kann Hisn für dich schließen.

Wenn eine Website oder App nicht mehr funktioniert, wähle eine niedrigere Stufe oder deaktiviere eine einzelne Schutzfunktion unter **Erweitert**. `hisnctl disable` schaltet Hisn aus; in bereits geöffneten Apps bleibt es aktiv, bis sie neu geöffnet werden. Stürzen Apps beim Laden von Hisn dreimal ab, deaktiviert es sich selbst.

## Schutzstufen

| | 1 Ausgewogen | 2 Verstärkt | 3 Stark | 4 Maximal |
|---|---|---|---|---|
| Spürbare Änderung | Keine auf normalen Websites | Selten genutzte Webfunktionen aus, keine Verlangsamung | Web-Apps etwa 30 % langsamer | Websites sehen einfacher aus |
| Blockierte CVEs | <!--16.5:1:blocked-->42<!----> | <!--16.5:2:blocked-->67<!----> | <!--16.5:3:blocked-->79<!----> | <!--16.5:4:blocked-->83<!----> |
| Gepatchte CVEs | <!--16.5:1:repaired-->6<!----> | <!--16.5:2:repaired-->5<!----> | <!--16.5:3:repaired-->5<!----> | <!--16.5:4:repaired-->5<!----> |
| Mitigierte CVEs | <!--16.5:1:reduced-->9<!----> | <!--16.5:2:reduced-->62<!----> | <!--16.5:3:reduced-->100<!----> | <!--16.5:4:reduced-->144<!----> |
| Aktiv ausgenutzt: blockiert + gepatcht + mitigiert | <!--16.5:1:xblocked-->8<!----> + <!--16.5:1:xrepaired-->4<!----> + <!--16.5:1:xreduced-->4<!----> | <!--16.5:2:xblocked-->8<!----> + <!--16.5:2:xrepaired-->4<!----> + <!--16.5:2:xreduced-->6<!----> | <!--16.5:3:xblocked-->9<!----> + <!--16.5:3:xrepaired-->4<!----> + <!--16.5:3:xreduced-->8<!----> | <!--16.5:4:xblocked-->10<!----> + <!--16.5:4:xrepaired-->4<!----> + <!--16.5:4:xreduced-->8<!----> |
| Funktionierende Webfunktionen, von 24 getesteten | 24 | 22 | 21 | 16 |
| Speedometer 3.0 (ohne Hisn: 15.4)¹ | 15.4 | gleicher JIT wie Stufe 1 | 10.5 | 8.8 |

Die Zahlen gelten für iOS 16.5. Dieser Version fehlt Apples Fix für <!--16.5:open-->1639<!----> bekannte CVEs, von denen <!--16.5:xopen-->37<!----> aktiv ausgenutzt wurden.

- Blockiert: Der anfällige Code ist nicht erreichbar, oder fehlerhaft aufgebaute Daten werden vorher abgelehnt.
- Gepatcht: Hisn korrigiert den Fehler im Arbeitsspeicher, in Apps, Webseiten und den meisten Systemdiensten. Dienste, die keine Tweaks laden, bleiben anfällig. CVE-2024-23214 ist auf Stufe 1 gepatcht und ab Stufe 2 blockiert.
- Mitigiert: Der Fehler ist schwerer auszunutzen, eine Ausnutzung ist aber eventuell weiterhin möglich. Auf den Stufen 3 und 4 sind <!--16.5:3:general-->37<!----> davon nur durch allgemeine Härtung abgedeckt (kein JIT, kein RWX-Speicher).

Komponenten zu deaktivieren schützt auch vor Fehlern darin, die noch nicht öffentlich bekannt sind. [COVERAGE.md](../COVERAGE.md) listet jede CVE mit ihrem Status auf jeder Stufe und den Belegen dafür auf.

Aktiv ausgenutzte CVEs, die Hisn auf unterstützten Versionen blockiert oder patcht (der **Schwachstellenbericht** in den Einstellungen zeigt, welche deine Version betreffen):

| Status | CVE |
|---|---|
| Blockiert ab Stufe 1 | <!--used:1:blocked-->CVE-2022-42856, CVE-2023-23529, CVE-2023-32439, CVE-2023-37450, CVE-2023-41993, CVE-2023-42917, CVE-2024-23222, CVE-2024-44308, CVE-2025-43529, CVE-2026-125350<!----> |
| Blockiert ab Stufe 3 | <!--used:3:blocked-->CVE-2022-48503, CVE-2023-32435, CVE-2023-43010<!----> |
| Blockiert auf Stufe 4 | <!--used:4:blocked-->CVE-2022-2294, CVE-2023-5217<!----> |
| Gepatcht auf jeder Stufe | <!--used:1:repaired-->CVE-2022-22620, CVE-2023-32373, CVE-2025-24200, CVE-2025-43200, CVE-2026-86950, CVE-2026-111497<!----> |

<details><summary>Was jede Stufe ändert</summary>

| Stufe | Schutz | Einschränkungen |
|---|---|---|
| 1 Ausgewogen | Alle Patches. Optimierende JIT-Compiler aus. Nur gängige Bildformate (bis iOS 17.1), mit Prüfung von WebP, TIFF und DNG. Kein IOKit-Zugriff für Webseiten. Kein XSLT | Aufwendige Berechnungen in Webseiten sind 2- bis 10-mal langsamer. Keine PDF-Dateien als Bilder in Webseiten, keine automatischen Vorschauen von Wallet-Karten in iMessage |
| 2 Verstärkt | WebGL, WebGPU, Web Audio und selten genutzte Webfunktionen aus. Keine Vorschauen von 3D-Modellen. Kein Wiederherstellen von Backups von einem Computer. AirDrop fragt vor jeder Datei | Einige 3D-Spiele, Karten, Audio-Tools und Ordner-Uploads auf Websites funktionieren nicht, und manche Anrufe im Browser haben keine Ende-zu-Ende-Verschlüsselung. Das Wiederherstellen muss erst erlaubt werden; Backups erstellen funktioniert weiterhin |
| 3 Stark | JIT und WebAssembly aus | Aufwendige Berechnungen sind 4- bis 50-mal langsamer, und einzelne Web-Apps funktionieren nicht |
| 4 Maximal | Apples Blockierungsmodus für Webseiten (ab iOS 16). WebRTC aus. Kein Siri, keine Heute-Ansicht und keine Suche bei gesperrtem Gerät | Keine Anrufe im Browser, keine Webschriften, kein Offline-Speicher, manche Uploads funktionieren nicht. Manche modernen Websites sehen unvollständig aus. Manche Berechnungen sind bis zu 100-mal langsamer |

</details>

¹ Ohne die Teiltests mit Web Components, die im Blockierungsmodus nicht laufen.

## Grenzen

- Schwachstellen im Kernel, in Treibern und in den meisten Systemdiensten werden nicht behoben. Dazu gehören auch die, die [Dopamine und TrollStore nutzen](../DESIGN.md#vulnerabilities-used-by-dopamine-and-trollstore).
- Ein Angreifer, der bereits root- oder Kernel-Zugriff hat, kann Hisn ausschalten.
- Im abgesicherten Modus und nach einem Neustart bis zum erneuten Jailbreak besteht kein Schutz.
- BlastDoor, der Prozess mit Sandbox, der iMessages verarbeitet, lädt keine Tweaks. Hisn läuft dort also nicht.
- Die Bildprüfungen laufen nicht in App-Erweiterungen, etwa in den Mitteilungs- und Teilen-Erweiterungen von WhatsApp, Telegram und Signal.
- Apps, die noch UIWebView verwenden oder eigene Bilddecoder mitbringen, sind in diesen Teilen nicht abgedeckt.
- CVE-2023-43000, von Coruna unter iOS 16.2 bis 16.5.1 genutzt, ist nur mitigiert, und zwar ab Stufe 3.
- Der Scan sucht nur nach veröffentlichten Spuren. Ein Ergebnis ohne Funde beweist nicht, dass ein Gerät nie kompromittiert wurde.

Hisn wurde mit normalen und fehlerhaft aufgebauten Dateien getestet, nicht mit echten Exploits. Eine CVE gilt als nicht behoben, wenn deiner iOS-Version Apples Fix fehlt. Apple veröffentlicht nicht, seit wann es einen Fehler gibt. Siehe [TESTING.md](../TESTING.md).

## Kompatibilitätsberichte

Hisn verwendet private iOS-Funktionen, die sich zwischen Versionen ändern. Berichte von anderen Geräten sind deshalb willkommen, vor allem von iPads, von Geräten mit A8 bis A11 und von iOS 15.0 bis 15.3, 17, 18 und 26 ([am meisten gesucht](../VERSIONS.md#most-wanted-reports)).

1. Öffne eine Website in Safari und die App „Nachrichten“. Gehe dann zu **Einstellungen → Hisn → Hisn verbessern helfen**.
2. Prüfe den Text. Er enthält dein Gerätemodell, die iOS-Version und die Hisn-Einstellungen, aber keine Apps, Accounts oder Dateien. Es wird nichts automatisch gesendet.
3. Tippe auf **Weiter auf GitHub**. Ohne GitHub-Account tippst du auf **Kopieren oder teilen** und sendest den Text an [@yousef_dev921](https://x.com/yousef_dev921) auf X.

[CVE korrigieren oder ergänzen](https://github.com/Yousef-Dev921/Hisn/issues/new?template=claim.yml) · [Problem melden](https://github.com/Yousef-Dev921/Hisn/issues/new?template=problem.yml)

## Befehlszeile

```
hisnctl status            Einstellungen und installierte Teile
hisnctl level 1|2|3|4     Schutzstufe festlegen
hisnctl verify            prüfen, ob Hisn in laufenden Apps aktiv ist
hisnctl restart           pausierte Apps schließen, die noch alte Einstellungen verwenden
hisnctl report            Kompatibilitätsbericht für dieses Gerät
hisnctl audit             bekannte CVEs, die diese iOS-Version nicht behebt
hisnctl scan              nach Spuren bekannter Exploit-Kits suchen (nur lesend)
hisnctl check FILE        ein WebP-, TIFF- oder DNG-Bild oder eine Schrift prüfen
hisnctl harden --check    unsichere Dateirechte und SSH-Einstellungen finden
hisnctl disable | enable  Hisn aus- oder einschalten
```

`status`, `audit` und `check` funktionieren ohne root, die anderen Befehle benötigen `sudo`. Die meisten Befehle unterstützen `--json`.

## Kompilieren

Du brauchst einen Mac mit Xcode, [Theos](https://theos.dev) in `~/theos`, `iPhoneOS16.5.sdk` aus [theos/sdks](https://github.com/theos/sdks) in `~/theos/sdks` und `brew install ldid xz`.

```
make package FINALPACKAGE=1
make test
```

[Mitwirken](../../CONTRIBUTING.md) · [Einen Patch hinzufügen](../ADDING_A_FIX.md) · [Aufbau](../DESIGN.md) · [CVE-Datenbank](../../db/README.md) · [Sicherheitsrichtlinie](../../SECURITY.md) · [Änderungsprotokoll](../../CHANGELOG.md)

## Danksagung

Die CVE-Daten stammen aus Apples Sicherheitshinweisen, WebKit-Commits, der KEV-Liste der CISA und Berichten von Google Threat Intelligence. Der Brotli-Decoder in `fixes/brotli` ist von Google. Hisn und der Decoder stehen unter der MIT-Lizenz.

<p align="center">Entwickler: <a href="https://x.com/yousef_dev921">@yousef_dev921</a></p>
<p align="center"><sub>Mit ❤️ in Saudi-Arabien gemacht</sub></p>
