<p align="center"><img src="../images/icon.png" width="104" alt=""></p>
<h1 align="center">Hisn · حصن</h1>
<p align="center"><b>Ein Sicherheits-Tweak für rootless Jailbreaks:<br>Patches und Schutzmaßnahmen gegen bekannte iOS-Schwachstellen.</b><br>iPhone und iPad · iOS 15.0 bis 18.7.1 und 26.0 bis 26.0.1</p>
<p align="center"><a href="#installation"><b>Installieren</b></a> · <a href="#funktionen">Funktionen</a> · <a href="#schutzstufen">Schutzstufen</a> · <a href="#grenzen">Grenzen</a> · <a href="../COVERAGE.md">CVE-Liste</a> · <a href="#dokumentation">Dokumentation</a></p>
<p align="center"><sub><a href="../../README.md">English</a> · <a href="README.ar.md">العربية</a> · <a href="README.zh-Hans.md">简体中文</a> · <a href="README.zh-Hant.md">繁體中文</a> · <a href="README.es.md">Español</a> · <a href="README.fr.md">Français</a> · <b>Deutsch</b> · <a href="README.it.md">Italiano</a> · <a href="README.pt-BR.md">Português (Brasil)</a> · <a href="README.ru.md">Русский</a> · <a href="README.tr.md">Türkçe</a> · <a href="README.hi.md">हिन्दी</a> · <a href="README.id.md">Bahasa Indonesia</a> · <a href="README.vi.md">Tiếng Việt</a> · <a href="README.ja.md">日本語</a> · <a href="README.ko.md">한국어</a></sub></p>

Geräte mit Jailbreak bleiben meist auf einer alten iOS-Version. Schwachstellen, die Apple seitdem behoben hat, bleiben dort offen. Hisn schützt die Teile von iOS, die nicht vertrauenswürdige Daten verarbeiten: WebKit, das Dekodieren von Bildern, iMessage, TLS, AirDrop und Backups.

So viele CVEs deckt Hisn über alle unterstützten iOS-Versionen und Schutzstufen hinweg ab:

<div align="center">

| Abgedeckte CVEs | Blockiert oder gepatcht | Abgedeckt und aktiv ausgenutzt |
|:---:|:---:|:---:|
| **<!--covered-->188<!---->** | **<!--stopped-->149<!---->** | **<!--xcovered-->28<!---->** |

</div>

Die abgedeckten CVEs, die weder blockiert noch gepatcht sind, sind abgeschwächt.

Wenn Hisn nur eine Funktion oder einen Compiler ausschaltet und nichts zeigt, dass sich das auf eine CVE auswirkt, ist das allgemeine Härtung: Sie wird nicht als abgedeckt gezählt.

> [!IMPORTANT]
> Hisn ersetzt keine iOS-Updates. Schwachstellen im Kernel und die meisten Fehler in Systemdiensten lassen sich mit einem Tweak nicht beheben.

## Funktionen

Vier Schutzstufen, von „keine spürbare Änderung bei normaler Nutzung“ bis zu Apples Blockierungsmodus für Webseiten. Jede Schutzfunktion hat außerdem einen eigenen Schalter.

| Bereich | Was Hisn tut |
|---|---|
| **WebKit-Härtung** | Optimierende JIT-Compiler sind auf jeder Stufe aus, ab Stufe 3 ist JIT vollständig aus. WebGL, Web Audio, WebRTC, XSLT und andere Funktionen sind je nach Stufe aus |
| **Patches** | Patches im Arbeitsspeicher für Schwachstellen in Apples Bibliotheken, zum Beispiel bei TLS-Zertifikaten (CVE-2026-114015), Brotli (CVE-2026-111497), Schriftdarstellung (CVE-2026-86950) und iMessage (CVE-2025-43200). Davon zählt nur der TLS-Patch als gepatcht; die anderen zählen als abgeschwächt, und der iMessage-Patch stützt sich auf eine Analyse von Apples Fix durch Dritte. |
| **Bilder** | In Webseiten, Mail, Nachrichten, WhatsApp, Telegram und Signal werden WebP-, TIFF- und DNG-Dateien geprüft, bevor iOS sie dekodiert. Bis iOS 17.1 lassen sich dort nur gängige Bildformate öffnen |
| **Schwachstellenbericht** | Ein Bericht mit dem Status jeder CVE, die deine iOS-Version nicht behebt, aus einer Datenbank mit <!--total-->2205<!----> CVEs aus Apples Sicherheitshinweisen, überwiegend ab 2021 |
| **Sicherheitsscan** | Ein Scan nach veröffentlichten Spuren des Exploit-Kits Coruna und der Exploit-Kette DarkSword, nach Standardpasswörtern, SSH-Einstellungen und Dateirechten |

