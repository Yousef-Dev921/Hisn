<p align="center"><img src="../images/icon.png" width="104" alt=""></p>
<h1 align="center">Hisn · حصن</h1>
<p align="center"><b>Un tweak di sicurezza per i jailbreak rootless:<br>patch e mitigazioni per vulnerabilità note di iOS.</b><br>iPhone e iPad · iOS da 15.0 a 18.7.1 e da 26.0 a 26.0.1</p>
<p align="center"><a href="#installazione"><b>Installa</b></a> · <a href="#funzioni">Funzioni</a> · <a href="#livelli-di-protezione">Livelli di protezione</a> · <a href="#limitazioni">Limitazioni</a> · <a href="../COVERAGE.md">Elenco delle CVE</a> · <a href="#documentazione">Documentazione</a></p>
<p align="center"><sub><a href="../../README.md">English</a> · <a href="README.ar.md">العربية</a> · <a href="README.zh-Hans.md">简体中文</a> · <a href="README.zh-Hant.md">繁體中文</a> · <a href="README.es.md">Español</a> · <a href="README.fr.md">Français</a> · <a href="README.de.md">Deutsch</a> · <b>Italiano</b> · <a href="README.pt-BR.md">Português (Brasil)</a> · <a href="README.ru.md">Русский</a> · <a href="README.tr.md">Türkçe</a> · <a href="README.hi.md">हिन्दी</a> · <a href="README.id.md">Bahasa Indonesia</a> · <a href="README.vi.md">Tiếng Việt</a> · <a href="README.ja.md">日本語</a> · <a href="README.ko.md">한국어</a></sub></p>

I dispositivi con jailbreak di solito restano a una vecchia versione di iOS, in cui rimangono aperte vulnerabilità che Apple ha corretto in seguito. Hisn protegge le parti di iOS che gestiscono dati non attendibili: WebKit, decodifica delle immagini, iMessage, TLS, AirDrop e backup.

Ecco quante CVE copre Hisn nell’insieme delle versioni di iOS supportate e dei livelli di protezione:

<div align="center">

| CVE coperte | Bloccate o patchate | Coperte e sfruttate attivamente |
|:---:|:---:|:---:|
| **<!--covered-->188<!---->** | **<!--stopped-->149<!---->** | **<!--xcovered-->28<!---->** |

</div>

Le CVE coperte che non sono né bloccate né patchate sono mitigate.

Quando Hisn si limita a disattivare una funzione o un compilatore e nulla dimostra che questo incida su una CVE, si tratta di rafforzamento generale: non è conteggiata come coperta.

> [!IMPORTANT]
> Hisn non sostituisce gli aggiornamenti di iOS. Le vulnerabilità del kernel e la maggior parte dei bug nei servizi di sistema non si possono correggere da un tweak.

## Funzioni

Quattro livelli di protezione, da nessun cambiamento percepibile nell’uso normale alla modalità di isolamento di Apple per le pagine web. Ogni protezione ha anche il suo interruttore.

| Ambito | Cosa fa Hisn |
|---|---|
| **Rafforzamento di WebKit** | Compilatori JIT ottimizzanti disattivati a ogni livello, JIT completamente disattivato dal livello 3, e WebGL, Web Audio, WebRTC, XSLT e altre funzioni disattivate a seconda del livello |
| **Patch** | Patch in memoria per vulnerabilità nelle librerie di Apple, come certificati TLS (CVE-2026-114015), Brotli (CVE-2026-111497), rendering dei font (CVE-2026-86950) e iMessage (CVE-2025-43200). Di queste, solo quella TLS è conteggiata come «patchata»; le altre sono conteggiate come mitigazioni, e quella per iMessage si basa su un’analisi esterna della correzione di Apple. |
| **Immagini** | Nelle pagine web, in Mail, Messaggi, WhatsApp, Telegram e Signal, i file WebP, TIFF e DNG vengono controllati prima che iOS li decodifichi. Fino a iOS 17.1, lì si aprono solo i formati di immagine comuni |
| **Rapporto vulnerabilità** | Un rapporto con lo stato di ogni CVE che la tua versione di iOS non corregge, da un database di <!--total-->2205<!----> CVE tratte dagli avvisi di sicurezza di Apple, per lo più dal 2021 in poi |
| **Scansione di sicurezza** | Una scansione che cerca le tracce pubblicate dell’exploit kit Coruna e della catena di exploit DarkSword, password predefinite, impostazioni SSH e permessi dei file |

