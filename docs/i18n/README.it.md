<p align="center"><img src="../images/icon.png" width="104" alt=""></p>
<h1 align="center">Hisn · حصن</h1>
<p align="center"><b>Protegge gli iPhone e gli iPad con jailbreak da molte falle note di iOS.</b><br>Open source, per jailbreak rootless. Nessun file di iOS o del jailbreak viene modificato.</p>
<p align="center"><a href="../../README.md">English</a> · <a href="README.ar.md">العربية</a> · <a href="README.zh-Hans.md">简体中文</a> · <a href="README.zh-Hant.md">繁體中文</a> · <a href="README.es.md">Español</a> · <a href="README.fr.md">Français</a> · <a href="README.de.md">Deutsch</a> · <b>Italiano</b> · <a href="README.pt-BR.md">Português</a> · <a href="README.ru.md">Русский</a> · <a href="README.tr.md">Türkçe</a> · <a href="README.hi.md">हिन्दी</a> · <a href="README.id.md">Indonesia</a> · <a href="README.vi.md">Tiếng Việt</a> · <a href="README.ja.md">日本語</a> · <a href="README.ko.md">한국어</a></p>

<p align="center">
<picture><source media="(prefers-color-scheme: dark)" srcset="../images/home-dark.png"><img src="../images/home.png" width="200" alt="Hisn in Impostazioni"></picture>
<picture><source media="(prefers-color-scheme: dark)" srcset="../images/setup-dark.png"><img src="../images/setup.png" width="200" alt="Configurazione personale"></picture>
<picture><source media="(prefers-color-scheme: dark)" srcset="../images/levels-dark.png"><img src="../images/levels.png" width="200" alt="Livello di protezione"></picture>
<picture><source media="(prefers-color-scheme: dark)" srcset="../images/report-dark.png"><img src="../images/report.png" width="200" alt="Rapporto vulnerabilità"></picture>
</p>

Un telefono con jailbreak di solito resta a una vecchia versione di iOS, quindi le falle che Apple ha corretto nel frattempo restano aperte. Hisn ne chiude decine e ne rende molte altre più difficili da sfruttare: nelle pagine web, nei messaggi, nelle immagini e nelle connessioni. Nulla resta in esecuzione in background.

> **Hisn non sostituisce un aggiornamento di iOS.** La maggior parte delle falle note, soprattutto quelle del kernel, non si può correggere da un jailbreak. Per ogni CVE, Hisn dice chiaramente se è d’aiuto.

## Cosa copre

| iOS | Processori |
|---|---|
| **Da 15.0 a 17.3.1** | tutti |
| **Da 17.4 a 18.7.1** | fino all’A13 |
| **Da 26.0 a 26.0.1** | A12 e A13 |

Sono le versioni supportate da Dopamine 3. Provato su un iPhone 14 con iOS 16.5; per le altre versioni abbiamo confrontato i sorgenti pubblicati da Apple. [Cosa funziona sulla tua versione](../VERSIONS.md)

| Falle registrate nel | ≤ 2021 | 2022 | 2023 | 2024 | 2025 | 2026 | Totale |
|---|---|---|---|---|---|---|---|
| CVE nel database | <!--year:2021-->83<!----> | <!--year:2022-->287<!----> | <!--year:2023-->327<!----> | <!--year:2024-->300<!----> | <!--year:2025-->343<!----> | <!--year:2026-->865<!----> | <!--total-->2205<!----> |

## Serve il tuo aiuto

