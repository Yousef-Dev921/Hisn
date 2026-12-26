<p align="center"><img src="../images/icon.png" width="104" alt=""></p>
<h1 align="center">Hisn · حصن</h1>
<p align="center"><b>Schützt iPhones und iPads mit Jailbreak vor vielen bekannten iOS-Schwachstellen.</b><br>Open Source, für rootless Jailbreaks. Dateien von iOS und vom Jailbreak werden nicht verändert.</p>
<p align="center"><a href="../../README.md">English</a> · <a href="README.ar.md">العربية</a> · <a href="README.zh-Hans.md">简体中文</a> · <a href="README.zh-Hant.md">繁體中文</a> · <a href="README.es.md">Español</a> · <a href="README.fr.md">Français</a> · <b>Deutsch</b> · <a href="README.it.md">Italiano</a> · <a href="README.pt-BR.md">Português</a> · <a href="README.ru.md">Русский</a> · <a href="README.tr.md">Türkçe</a> · <a href="README.hi.md">हिन्दी</a> · <a href="README.id.md">Indonesia</a> · <a href="README.vi.md">Tiếng Việt</a> · <a href="README.ja.md">日本語</a> · <a href="README.ko.md">한국어</a></p>

<p align="center">
<picture><source media="(prefers-color-scheme: dark)" srcset="../images/home-dark.png"><img src="../images/home.png" width="200" alt="Hisn in den Einstellungen"></picture>
<picture><source media="(prefers-color-scheme: dark)" srcset="../images/setup-dark.png"><img src="../images/setup.png" width="200" alt="Persönliche Einrichtung"></picture>
<picture><source media="(prefers-color-scheme: dark)" srcset="../images/levels-dark.png"><img src="../images/levels.png" width="200" alt="Schutzstufe"></picture>
<picture><source media="(prefers-color-scheme: dark)" srcset="../images/report-dark.png"><img src="../images/report.png" width="200" alt="Schwachstellenbericht"></picture>
</p>

Ein Telefon mit Jailbreak bleibt meist auf einer alten iOS-Version. Schwachstellen, die Apple seitdem behoben hat, bleiben deshalb offen. Hisn schließt Dutzende davon und macht viele weitere schwerer ausnutzbar: in Webseiten, Nachrichten, Bildern und Verbindungen. Im Hintergrund läuft nichts dauerhaft.

> **Hisn ersetzt kein iOS-Update.** Die meisten bekannten Schwachstellen, vor allem die im Kernel, lassen sich von einem Jailbreak aus nicht beheben. Hisn sagt zu jeder CVE offen, ob es hilft.

## Was es abdeckt

| iOS | Prozessoren |
|---|---|
| **15.0 bis 17.3.1** | alle |
| **17.4 bis 18.7.1** | bis A13 |
| **26.0 bis 26.0.1** | A12 und A13 |

Das sind die Versionen, die Dopamine 3 unterstützt. Getestet auf einem iPhone 14 mit iOS 16.5; für die anderen Versionen haben wir Apples veröffentlichte Quellen verglichen. [Was auf deiner Version funktioniert](../VERSIONS.md)

| Schwachstellen, registriert im Jahr | ≤ 2021 | 2022 | 2023 | 2024 | 2025 | 2026 | Alle |
|---|---|---|---|---|---|---|---|
| CVEs in der Datenbank | <!--year:2021-->83<!----> | <!--year:2022-->287<!----> | <!--year:2023-->327<!----> | <!--year:2024-->300<!----> | <!--year:2025-->343<!----> | <!--year:2026-->865<!----> | <!--total-->2205<!----> |

## Hilfe gesucht