- Nessun daemon sempre in esecuzione e nessuna modifica ai file di sistema di iOS.
- Proprietario e permessi dei file del jailbreak cambiano solo se esegui `sudo hisnctl harden --fix` (`--undo` li ripristina).
- Alcune protezioni cambiano impostazioni proprie di iOS, e rimuovendo Hisn tornano come prima.
- Il livello 1 ottiene lo stesso punteggio Speedometer 3.0 di un dispositivo senza Hisn.
- Impostazioni in 16 lingue e `hisnctl` per la riga di comando.

## Versioni supportate

| iOS | Processori |
|---|---|
| Da 15.0 a 17.3.1 | tutti |
| Da 17.4 a 18.7.1 | fino all’A13 |
| Da 26.0 a 26.0.1 | A12 e A13 |

Sono le versioni supportate da Dopamine 3. Hisn è stato testato su un iPhone 14 con iOS 16.5 e Dopamine 3.0.13; altri jailbreak, come palera1n (rootless) e RootHide, non sono stati testati. Il supporto per le altre versioni si basa sui sorgenti di WebKit e sugli SDK pubblicati da Apple; vedi [cosa dovrebbe funzionare su ciascuna versione](../VERSIONS.md).

## Installazione

Hisn richiede un jailbreak rootless con ElleKit e PreferenceLoader.