Finora Hisn ha funzionato su un solo dispositivo. Servono soprattutto rapporti da iPad, da processori da A8 ad A11 e da iOS 15.0-15.3, 17, 18 e 26. [I rapporti più richiesti](../VERSIONS.md#most-wanted-reports)

1. Apri un sito web in Safari e apri Messaggi. Poi apri **Impostazioni → Hisn → Aiuta a migliorare Hisn**. In pochi secondi vedi cosa funziona sulla tua versione.
2. Leggi il testo. Hisn non invia nulla da solo. Il testo indica il modello del dispositivo, la versione di iOS e le impostazioni di Hisn, ma nessuna app, nessun account e nessun file.
3. Tocca **Continua su GitHub**. Se non hai un account GitHub, tocca **Copia o condividi** e invia il testo a [@yousef_dev921](https://x.com/yousef_dev921) su X.

Due rapporti senza problemi, di due persone diverse, confermano una versione per un tipo di processore.

[Correggere o aggiungere una CVE](https://github.com/Yousef-Dev921/Hisn/issues/new?template=claim.yml) · [Segnalare un problema](https://github.com/Yousef-Dev921/Hisn/issues/new?template=problem.yml) · [Aggiungere una correzione](../ADDING_A_FIX.md)

## Quattro livelli

| | 1 Bilanciato | 2 Rafforzato | 3 Forte | 4 Massimo |
|---|---|---|---|---|
| **Cosa noti** | Nulla sui siti comuni | Si fermano funzioni web rare, nessun rallentamento | Le app web sono circa un terzo più lente | I siti web hanno un aspetto più semplice |
| **Chiusa** | <!--16.5:1:blocked-->41<!----> | <!--16.5:2:blocked-->66<!----> | <!--16.5:3:blocked-->79<!----> | <!--16.5:4:blocked-->83<!----> |
| **Riparata** | <!--16.5:1:repaired-->6<!----> | <!--16.5:2:repaired-->5<!----> | <!--16.5:3:repaired-->5<!----> | <!--16.5:4:repaired-->5<!----> |
| **Ostacolata** | <!--16.5:1:reduced-->10<!----> | <!--16.5:2:reduced-->63<!----> | <!--16.5:3:reduced-->100<!----> | <!--16.5:4:reduced-->144<!----> |
| Usate in attacchi reali: chiuse + riparate + ostacolate | <!--16.5:1:xblocked-->8<!----> + <!--16.5:1:xrepaired-->4<!----> + <!--16.5:1:xreduced-->4<!----> | <!--16.5:2:xblocked-->8<!----> + <!--16.5:2:xrepaired-->4<!----> + <!--16.5:2:xreduced-->6<!----> | <!--16.5:3:xblocked-->9<!----> + <!--16.5:3:xrepaired-->4<!----> + <!--16.5:3:xreduced-->8<!----> | <!--16.5:4:xblocked-->10<!----> + <!--16.5:4:xrepaired-->4<!----> + <!--16.5:4:xreduced-->8<!----> |
| Funzioni web disponibili, su 24 provate | 24 | 22 | 21 | 16 |
| Speedometer 3.0 (senza Hisn: 15.4)¹ | 15.4 | come il livello 1² | 10.5 | 8.8 |

I numeri valgono per iOS 16.5, che non ha una correzione per <!--16.5:open-->1639<!----> CVE note, <!--16.5:xopen-->37<!----> delle quali usate in attacchi reali. **Chiusa:** un attacco non può raggiungere la falla. **Riparata:** Hisn corregge l’errore stesso nelle app, nelle pagine web e nei servizi di sistema che può raggiungere; negli altri rimane. **Ostacolata:** all’attacco manca qualcosa di necessario, ma potrebbe trovare un’altra strada. **[Ogni CVE a ogni livello, e su cosa si basa l’affermazione](../COVERAGE.md)**

Queste falle sono state usate in attacchi reali. Hisn le chiude o le ripara sulla maggior parte delle versioni di iOS che le contengono; il **Rapporto vulnerabilità** in Impostazioni mostra quali riguardano la tua.

| Usate in attacchi reali | CVE |
|---|---|
| **Chiusa** dal livello 1 | <!--used:1:blocked-->CVE-2022-42856, CVE-2023-23529, CVE-2023-32439, CVE-2023-37450, CVE-2023-41993, CVE-2023-42917, CVE-2024-23222, CVE-2024-44308, CVE-2025-43529, CVE-2026-125350<!----> |
| **Chiusa** dal livello 3 | <!--used:3:blocked-->CVE-2022-48503, CVE-2023-32435, CVE-2023-43010<!----> |
| **Chiusa** al livello 4 | <!--used:4:blocked-->CVE-2022-2294, CVE-2023-5217<!----> |
| **Riparata** a ogni livello | <!--used:1:repaired-->CVE-2022-22620, CVE-2023-32373, CVE-2025-24200, CVE-2025-43200, CVE-2026-86950, CVE-2026-111497<!----> |

<details><summary>Cosa fa ogni livello</summary>

| Livello | Cosa aggiunge | Cosa perdi |
|---|---|---|
| **1 Bilanciato** | Correzioni per falle di iOS stesso: certificati dei server, dati web compressi, disegno delle lettere, animazioni web, backup, iMessage reinviati, USB a telefono bloccato. Solo formati di immagine comuni in Safari, Mail e nelle app di messaggistica (fino a iOS 17.1). Le immagini WebP, TIFF e DNG vengono controllate prima che iOS le apra. Le pagine web perdono l’accesso diretto all’hardware e i compilatori JavaScript ottimizzanti | I calcoli pesanti nelle pagine web sono da 2 a 10 volte più lenti. I file PDF come immagini nelle pagine web, le anteprime automatiche dei biglietti di Wallet in iMessage e XSLT |
| **2 Rafforzato** | Niente WebGL o WebGPU, niente Web Audio, niente funzioni web poco usate, niente anteprime dei modelli 3D, niente ripristino di backup da un computer, AirDrop chiede prima di ogni file | Alcuni giochi e mappe 3D, strumenti audio e caricamenti di cartelle sui siti web, e la crittografia end-to-end in alcune chiamate nel browser. Il ripristino da un computer, finché non lo consenti; puoi comunque eseguire i backup. Un tocco per i file AirDrop dai tuoi dispositivi |
| **3 Forte** | Nessun compilatore JavaScript, niente WebAssembly | I calcoli pesanti sono da 4 a 50 volte più lenti e alcune app web smettono di funzionare |
| **4 Massimo** | La modalità di isolamento di Apple per le pagine web (iOS 16 o successivo), niente WebRTC. Siri, vista Oggi e ricerca sono disattivate finché il telefono è bloccato | Le chiamate nel browser, i font web, l’archiviazione offline e i caricamenti che leggono il tuo file. Alcuni siti moderni restano incompleti. Alcuni calcoli sono fino a 100 volte più lenti |

</details>

¹ Senza le parti fatte di componenti web, che non funzionano nella modalità di isolamento di Apple. ² Non misurato al livello 2, che usa gli stessi compilatori del livello 1.

La **Configurazione personale** fa al massimo dieci domande semplici, per esempio se fai chiamate nel browser, e sceglie le impostazioni in base alle tue risposte. Ogni protezione ha anche il suo interruttore in **Avanzate**.

## Installazione

1. Scarica il file `.deb` dalla pagina [Releases](https://github.com/Yousef-Dev921/Hisn/releases) e aprilo in Sileo o Zebra, oppure esegui `dpkg -i` come root.
2. Nella tua app di jailbreak, tocca una volta **Riavvia Userspace**, così anche i servizi di sistema ricevono le correzioni.
3. Apri **Impostazioni → Hisn** e rispondi alle domande, oppure saltale.

Le pagine seguono la lingua del tuo telefono (16 lingue). Dopo una modifica, Hisn propone di chiudere le app in pausa in background, così si avviano con le nuove impostazioni quando le apri. Le app in uso non vengono mai toccate. In un’app in pausa può però andare perso il testo che non hai salvato o inviato.

Se un sito o un’app si comporta male, scegli prima un livello più basso. `hisnctl disable` disattiva Hisn per ogni app che apri da quel momento. Se Hisn stesso si chiude in modo anomalo tre volte all’avvio, si disattiva e Impostazioni te lo segnala.

## Cosa non può fare

- Correggere le falle del kernel, dei driver o della maggior parte dei servizi di sistema. Tra queste ci sono le falle che [usano gli stessi Dopamine e TrollStore](../DESIGN.md#flaws-that-the-jailbreak-and-trollstore-use-themselves).
- Fermare un aggressore che controlla già il telefono.
- Proteggere le pagine web nelle poche vecchie app che usano ancora UIWebView di Apple, i decodificatori di immagini che un’app porta con sé, né qualsiasi cosa mentre il telefono è in modalità sicura o, dopo un riavvio, finché non riattivi il jailbreak.
- Agire dentro BlastDoor, il processo isolato in cui iOS legge gli iMessage.
- Dimostrare che un telefono è pulito. Il controllo di sicurezza cerca solo le tracce pubblicate di spyware noti.

Un esempio dei limiti: su iOS da 16.2 a 16.5.1 il kit spia Coruna entrava da CVE-2023-43000. Hisn ostacola questa falla dal livello 3 in su, ma non la chiude.

Per le prove non è stato usato alcun exploit reale: “chiusa” significa che la funzione con il codice difettoso non c’era più o che dei dati dannosi sono stati rifiutati, e “riparata” che il codice corretto era al suo posto. “Nessuna correzione” non vuol dire vulnerabilità dimostrata, perché Apple non dice quando è comparsa una falla. [Cosa è stato provato, e come](../TESTING.md)

<details><summary><b>Riga di comando</b></summary>

```
hisnctl status            impostazioni e parti installate
hisnctl level 1|2|3|4     scegli un livello
hisnctl verify            Hisn è davvero attivo nelle app aperte?
hisnctl restart           chiudi le app in pausa che usano ancora le vecchie impostazioni
hisnctl report            cosa funziona su questa versione di iOS, come testo da inviare
hisnctl audit             CVE note che la tua versione di iOS non corregge
hisnctl scan              cerca tracce di attacchi noti (non modifica nulla)
hisnctl check FILE        controlla un’immagine WebP, TIFF o DNG o un font prima di aprirlo
hisnctl harden --check    permessi dei file rischiosi e impostazioni SSH
hisnctl disable | enable  disattiva o riattiva tutto
```

`status`, `audit` e `check` funzionano senza root; gli altri comandi lo richiedono (`sudo`). Con `--json` quasi tutti producono un output leggibile da una macchina.

</details>

## Compilare e partecipare

Servono un Mac con Xcode, [Theos](https://theos.dev) in `~/theos`, `brew install ldid xz` e `iPhoneOS16.5.sdk` da [theos/sdks](https://github.com/theos/sdks) in `~/theos/sdks`. Poi esegui `make package FINALPACKAGE=1`. A `make test` basta Xcode: esegue tutte le prove che un Mac può fare.

[Come contribuire](../../CONTRIBUTING.md) · [Aggiungere una correzione](../ADDING_A_FIX.md) · [Segnalare un problema di sicurezza](../../SECURITY.md) · [Come funziona Hisn e perché](../DESIGN.md) · [Il database delle CVE](../../db/README.md) · [Modifiche](../../CHANGELOG.md)

Licenza MIT, anche per il decoder brotli di Google in `fixes/brotli`. Dati: avvisi di sicurezza di Apple, commit di WebKit, l’elenco di CISA delle falle sfruttate e i rapporti di Google su Coruna e DarkSword.

<p align="center">Sviluppatore: <a href="https://x.com/yousef_dev921">@yousef_dev921</a></p>
<p align="center"><sub>Fatto con ❤️ in Arabia Saudita</sub></p>