- Kein dauerhaft laufender Daemon, und es werden keine iOS-Systemdateien geändert.
- Eigentümer und Rechte von Jailbreak-Dateien ändern sich nur, wenn du `sudo hisnctl harden --fix` ausführst (`--undo` stellt sie wieder her).
- Einige Schutzfunktionen schalten Apples eigene iOS-Einstellungen um, und beim Entfernen von Hisn werden diese zurückgestellt.
- Stufe 1 erreicht in Speedometer 3.0 denselben Wert wie ein Gerät ohne Hisn.
- Einstellungen in 16 Sprachen und `hisnctl` für die Befehlszeile.

## Unterstützte Versionen

| iOS | Prozessoren |
|---|---|
| 15.0 bis 17.3.1 | alle |
| 17.4 bis 18.7.1 | bis A13 |
| 26.0 bis 26.0.1 | A12 und A13 |

Das sind die Versionen, die Dopamine 3 unterstützt. Getestet wurde Hisn auf einem iPhone 14 mit iOS 16.5 und Dopamine 3.0.13; andere Jailbreaks wie palera1n (rootless) und RootHide sind nicht getestet. Die Unterstützung der anderen Versionen beruht auf Apples veröffentlichtem WebKit-Quellcode und den SDKs; siehe [was unter welcher Version voraussichtlich funktioniert](../VERSIONS.md).

## Installation

Hisn benötigt einen rootless Jailbreak mit ElleKit und PreferenceLoader.