1. Scarica il `.deb` dall’[ultima release](https://github.com/Yousef-Dev921/Hisn/releases/latest) e installalo con Sileo o Zebra, oppure esegui `dpkg -i` come root.
2. Tocca **Riavvia Userspace** nella tua app di jailbreak, così anche i servizi di sistema in esecuzione ricevono le patch.
3. Apri **Impostazioni → Hisn** e scegli un livello, oppure lascia che la **Configurazione rapida** scelga le impostazioni con un massimo di 10 domande.

Dopo una modifica, le app aperte vanno chiuse e riaperte. Hisn può chiudere per te quelle sospese in background.

### Risoluzione dei problemi

- Se un sito o un’app smette di funzionare, scegli un livello più basso o disattiva una singola protezione in **Avanzate**.
- `sudo hisnctl disable` disattiva Hisn; nelle app già aperte resta attivo finché non vengono riaperte.
- Hisn si disattiva da solo se il suo avvio provoca tre crash nell’arco di 24 ore.
- I crash delle app dell’App Store e di quelle installate tramite sideloading (tranne WhatsApp, Telegram e Signal) non contano, così che un’app non possa disattivare la protezione; se una di queste app non si apre più, disattiva **Protezione** in **Impostazioni → Hisn** o esegui `sudo hisnctl disable`.

### Disinstallazione

Rimuovi Hisn in Sileo o Zebra, poi riavvia lo userspace. La rimozione ripristina anche le impostazioni di iOS che Hisn aveva modificato. Se hai eseguito `hisnctl harden --fix` e rivuoi i vecchi permessi dei file, esegui `sudo hisnctl harden --undo` prima di rimuovere Hisn.

> [!WARNING]
> Rimuovi Hisn prima di rimuovere il jailbreak. Altrimenti il livello 4 lascia attiva la modalità di isolamento per le pagine web e disattivati Siri, la vista Oggi e la ricerca nella schermata di blocco, e dal livello 2 AirDrop continua a chiedere conferma prima di ogni file.

## Livelli di protezione

| | 1 Bilanciato | 2 Rafforzato | 3 Forte | 4 Massimo |
|---|---|---|---|---|
| Cambiamento percepibile | Nessuno sui siti comuni | 3D e strumenti audio dei siti web disattivati, AirDrop chiede sempre conferma, niente ripristino da computer | App web circa il 30% più lente | I siti web hanno un aspetto più semplice |
| CVE bloccate | <!--16.5:1:blocked-->42<!----> | <!--16.5:2:blocked-->64<!----> | <!--16.5:3:blocked-->76<!----> | <!--16.5:4:blocked-->80<!----> |
| CVE patchate | <!--16.5:1:repaired-->1<!----> | <!--16.5:2:repaired-->1<!----> | <!--16.5:3:repaired-->1<!----> | <!--16.5:4:repaired-->1<!----> |
| CVE mitigate | <!--16.5:1:reduced-->14<!----> | <!--16.5:2:reduced-->20<!----> | <!--16.5:3:reduced-->21<!----> | <!--16.5:4:reduced-->34<!----> |
| Con sfruttamento attivo: bloccate + patchate + mitigate | <!--16.5:1:xblocked-->8<!----> + <!--16.5:1:xrepaired-->0<!----> + <!--16.5:1:xreduced-->8<!----> | <!--16.5:2:xblocked-->8<!----> + <!--16.5:2:xrepaired-->0<!----> + <!--16.5:2:xreduced-->9<!----> | <!--16.5:3:xblocked-->8<!----> + <!--16.5:3:xrepaired-->0<!----> + <!--16.5:3:xreduced-->10<!----> | <!--16.5:4:xblocked-->9<!----> + <!--16.5:4:xrepaired-->0<!----> + <!--16.5:4:xreduced-->11<!----> |
| CVE con solo rafforzamento generale (non conteggiate) | <!--16.5:1:general-->0<!----> | <!--16.5:2:general-->37<!----> | <!--16.5:3:general-->73<!----> | <!--16.5:4:general-->90<!----> |
| Funzioni web funzionanti, su 24 testate | 24 | 22 | 21 | 16 |
| Speedometer 3.0 (15.4 senza Hisn)¹ | 15.4 | stesso JIT del livello 1 | 10.5 | 8.8 |

I conteggi valgono per iOS 16.5, che non ha la correzione di Apple per <!--16.5:open-->1642<!----> CVE note, <!--16.5:xopen-->38<!----> delle quali sfruttate attivamente.

¹ Senza i sottotest che usano componenti web, che non funzionano nella modalità di isolamento.

<details><summary><b>Cosa cambia a ogni livello</b></summary>

| Livello | Protezione | Svantaggi |
|---|---|---|
| 1 Bilanciato | Tutte le patch. Compilatori JIT ottimizzanti disattivati. Solo formati di immagine comuni (fino a iOS 17.1), con controllo di WebP, TIFF e DNG. Nessun accesso a IOKit per le pagine web (iOS 16 e successivi). Niente XSLT | I calcoli pesanti nelle pagine web sono da 2 a 10 volte più lenti. Niente file PDF come immagini nelle pagine web (iOS 16 e successivi), niente anteprime automatiche di biglietti di Wallet, quadranti e ordini in iMessage. Alcune vecchie pagine XML perdono la formattazione (XSLT) |
| 2 Rafforzato | WebGL, WebGPU, Web Audio e funzioni web poco usate disattivati. Niente anteprime dei modelli 3D (USDZ, Reality). Niente ripristino di backup da un computer. AirDrop chiede conferma prima di ogni file | Alcuni giochi 3D, mappe, strumenti audio e caricamenti di cartelle sui siti web non funzionano, e alcune chiamate nel browser non hanno la crittografia end-to-end. Il ripristino va prima consentito; puoi comunque eseguire i backup |
| 3 Forte | JIT e WebAssembly disattivati | I calcoli pesanti sono da 4 a 50 volte più lenti, e alcune app web non funzionano |
| 4 Massimo | La modalità di isolamento di Apple per le pagine web (iOS 16 e successivi). WebRTC disattivato. Niente Siri, vista Oggi o ricerca a dispositivo bloccato | Niente chiamate nel browser, la maggior parte dei font web non viene caricata, niente archiviazione offline, alcuni caricamenti di file non funzionano. Le formule matematiche appaiono come testo semplice, e i formati video e immagine meno comuni non vengono caricati. Alcuni siti moderni appaiono incompleti. Alcuni calcoli sono fino a 100 volte più lenti |

</details>

### Cosa significano gli stati

| Stato | Significato |
|---|---|
| Bloccata | Il codice vulnerabile non è raggiungibile attraverso il percorso di attacco coperto da Hisn, oppure i dati malformati vengono rifiutati prima di arrivarci |
| Patchata | Hisn corregge il bug in memoria, nelle app, nelle pagine web e nella maggior parte dei servizi di sistema. I servizi che non caricano tweak restano vulnerabili |
| Mitigata | Più difficile da attaccare, non corretta. Hisn chiude una via verso il bug, o rimuove qualcosa di cui un attacco al bug ha bisogno, e qualcosa di noto su questa CVE dimostra che ciò conta. Un attacco può ancora riuscire |
| Rafforzamento generale | Hisn ha disattivato una funzione o un compilatore, ma nulla dimostra che questo faccia differenza per questo bug. Non è conteggiata come mitigata né coperta: considera la CVE aperta |

Disattivare i componenti può proteggere anche da bug al loro interno non ancora pubblici. L’[elenco delle CVE](../COVERAGE.md) riporta ogni CVE che Hisn copre o può rilevare, con il suo stato a ogni livello e le prove su cui si basa, e quelle sfruttate attivamente che non copre su iOS 16.5. `hisnctl audit --all` elenca ogni CVE che la tua versione di iOS non corregge. [NOT_COVERED.md](../NOT_COVERED.md) elenca le CVE che Hisn non copre in nessuna versione di iOS; quelle che copre solo in alcune versioni non vi compaiono.

<details><summary><b>Parti di iOS con il maggior numero di CVE coperte, considerando tutte le versioni supportate</b></summary>

*Apple di solito indica solo "WebKit"; le funzioni nominate qui sono dedotte da Hisn dalle correzioni, non dichiarate da Apple.*

<!--parts-->

| Componente | Protezione (Livello) | CVE |
|---|---|---|
| **Compilatori JIT ottimizzanti**<br>Trasformano il codice più usato dei siti web in codice macchina molto veloce. | JIT di JavaScript: Solo Baseline (1) | Bloccata: 57, Mitigata: 2 |
| **WebAssembly**<br>Esegue codice compilato ad alta velocità sui siti web, per esempio nei giochi. | JIT di JavaScript: Disattivato (3) | Bloccata: 32 |
| **WebGL**<br>Disegna grafica 3D sui siti web, per esempio in giochi e mappe. | Disattivato: Grafica 3D (2)<br>Spazio colore di WebGL (1)<br>Modalità di isolamento per le pagine web (4) | Bloccata: 11, Mitigata: 3 |
| **Siri**<br>Ascolta le richieste vocali, risponde alle domande e controlla le app. | Niente Siri o vista Oggi se bloccato (4) | Mitigata: 13 |
| **Web Audio**<br>Crea e modifica suoni sui siti web, per esempio in giochi e strumenti per la musica. | Disattivato: Elaborazione audio (2) | Bloccata: 9 |
| **XSLT**<br>Formatta pagine XML, per esempio su vecchi siti web e in alcuni feed RSS. | Disattivato: Pagine XML formattate (1) | Bloccata: 7, Mitigata: 1 |
| **WebGPU**<br>Permette ai siti web di usare il chip grafico per grafica 3D e calcoli. | Disattivato: Grafica 3D (2) | Bloccata: 7 |
| **WebRTC**<br>Rende possibili le chiamate vocali e video nel browser. | Disattivato: Chiamate nel browser (4)<br>Disattivato: Funzioni web poco usate (2) | Bloccata: 5, Mitigata: 1 |

<!--/parts-->

</details>

<details><summary><b>CVE sfruttate attivamente che Hisn blocca o patcha</b></summary>

Nelle versioni supportate. Il **Rapporto vulnerabilità** in Impostazioni mostra quelle che riguardano la tua.

| Stato | CVE |
|---|---|
| Bloccata dal livello 1 | <!--used:1:blocked-->CVE-2022-42856, CVE-2023-23529, CVE-2023-32439, CVE-2023-37450, CVE-2023-41993, CVE-2023-42917, CVE-2024-23222, CVE-2024-44308, CVE-2025-43529, CVE-2026-125350<!----> |
| Bloccata dal livello 3 | <!--used:3:blocked-->CVE-2022-48503, CVE-2023-32435<!----> |
| Bloccata al livello 4 | <!--used:4:blocked-->CVE-2022-2294, CVE-2023-5217<!----> |
| Patchata a ogni livello | <!--used:1:repaired-->CVE-2022-22620, CVE-2023-32373<!----> |

</details>

## Limitazioni

- Le vulnerabilità del kernel, dei driver e della maggior parte dei servizi di sistema non vengono corrette. Tra queste ci sono quelle [usate da Dopamine e TrollStore](../DESIGN.md#vulnerabilities-used-by-dopamine-and-trollstore).
- Un aggressore che esegue già codice fuori dalla sandbox delle app, o che ha accesso root o accesso al kernel, può disattivare Hisn.
- Non c’è protezione in modalità sicura né, dopo un riavvio, finché non esegui di nuovo il jailbreak.
- BlastDoor, il processo in sandbox che analizza gli iMessage, non carica tweak, quindi Hisn non è attivo al suo interno.
- Il processo GPU di WebKit, che probabilmente disegna il testo delle pagine web, non carica tweak. La patch dei font (CVE-2026-86950) non lo raggiunge.
- Da iOS 17 in poi, un font dentro un’immagine SVG può essere caricato anche al livello 4.
- I controlli sulle immagini non vengono eseguiti nelle estensioni delle app, per esempio le estensioni di notifica e di condivisione di WhatsApp, Telegram e Signal.
- Le app che usano ancora UIWebView o che includono propri decodificatori di immagini non sono coperte in quelle parti.
- AirDrop: Hisn applica la patch al bug dei certificati (CVE-2026-114015), ma non a un secondo metodo per mittenti sconosciuti per il quale a dicembre 2026 non c’era una correzione di Apple, e non può aiutare se le tue chiavi AirDrop sono già state rubate. Quando non usi AirDrop, impostalo su «Ricezione non attiva» ([dettagli](../DESIGN.md#airdrop)).
- CVE-2023-43000, usata da Coruna su iOS da 16.2 a 16.5.1, non è coperta: dal livello 3 c’è solo un rafforzamento generale, che non è conteggiato.
- La scansione cerca solo tracce pubblicate. Un risultato pulito non dimostra che un dispositivo non sia mai stato compromesso.

Hisn è stato testato con file normali e malformati, non con exploit reali. Una CVE conta come non corretta se la tua versione di iOS non ha la correzione di Apple; Apple non pubblica quando un bug è stato introdotto. Vedi [come è stato testato Hisn](../TESTING.md).

## Rapporti di compatibilità

Hisn usa funzioni private di iOS che cambiano da una versione all’altra, quindi i rapporti da altri dispositivi sono benvenuti, soprattutto da iPad, da dispositivi con processore da A8 ad A11 e da iOS 15.0-15.3, 17, 18 e 26 ([i più richiesti](../VERSIONS.md#most-wanted-reports)).

1. Apri un sito web in Safari e apri Messaggi, poi vai in **Impostazioni → Hisn → Aiuta a migliorare Hisn**.
2. Controlla il testo. Contiene il modello e il processore del dispositivo, le versioni di iOS e del jailbreak, le impostazioni di Hisn, cosa funziona sul tuo dispositivo e quante immagini e altri dati Hisn ha rifiutato, ma nessun account, nessun file e nessun nome di app. Nulla viene inviato automaticamente.
3. Tocca **Continua su GitHub**. Se non hai un account GitHub, tocca **Copia o condividi** e invia il testo a [@yousef_dev921](https://x.com/yousef_dev921) su X.

Moduli: [Rapporto di compatibilità](https://github.com/Yousef-Dev921/Hisn/issues/new?template=version.yml) · [Correggi o aggiungi una CVE](https://github.com/Yousef-Dev921/Hisn/issues/new?template=claim.yml) · [Segnala un problema](https://github.com/Yousef-Dev921/Hisn/issues/new?template=problem.yml)

## Riga di comando

| Comando | Cosa fa |
|---|---|
| `hisnctl status` | Impostazioni e parti installate |
| `hisnctl level 1\|2\|3\|4` | Imposta il livello di protezione |
| `hisnctl verify` | Controlla che Hisn sia attivo nelle app in esecuzione |
| `hisnctl restart` | Chiudi le app sospese che usano ancora le vecchie impostazioni |
| `hisnctl report` | Rapporto di compatibilità per questo dispositivo |
| `hisnctl audit` | CVE note che questa versione di iOS non corregge |
| `hisnctl scan` | Cerca tracce di catene di exploit note (sola lettura) |
| `hisnctl check FILE` | Controlla un’immagine WebP, TIFF o DNG o un font |
| `hisnctl harden --check` | Trova permessi dei file non sicuri, password predefinite, impostazioni SSH rischiose e server di debug |
| `hisnctl harden --fix` | Cambia proprietario e permessi dei file del jailbreak |
| `hisnctl harden --undo` | Ripristina il proprietario e i permessi precedenti |
| `hisnctl disable \| enable` | Disattiva o attiva Hisn |

`status`, `audit` e `check` funzionano senza root; gli altri comandi richiedono `sudo`. La maggior parte dei comandi supporta `--json`.

## Compilazione

Servono un Mac con Xcode, [Theos](https://theos.dev) in `~/theos`, `iPhoneOS16.5.sdk` da [theos/sdks](https://github.com/theos/sdks) in `~/theos/sdks` e `brew install ldid xz`.

```sh
make package FINALPACKAGE=1
make test
```

## Documentazione

| Pagina | Contenuto |
|---|---|
| [Elenco delle CVE](../COVERAGE.md) | Ogni CVE che Hisn copre o può rilevare, con il suo stato a ogni livello e le prove su cui si basa |
| [Versioni supportate](../VERSIONS.md) | Cosa dovrebbe funzionare su ogni versione di iOS e quali rapporti servono |
| [Progettazione](../DESIGN.md) | Come funziona Hisn |
| [Test](../TESTING.md) | Cosa è stato testato, come, e cosa no |
| [Database delle CVE](../../db/README.md) | Da dove vengono i dati e le regole di ogni stato |
| [Aggiungere una patch](../ADDING_A_FIX.md) | Come aggiungere una patch o una protezione |
| [Come contribuire](../../CONTRIBUTING.md) | Come aiutare, compilare e testare |
| [Politica di sicurezza](../../SECURITY.md) | Come segnalare in privato una vulnerabilità di Hisn |
| [Registro delle modifiche](../../CHANGELOG.md) | Cosa è cambiato in ogni versione |
| [Licenza](../../LICENSE) | MIT |

## Crediti

I dati sulle CVE provengono dagli avvisi di sicurezza di Apple, dai commit di WebKit, dall’elenco KEV della CISA e dai rapporti di Google Threat Intelligence e Kaspersky. Diverse patch si basano su ricerche pubbliche di [Calif](https://calif.io/research/airdrop) (AirDrop e rendering dei font), degli autori di BoringSSLCertFix e cve-2026-114015-fix (certificati TLS), di Quarkslab (CVE-2025-24200) e di jaybird1291 (CVE-2025-43200); il controllo del registro di spegnimento segue il metodo iShutdown di Kaspersky. Il decoder Brotli in `fixes/brotli` è di Google. Hisn e il decoder sono distribuiti con [licenza MIT](../../LICENSE).

<p align="center">Sviluppatore: <a href="https://x.com/yousef_dev921">@yousef_dev921</a></p>
<p align="center"><sub>Fatto con ❤️ in Arabia Saudita</sub></p>