Bisher lief Hisn nur auf einem einzigen Gerät. Gebraucht werden vor allem Berichte von iPads, von Geräten mit A8 bis A11 und von iOS 15.0 bis 15.3, 17, 18 und 26. [Diese Berichte fehlen am meisten](../VERSIONS.md#most-wanted-reports)

1. Öffne eine Website in Safari und die App „Nachrichten“. Öffne dann **Einstellungen → Hisn → Hisn verbessern helfen**. Nach wenigen Sekunden siehst du, was auf deiner Version funktioniert.
2. Lies den Text. Hisn sendet nichts von selbst. Der Text nennt dein Gerätemodell, die iOS-Version und die Einstellungen von Hisn, aber keine Apps, Accounts oder Dateien.
3. Tippe auf **Weiter auf GitHub**. Ohne GitHub-Account tippst du auf **Kopieren oder teilen** und sendest den Text an [@yousef_dev921](https://x.com/yousef_dev921) auf X.

Zwei Berichte ohne Problem von zwei verschiedenen Personen bestätigen eine Version für eine Art von Prozessor.

[CVE korrigieren oder ergänzen](https://github.com/Yousef-Dev921/Hisn/issues/new?template=claim.yml) · [Problem melden](https://github.com/Yousef-Dev921/Hisn/issues/new?template=problem.yml) · [Korrektur hinzufügen](../ADDING_A_FIX.md)

## Vier Stufen

| | 1 Ausgewogen | 2 Verstärkt | 3 Stark | 4 Maximal |
|---|---|---|---|---|
| **Was du merkst** | Nichts auf normalen Websites | Seltene Webfunktionen fallen weg, nichts wird langsamer | Web-Apps sind etwa ein Drittel langsamer | Websites sehen einfacher aus |
| **Geschlossen** | <!--16.5:1:blocked-->41<!----> | <!--16.5:2:blocked-->66<!----> | <!--16.5:3:blocked-->79<!----> | <!--16.5:4:blocked-->83<!----> |
| **Repariert** | <!--16.5:1:repaired-->6<!----> | <!--16.5:2:repaired-->5<!----> | <!--16.5:3:repaired-->5<!----> | <!--16.5:4:repaired-->5<!----> |
| **Erschwert** | <!--16.5:1:reduced-->10<!----> | <!--16.5:2:reduced-->63<!----> | <!--16.5:3:reduced-->100<!----> | <!--16.5:4:reduced-->144<!----> |
| In echten Angriffen genutzt: geschlossen + repariert + erschwert | <!--16.5:1:xblocked-->8<!----> + <!--16.5:1:xrepaired-->4<!----> + <!--16.5:1:xreduced-->4<!----> | <!--16.5:2:xblocked-->8<!----> + <!--16.5:2:xrepaired-->4<!----> + <!--16.5:2:xreduced-->6<!----> | <!--16.5:3:xblocked-->9<!----> + <!--16.5:3:xrepaired-->4<!----> + <!--16.5:3:xreduced-->8<!----> | <!--16.5:4:xblocked-->10<!----> + <!--16.5:4:xrepaired-->4<!----> + <!--16.5:4:xreduced-->8<!----> |
| Webfunktionen, die funktionieren, von 24 getesteten | 24 | 22 | 21 | 16 |
| Speedometer 3.0 (ohne Hisn: 15.4)¹ | 15.4 | wie Stufe 1² | 10.5 | 8.8 |

Die Zahlen gelten für iOS 16.5. Für <!--16.5:open-->1639<!----> bekannte CVEs hat es keine Korrektur, <!--16.5:xopen-->37<!----> davon wurden in echten Angriffen genutzt. **Geschlossen:** Ein Angriff kann die Schwachstelle nicht erreichen. **Repariert:** Hisn behebt den Fehler selbst in Apps, Webseiten und den Systemdiensten, die es erreicht; in den übrigen bleibt er. **Erschwert:** Einem Angriff fehlt etwas, das er braucht, er findet aber vielleicht einen anderen Weg. **[Jede CVE auf jeder Stufe, und worauf die Angabe beruht](../COVERAGE.md)**

Diese Schwachstellen wurden in echten Angriffen genutzt. Hisn schließt oder repariert sie auf den meisten iOS-Versionen, die sie haben. Welche davon deine Version betreffen, zeigt der **Schwachstellenbericht** in den Einstellungen.

| In echten Angriffen genutzt | CVE |
|---|---|
| **Geschlossen** ab Stufe 1 | <!--used:1:blocked-->CVE-2022-42856, CVE-2023-23529, CVE-2023-32439, CVE-2023-37450, CVE-2023-41993, CVE-2023-42917, CVE-2024-23222, CVE-2024-44308, CVE-2025-43529, CVE-2026-125350<!----> |
| **Geschlossen** ab Stufe 3 | <!--used:3:blocked-->CVE-2022-48503, CVE-2023-32435, CVE-2023-43010<!----> |
| **Geschlossen** auf Stufe 4 | <!--used:4:blocked-->CVE-2022-2294, CVE-2023-5217<!----> |
| **Repariert** auf jeder Stufe | <!--used:1:repaired-->CVE-2022-22620, CVE-2023-32373, CVE-2025-24200, CVE-2025-43200, CVE-2026-86950, CVE-2026-111497<!----> |

<details><summary>Was jede Stufe tut</summary>

| Stufe | Ergänzt | Du verlierst |
|---|---|---|
| **1 Ausgewogen** | Korrekturen für Schwachstellen in iOS selbst: Serverzertifikate, komprimierte Webdaten, Darstellung von Buchstaben, Webanimationen, Backups, erneut gesendete iMessages, USB bei gesperrtem Telefon. Nur gängige Bildformate in Safari, Mail und Nachrichten-Apps (bis iOS 17.1). WebP-, TIFF- und DNG-Bilder werden geprüft, bevor iOS sie öffnet. Webseiten verlieren den direkten Zugriff auf die Hardware und die optimierenden JavaScript-Compiler | Aufwendige Berechnungen in Webseiten sind 2- bis 10-mal langsamer. PDF-Dateien als Bilder in Webseiten, automatische Vorschauen von Wallet-Karten in iMessage und XSLT |
| **2 Verstärkt** | Kein WebGL oder WebGPU, kein Web Audio, keine selten genutzten Webfunktionen, keine Vorschauen von 3D-Modellen, kein Wiederherstellen von Backups von einem Computer, AirDrop fragt vor jeder Datei | Einige 3D-Spiele und -Karten, Audiowerkzeuge und Ordner-Uploads auf Websites sowie die Ende-zu-Ende-Verschlüsselung mancher Anrufe im Browser. Das Wiederherstellen von einem Computer, bis du es erlaubst; Backups erstellen funktioniert weiterhin. Ein Tipp bei AirDrop-Dateien von deinen eigenen Geräten |
| **3 Stark** | Gar kein JavaScript-Compiler, kein WebAssembly | Aufwendige Berechnungen sind 4- bis 50-mal langsamer, und einige Web-Apps funktionieren nicht mehr |
| **4 Maximal** | Apples Blockierungsmodus für Webseiten (ab iOS 16), kein WebRTC. Siri, Heute-Ansicht und Suche sind aus, solange das Telefon gesperrt ist | Anrufe im Browser, Webschriften, Offline-Speicher und Uploads, die deine Datei lesen. Manche modernen Websites bleiben unvollständig. Manche Berechnungen sind bis zu 100-mal langsamer |

</details>

¹ Ohne die Teile aus Web Components, die in Apples Blockierungsmodus nicht laufen. ² Auf Stufe 2 nicht gemessen; sie nutzt dieselben Compiler wie Stufe 1.

Die **Persönliche Einrichtung** stellt höchstens zehn einfache Fragen, zum Beispiel ob du im Browser telefonierst, und wählt die Einstellungen nach deinen Antworten. Jede Schutzfunktion hat außerdem ihren eigenen Schalter unter **Erweitert**.

## Installation

1. Lade die `.deb`-Datei von der [Releases-Seite](https://github.com/Yousef-Dev921/Hisn/releases) und öffne sie in Sileo oder Zebra, oder führe `dpkg -i` als root aus.
2. Tippe in deiner Jailbreak-App einmal auf **Userspace-Neustart**, damit auch die Systemdienste die Korrekturen bekommen.
3. Öffne **Einstellungen → Hisn** und beantworte die Fragen, oder überspringe sie.

Die Seiten folgen der Sprache deines Telefons (16 Sprachen). Nach einer Änderung bietet Hisn an, im Hintergrund pausierte Apps zu schließen, damit sie beim nächsten Öffnen mit den neuen Einstellungen starten. Apps, die du gerade verwendest, bleiben immer unberührt. In einer pausierten App kann aber Text verloren gehen, den du nicht gesichert oder gesendet hast.

Wenn sich eine Website oder App falsch verhält, wähle zuerst eine niedrigere Stufe. `hisnctl disable` schaltet Hisn für jede App ab, die du danach öffnest. Stürzt Hisn selbst beim Starten dreimal ab, deaktiviert es sich, und die Einstellungen weisen dich darauf hin.

## Was es nicht kann

- Schwachstellen im Kernel, in Treibern oder in den meisten Systemdiensten beheben. Dazu gehören auch die Schwachstellen, die [Dopamine und TrollStore selbst nutzen](../DESIGN.md#flaws-that-the-jailbreak-and-trollstore-use-themselves).
- Einen Angreifer aufhalten, der das Telefon bereits kontrolliert.
- Webseiten in den wenigen alten Apps schützen, die noch Apples UIWebView verwenden, Bilddecoder, die eine App selbst mitbringt, oder irgendetwas, während das Telefon im abgesicherten Modus ist oder nach einem Neustart, bis du den Jailbreak wieder aktivierst.
- In BlastDoor arbeiten, dem abgeschotteten Prozess, in dem iOS iMessages liest.
- Beweisen, dass ein Telefon sauber ist. Die Sicherheitsprüfung sucht nur nach veröffentlichten Spuren bekannter Spionagesoftware.

Ein Beispiel für die Grenzen: Unter iOS 16.2 bis 16.5.1 kam das Spionagewerkzeug Coruna über CVE-2023-43000 herein. Hisn erschwert das ab Stufe 3, schließt es aber nicht.

Für die Tests wurde kein echter Exploit verwendet: „Geschlossen“ bedeutet, dass die Funktion mit dem fehlerhaften Code nicht mehr vorhanden war oder dass schädliche Daten abgelehnt wurden, und „Repariert“, dass der korrigierte Code an seinem Platz war. „Keine Korrektur“ heißt nicht nachweislich angreifbar, denn Apple sagt nicht, seit wann es eine Schwachstelle gibt. [Was getestet wurde, und wie](../TESTING.md)

<details><summary><b>Befehlszeile</b></summary>

```
hisnctl status            Einstellungen und installierte Teile
hisnctl level 1|2|3|4     eine Stufe wählen
hisnctl verify            ist Hisn in den geöffneten Apps wirklich aktiv?
hisnctl restart           pausierte Apps schließen, die noch alte Einstellungen nutzen
hisnctl report            was unter dieser iOS-Version funktioniert, als Text zum Senden
hisnctl audit             bekannte CVEs, die deine iOS-Version nicht behebt
hisnctl scan              nach Spuren bekannter Angriffe suchen (ändert nichts)
hisnctl check FILE        ein WebP-, TIFF- oder DNG-Bild oder eine Schrift vor dem Öffnen prüfen
hisnctl harden --check    riskante Dateirechte und SSH-Einstellungen
hisnctl disable | enable  alles aus- oder einschalten
```

`status`, `audit` und `check` laufen ohne root, alle anderen Befehle brauchen es (`sudo`). Mit `--json` geben die meisten maschinenlesbar aus.

</details>

## Bauen und mitmachen

Du brauchst einen Mac mit Xcode, [Theos](https://theos.dev) in `~/theos`, `brew install ldid xz` und `iPhoneOS16.5.sdk` aus [theos/sdks](https://github.com/theos/sdks) in `~/theos/sdks`. Danach: `make package FINALPACKAGE=1`. `make test` braucht nur Xcode und führt alle Tests aus, die auf einem Mac möglich sind.

[Mitwirken](../../CONTRIBUTING.md) · [Eine Korrektur hinzufügen](../ADDING_A_FIX.md) · [Ein Sicherheitsproblem melden](../../SECURITY.md) · [Wie Hisn funktioniert und warum](../DESIGN.md) · [Die CVE-Datenbank](../../db/README.md) · [Änderungen](../../CHANGELOG.md)

MIT-Lizenz, auch für Googles brotli-Decoder in `fixes/brotli`. Daten: Sicherheitshinweise von Apple, WebKit-Commits, die Liste ausgenutzter Schwachstellen der CISA und Googles Berichte über Coruna und DarkSword.

<p align="center">Entwickler: <a href="https://x.com/yousef_dev921">@yousef_dev921</a></p>
<p align="center"><sub>Mit ❤️ in Saudi-Arabien gemacht</sub></p>