1. Lade die `.deb`-Datei aus dem [neuesten Release](https://github.com/Yousef-Dev921/Hisn/releases/latest) herunter und installiere sie mit Sileo oder Zebra, oder führe `dpkg -i` als root aus.
2. Tippe in deiner Jailbreak-App auf **Userspace-Neustart**, damit auch laufende Systemdienste gepatcht werden.
3. Öffne **Einstellungen → Hisn** und wähle eine Stufe, oder lass die **Schnelleinrichtung** die Einstellungen mit höchstens 10 Fragen wählen.

Nach einer Änderung müssen geöffnete Apps neu geöffnet werden. Im Hintergrund pausierte Apps kann Hisn für dich schließen.

### Fehlerbehebung

- Wenn eine Website oder App nicht mehr funktioniert, wähle eine niedrigere Stufe oder deaktiviere eine einzelne Schutzfunktion unter **Erweitert**.
- `sudo hisnctl disable` schaltet Hisn aus; in bereits geöffneten Apps bleibt es aktiv, bis sie neu geöffnet werden.
- Hisn deaktiviert sich selbst, wenn sein Start innerhalb von 24 Stunden drei Abstürze verursacht.
- Abstürze von Apps aus dem App Store und per Sideloading installierten Apps zählen nicht (außer bei WhatsApp, Telegram und Signal), damit keine App den Schutz abschalten kann. Lässt sich eine dieser Apps nicht mehr öffnen, deaktiviere **Schutz** unter **Einstellungen → Hisn** oder führe `sudo hisnctl disable` aus.

### Deinstallation

Entferne Hisn in Sileo oder Zebra und führe dann einen Userspace-Neustart durch. Beim Entfernen werden auch die iOS-Einstellungen zurückgestellt, die Hisn geändert hat. Wenn du `hisnctl harden --fix` ausgeführt hast und die alten Dateirechte zurückhaben möchtest, führe `sudo hisnctl harden --undo` aus, bevor du Hisn entfernst.

> [!WARNING]
> Entferne Hisn, bevor du den Jailbreak entfernst. Sonst bleiben bei Stufe 4 der Blockierungsmodus für Webseiten eingeschaltet sowie Siri, die Ansicht „Heute“ und die Suche auf dem Sperrbildschirm deaktiviert, und ab Stufe 2 fragt AirDrop weiterhin vor jeder Datei.

## Schutzstufen

| | 1 Ausgewogen | 2 Verstärkt | 3 Stark | 4 Maximal |
|---|---|---|---|---|
| Spürbare Änderung | Keine auf normalen Websites | 3D- und Audio-Tools auf Websites aus, AirDrop fragt immer, kein Wiederherstellen von einem Computer | Web-Apps etwa 30 % langsamer | Websites sehen einfacher aus |
| Blockierte CVEs | <!--16.5:1:blocked-->42<!----> | <!--16.5:2:blocked-->64<!----> | <!--16.5:3:blocked-->76<!----> | <!--16.5:4:blocked-->80<!----> |
| Gepatchte CVEs | <!--16.5:1:repaired-->1<!----> | <!--16.5:2:repaired-->1<!----> | <!--16.5:3:repaired-->1<!----> | <!--16.5:4:repaired-->1<!----> |
| Abgeschwächte CVEs | <!--16.5:1:reduced-->14<!----> | <!--16.5:2:reduced-->20<!----> | <!--16.5:3:reduced-->21<!----> | <!--16.5:4:reduced-->34<!----> |
| Aktiv ausgenutzt: blockiert + gepatcht + abgeschwächt | <!--16.5:1:xblocked-->8<!----> + <!--16.5:1:xrepaired-->0<!----> + <!--16.5:1:xreduced-->8<!----> | <!--16.5:2:xblocked-->8<!----> + <!--16.5:2:xrepaired-->0<!----> + <!--16.5:2:xreduced-->9<!----> | <!--16.5:3:xblocked-->8<!----> + <!--16.5:3:xrepaired-->0<!----> + <!--16.5:3:xreduced-->10<!----> | <!--16.5:4:xblocked-->9<!----> + <!--16.5:4:xrepaired-->0<!----> + <!--16.5:4:xreduced-->11<!----> |
| CVEs nur mit allgemeiner Härtung (nicht gezählt) | <!--16.5:1:general-->0<!----> | <!--16.5:2:general-->37<!----> | <!--16.5:3:general-->73<!----> | <!--16.5:4:general-->90<!----> |
| Funktionierende Webfunktionen, von 24 getesteten | 24 | 22 | 21 | 16 |
| Speedometer 3.0 (ohne Hisn: 15,4)¹ | 15,4 | gleicher JIT wie Stufe 1 | 10,5 | 8,8 |

Die Zahlen gelten für iOS 16.5. Dieser Version fehlt Apples Fix für <!--16.5:open-->1642<!----> bekannte CVEs, von denen <!--16.5:xopen-->38<!----> aktiv ausgenutzt wurden.

¹ Ohne die Teiltests mit Web Components, die im Blockierungsmodus nicht laufen.

<details><summary><b>Was jede Stufe ändert</b></summary>

| Stufe | Schutz | Einschränkungen |
|---|---|---|
| 1 Ausgewogen | Alle Patches. Optimierende JIT-Compiler aus. Nur gängige Bildformate (bis iOS 17.1), mit Prüfung von WebP, TIFF und DNG. Kein IOKit-Zugriff für Webseiten (ab iOS 16). Kein XSLT | Aufwendige Berechnungen in Webseiten sind 2- bis 10-mal langsamer. Keine PDF-Dateien als Bilder in Webseiten (ab iOS 16), keine automatischen Vorschauen von Wallet-Karten, Zifferblättern und Bestellungen in iMessage. Manche alten XML-Seiten verlieren ihre Formatierung (XSLT) |
| 2 Verstärkt | WebGL, WebGPU, Web Audio und selten genutzte Webfunktionen aus. Keine Vorschauen von 3D-Modellen (USDZ, Reality). Kein Wiederherstellen von Backups von einem Computer. AirDrop fragt vor jeder Datei | Einige 3D-Spiele, Karten, Audio-Tools und Ordner-Uploads auf Websites funktionieren nicht, und manche Anrufe im Browser haben keine Ende-zu-Ende-Verschlüsselung. Das Wiederherstellen muss erst erlaubt werden; Backups erstellen funktioniert weiterhin |
| 3 Stark | JIT und WebAssembly aus | Aufwendige Berechnungen sind 4- bis 50-mal langsamer, und einzelne Web-Apps funktionieren nicht |
| 4 Maximal | Apples Blockierungsmodus für Webseiten (ab iOS 16). WebRTC aus. Kein Siri, keine Ansicht „Heute“ und keine Suche bei gesperrtem Gerät | Keine Anrufe im Browser, die meisten Webschriften werden nicht geladen, kein Offline-Speicher, manche Uploads funktionieren nicht. Mathematische Formeln werden als reiner Text angezeigt, und weniger verbreitete Video- und Bildformate werden nicht geladen. Manche modernen Websites sehen unvollständig aus. Manche Berechnungen sind bis zu 100-mal langsamer |

</details>

### Was die Status bedeuten

| Status | Bedeutung |
|---|---|
| Blockiert | Der anfällige Code ist über den Angriffsweg, den Hisn abdeckt, nicht erreichbar, oder fehlerhaft aufgebaute Daten werden vorher abgelehnt |
| Gepatcht | Hisn korrigiert den Fehler im Arbeitsspeicher, in Apps, Webseiten und den meisten Systemdiensten. Dienste, die keine Tweaks laden, bleiben anfällig |
| Abgeschwächt | Schwerer anzugreifen, aber nicht behoben. Hisn schließt einen Weg zum Fehler oder entfernt etwas, das ein Angriff darauf braucht, und etwas, das über diese CVE bekannt ist, zeigt, dass das eine Rolle spielt. Ein Angriff kann trotzdem gelingen |
| Allgemeine Härtung | Hisn hat eine Funktion oder einen Compiler ausgeschaltet, aber nichts zeigt, dass das bei diesem Fehler irgendeinen Unterschied macht. Die CVE wird weder als abgeschwächt noch als abgedeckt gezählt: Behandle sie als offen |

Komponenten zu deaktivieren kann auch vor Fehlern darin schützen, die noch nicht öffentlich bekannt sind. Die [CVE-Liste](../COVERAGE.md) listet jede CVE, die Hisn abdeckt oder erkennen kann, mit ihrem Status auf jeder Stufe und den Belegen dafür auf, außerdem die aktiv ausgenutzten, die Hisn unter iOS 16.5 nicht abdeckt. `hisnctl audit --all` listet jede CVE auf, die deine iOS-Version nicht behebt. [NOT_COVERED.md](../NOT_COVERED.md) listet die CVEs auf, die Hisn in keiner iOS-Version abdeckt; CVEs, die es nur in manchen Versionen abdeckt, fehlen dort.

<details><summary><b>Teile von iOS mit den meisten abgedeckten CVEs, über alle unterstützten Versionen hinweg</b></summary>

*Apple nennt meist nur „WebKit“; die hier genannten Funktionen hat Hisn aus den Korrekturen abgeleitet, sie stammen nicht von Apple.*

<!--parts-->

| Komponente | Schutz (Stufe) | CVE |
|---|---|---|
| **Optimierende JIT-Compiler**<br>Wandeln häufig genutzten Website-Code in sehr schnellen Maschinencode um. | JavaScript-JIT: Nur Baseline (1) | Blockiert: 57, Abgeschwächt: 2 |
| **WebAssembly**<br>Führt kompilierten Code auf Websites sehr schnell aus, zum Beispiel in Spielen. | JavaScript-JIT: Aus (3) | Blockiert: 32 |
| **WebGL**<br>Zeichnet 3D-Grafik auf Websites, zum Beispiel in Spielen und Karten. | Deaktiviert: 3D-Grafik (2)<br>WebGL-Farbraum (1)<br>Blockierungsmodus für Webseiten (4) | Blockiert: 11, Abgeschwächt: 3 |
| **Siri**<br>Hört auf Sprachbefehle, beantwortet Fragen und steuert Apps. | Im Sperrzustand ohne Siri und die Ansicht „Heute“ (4) | Abgeschwächt: 13 |
| **Web Audio**<br>Erzeugt und verändert Ton auf Websites, zum Beispiel in Spielen und Musik-Tools. | Deaktiviert: Audioverarbeitung (2) | Blockiert: 9 |
| **XSLT**<br>Formatiert XML-Seiten, zum Beispiel auf alten Websites und in manchen RSS-Feeds. | Deaktiviert: Formatierte XML-Seiten (1) | Blockiert: 7, Abgeschwächt: 1 |
| **WebGPU**<br>Ermöglicht Websites, den Grafikchip für 3D-Grafik und Berechnungen zu nutzen. | Deaktiviert: 3D-Grafik (2) | Blockiert: 7 |
| **WebRTC**<br>Ermöglicht Sprach- und Videoanrufe im Browser. | Deaktiviert: Anrufe im Browser (4)<br>Deaktiviert: Selten genutzte Webfunktionen (2) | Blockiert: 5, Abgeschwächt: 1 |

<!--/parts-->

</details>

<details><summary><b>Aktiv ausgenutzte CVEs, die Hisn blockiert oder patcht</b></summary>

Auf den unterstützten Versionen. Der **Schwachstellenbericht** in den Einstellungen zeigt, welche deine Version betreffen.

| Status | CVE |
|---|---|
| Blockiert ab Stufe 1 | <!--used:1:blocked-->CVE-2022-42856, CVE-2023-23529, CVE-2023-32439, CVE-2023-37450, CVE-2023-41993, CVE-2023-42917, CVE-2024-23222, CVE-2024-44308, CVE-2025-43529, CVE-2026-125350<!----> |
| Blockiert ab Stufe 3 | <!--used:3:blocked-->CVE-2022-48503, CVE-2023-32435<!----> |
| Blockiert auf Stufe 4 | <!--used:4:blocked-->CVE-2022-2294, CVE-2023-5217<!----> |
| Gepatcht auf jeder Stufe | <!--used:1:repaired-->CVE-2022-22620, CVE-2023-32373<!----> |

</details>

## Grenzen

- Schwachstellen im Kernel, in Treibern und in den meisten Systemdiensten werden nicht behoben. Dazu gehören auch die, die [Dopamine und TrollStore nutzen](../DESIGN.md#vulnerabilities-used-by-dopamine-and-trollstore).
- Ein Angreifer, der bereits Code außerhalb der App-Sandbox ausführt oder root- oder Kernel-Zugriff hat, kann Hisn ausschalten.
- Im abgesicherten Modus und nach einem Neustart bis zum erneuten Jailbreak besteht kein Schutz.
- BlastDoor, der in einer Sandbox abgeschottete Prozess, der iMessages verarbeitet, lädt keine Tweaks. Hisn läuft dort also nicht.
- Der GPU-Prozess von WebKit, der wahrscheinlich den Text von Webseiten zeichnet, lädt keine Tweaks. Der Schrift-Patch (CVE-2026-86950) erreicht ihn nicht.
- Ab iOS 17 kann eine Schrift in einem SVG-Bild auch auf Stufe 4 geladen werden.
- Die Bildprüfungen laufen nicht in App-Erweiterungen, etwa in den Mitteilungs- und Teilen-Erweiterungen von WhatsApp, Telegram und Signal.
- Apps, die noch UIWebView verwenden oder eigene Bilddecoder mitbringen, sind in diesen Teilen nicht abgedeckt.
- AirDrop: Hisn patcht den Zertifikatfehler (CVE-2026-114015), aber nicht eine zweite Methode für unbekannte Absender, für die es von Apple im Dezember 2026 keinen Fix gab, und es kann nicht helfen, wenn deine AirDrop-Schlüssel bereits gestohlen wurden. Stelle AirDrop auf „Empfangen aus“, wenn du es nicht nutzt ([Details](../DESIGN.md#airdrop)).
- CVE-2023-43000, von Coruna unter iOS 16.2 bis 16.5.1 genutzt, ist nicht abgedeckt: Ab Stufe 3 gibt es nur allgemeine Härtung, die nicht gezählt wird.
- Der Scan sucht nur nach veröffentlichten Spuren. Ein Ergebnis ohne Funde beweist nicht, dass ein Gerät nie kompromittiert wurde.

Hisn wurde mit normalen und fehlerhaft aufgebauten Dateien getestet, nicht mit echten Exploits. Eine CVE gilt als nicht behoben, wenn deiner iOS-Version Apples Fix fehlt. Apple veröffentlicht nicht, seit wann es einen Fehler gibt. Siehe [wie Hisn getestet wurde](../TESTING.md).

## Kompatibilitätsberichte

Hisn verwendet private iOS-Funktionen, die sich zwischen Versionen ändern. Berichte von anderen Geräten sind deshalb willkommen, vor allem von iPads, von Geräten mit A8 bis A11 und von iOS 15.0 bis 15.3, 17, 18 und 26 ([am meisten gesucht](../VERSIONS.md#most-wanted-reports)).

1. Öffne eine Website in Safari und die App „Nachrichten“. Gehe dann zu **Einstellungen → Hisn → Hisn verbessern helfen**.
2. Prüfe den Text. Er enthält dein Gerätemodell samt Prozessor, die iOS- und die Jailbreak-Version, die Hisn-Einstellungen, Angaben dazu, was auf deinem Gerät funktioniert, und wie viele Bilder und andere Daten Hisn abgewiesen hat, aber keine App-Namen, Accounts oder Dateien. Es wird nichts automatisch gesendet.
3. Tippe auf **Weiter auf GitHub**. Ohne GitHub-Account tippst du auf **Kopieren oder teilen** und sendest den Text an [@yousef_dev921](https://x.com/yousef_dev921) auf X.

Formulare: [Kompatibilitätsbericht](https://github.com/Yousef-Dev921/Hisn/issues/new?template=version.yml) · [CVE korrigieren oder ergänzen](https://github.com/Yousef-Dev921/Hisn/issues/new?template=claim.yml) · [Problem melden](https://github.com/Yousef-Dev921/Hisn/issues/new?template=problem.yml)

## Befehlszeile

| Befehl | Wirkung |
|---|---|
| `hisnctl status` | Einstellungen und installierte Teile |
| `hisnctl level 1\|2\|3\|4` | Schutzstufe festlegen |
| `hisnctl verify` | Prüfen, ob Hisn in laufenden Apps aktiv ist |
| `hisnctl restart` | Pausierte Apps schließen, die noch alte Einstellungen verwenden |
| `hisnctl report` | Kompatibilitätsbericht für dieses Gerät |
| `hisnctl audit` | Bekannte CVEs, die diese iOS-Version nicht behebt |
| `hisnctl scan` | Nach Spuren bekannter Exploit-Ketten suchen (nur lesend) |
| `hisnctl check FILE` | Ein WebP-, TIFF- oder DNG-Bild oder eine Schrift prüfen |
| `hisnctl harden --check` | Unsichere Dateirechte, Standardpasswörter, riskante SSH-Einstellungen und Debug-Server finden |
| `hisnctl harden --fix` | Eigentümer und Rechte von Jailbreak-Dateien ändern |
| `hisnctl harden --undo` | Den alten Eigentümer und die alten Rechte wiederherstellen |
| `hisnctl disable \| enable` | Hisn aus- oder einschalten |

`status`, `audit` und `check` funktionieren ohne root, die anderen Befehle benötigen `sudo`. Die meisten Befehle unterstützen `--json`.

## Kompilieren

Du brauchst einen Mac mit Xcode, [Theos](https://theos.dev) in `~/theos`, `iPhoneOS16.5.sdk` aus [theos/sdks](https://github.com/theos/sdks) in `~/theos/sdks` und `brew install ldid xz`.

```sh
make package FINALPACKAGE=1
make test
```

## Dokumentation

| Seite | Inhalt |
|---|---|
| [CVE-Liste](../COVERAGE.md) | Jede CVE, die Hisn abdeckt oder erkennen kann, mit ihrem Status auf jeder Stufe und den Belegen |
| [Unterstützte Versionen](../VERSIONS.md) | Was unter welcher iOS-Version voraussichtlich funktioniert und welche Berichte gesucht werden |
| [Aufbau](../DESIGN.md) | Wie Hisn funktioniert |
| [Tests](../TESTING.md) | Was getestet wurde, wie, und was nicht |
| [CVE-Datenbank](../../db/README.md) | Woher die Daten stammen und die Regeln für jeden Status |
| [Einen Patch hinzufügen](../ADDING_A_FIX.md) | Wie man einen Patch oder eine Schutzfunktion hinzufügt |
| [Mitwirken](../../CONTRIBUTING.md) | Wie man hilft, kompiliert und testet |
| [Sicherheitsrichtlinie](../../SECURITY.md) | Wie du eine Schwachstelle in Hisn vertraulich meldest |
| [Änderungsprotokoll](../../CHANGELOG.md) | Was sich in jeder Version geändert hat |
| [Lizenz](../../LICENSE) | MIT |

## Danksagung

Die CVE-Daten stammen aus Apples Sicherheitshinweisen, WebKit-Commits, der KEV-Liste der CISA sowie Berichten von Google Threat Intelligence und Kaspersky. Mehrere Patches beruhen auf öffentlicher Forschung von [Calif](https://calif.io/research/airdrop) (AirDrop und Schriftdarstellung), den Autoren von BoringSSLCertFix und cve-2026-114015-fix (TLS-Zertifikate), Quarkslab (CVE-2025-24200) und jaybird1291 (CVE-2025-43200); die Prüfung des Shutdown-Logs folgt Kasperskys iShutdown-Methode. Der Brotli-Decoder in `fixes/brotli` ist von Google. Hisn und der Decoder stehen unter der [MIT-Lizenz](../../LICENSE).

<p align="center">Entwickler: <a href="https://x.com/yousef_dev921">@yousef_dev921</a></p>
<p align="center"><sub>Mit ❤️ in Saudi-Arabien gemacht</sub></p>
