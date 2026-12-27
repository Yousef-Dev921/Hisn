<p align="center"><img src="../images/icon.png" width="104" alt=""></p>
<h1 align="center">Hisn · حصن</h1>
<p align="center"><b>Patchs et atténuations pour des vulnérabilités connues d’iOS sur les jailbreaks rootless.</b><br>iPhone et iPad · iOS 15.0 à 18.7.1 et 26.0 à 26.0.1</p>
<p align="center"><a href="../../README.md">English</a> · <a href="README.ar.md">العربية</a> · <a href="README.zh-Hans.md">简体中文</a> · <a href="README.zh-Hant.md">繁體中文</a> · <a href="README.es.md">Español</a> · <b>Français</b> · <a href="README.de.md">Deutsch</a> · <a href="README.it.md">Italiano</a> · <a href="README.pt-BR.md">Português</a> · <a href="README.ru.md">Русский</a> · <a href="README.tr.md">Türkçe</a> · <a href="README.hi.md">हिन्दी</a> · <a href="README.id.md">Indonesia</a> · <a href="README.vi.md">Tiếng Việt</a> · <a href="README.ja.md">日本語</a> · <a href="README.ko.md">한국어</a></p>

<p align="center">
<picture><source media="(prefers-color-scheme: dark)" srcset="../images/home-dark.png"><img src="../images/home.png" width="200" alt="Hisn dans Réglages"></picture>
<picture><source media="(prefers-color-scheme: dark)" srcset="../images/setup-dark.png"><img src="../images/setup.png" width="200" alt="Configuration rapide"></picture>
<picture><source media="(prefers-color-scheme: dark)" srcset="../images/levels-dark.png"><img src="../images/levels.png" width="200" alt="Niveau de protection"></picture>
<picture><source media="(prefers-color-scheme: dark)" srcset="../images/report-dark.png"><img src="../images/report.png" width="200" alt="Rapport de vulnérabilités"></picture>
</p>

Les appareils jailbreakés restent en général sur une ancienne version d’iOS, où les vulnérabilités qu’Apple a corrigées depuis restent ouvertes. Hisn couvre <!--covered-->354<!----> de ces CVE, toutes versions d’iOS prises en charge et tous niveaux de protection confondus : <!--stopped-->159<!----> sont bloquées ou patchées, et les autres sont atténuées. Sur ces <!--covered-->354<!---->, <!--xcovered-->34<!----> ont été activement exploitées. Hisn protège les parties d’iOS qui traitent des données non fiables : WebKit, le décodage d’images, iMessage, TLS, AirDrop et les sauvegardes.

> Hisn ne remplace pas les mises à jour d’iOS. Les vulnérabilités du noyau et la plupart des bugs des services système ne peuvent pas être corrigés par un tweak.

## Fonctions

- Quatre niveaux de protection : du premier, sans changement perceptible en usage normal, au dernier, avec le mode Isolement d’Apple pour les pages web. Chaque protection a aussi son propre interrupteur.
- Durcissement de WebKit : compilateurs JIT optimisants désactivés à tous les niveaux, JIT entièrement désactivé à partir du niveau 3, et WebGL, Web Audio, WebRTC, XSLT et d’autres fonctions désactivés selon le niveau.
- Patchs en mémoire pour des vulnérabilités dans les bibliothèques d’Apple, par exemple les certificats TLS (CVE-2026-114015), Brotli (CVE-2026-111497), le rendu des polices (CVE-2026-86950) et iMessage (CVE-2025-43200).
- Dans les pages web, Mail, Messages, WhatsApp, Telegram et Signal, les fichiers WebP, TIFF et DNG sont vérifiés avant qu’iOS les décode. Jusqu’à iOS 17.1, seuls les formats d’image courants s’y ouvrent.
- Un rapport avec l’état de chaque CVE que votre version d’iOS ne corrige pas, à partir d’une base de données de <!--total-->2205<!----> CVE issues des avis de sécurité d’Apple, la plupart depuis 2021.
- Une analyse qui recherche les traces publiées du kit d’exploitation Coruna et de la chaîne d’exploits DarkSword, les mots de passe par défaut, et vérifie les réglages SSH et les autorisations de fichiers.
- Aucun daemon qui tourne en permanence, et aucun fichier système d’iOS n’est modifié. Le propriétaire et les autorisations des fichiers du jailbreak ne changent que si vous exécutez `sudo hisnctl harden --fix` (`--undo` les rétablit). Certaines protections modifient des réglages d’iOS prévus par Apple, et la suppression de Hisn les rétablit. Le niveau 1 obtient le même score Speedometer 3.0 qu’un appareil sans Hisn.
- Réglages en 16 langues, et `hisnctl` pour la ligne de commande.

## Versions prises en charge

| iOS | Processeurs |
|---|---|
| 15.0 à 17.3.1 | tous |
| 17.4 à 18.7.1 | jusqu’à l’A13 |
| 26.0 à 26.0.1 | A12 et A13 |

Ce sont les versions que Dopamine 3 prend en charge. Hisn a besoin d’un jailbreak rootless avec ElleKit et PreferenceLoader. Il a été testé sur un iPhone 14 avec iOS 16.5 et Dopamine 3.0.13 ; les autres jailbreaks, comme palera1n (rootless) et RootHide, n’ont pas été testés. La prise en charge des autres versions repose sur le code source de WebKit et les SDK publiés par Apple ; [VERSIONS.md](../VERSIONS.md) indique ce qui devrait fonctionner sur chacune d’elles.

## Installation

1. Téléchargez le fichier `.deb` depuis la page [Releases](https://github.com/Yousef-Dev921/Hisn/releases) et installez-le avec Sileo ou Zebra, ou exécutez `dpkg -i` en root.
2. Touchez **Redémarrer l’environnement** dans votre app de jailbreak, pour que les services système en cours d’exécution soient patchés aussi.
3. Ouvrez **Réglages → Hisn** et choisissez un niveau, ou laissez la **Configuration rapide** choisir les réglages avec 10 questions au maximum.

Après une modification, les apps ouvertes doivent être rouvertes. Hisn peut fermer pour vous les apps suspendues en arrière-plan.

Si un site ou une app ne fonctionne plus, choisissez un niveau inférieur ou désactivez une seule protection dans **Avancé**. `hisnctl disable` désactive Hisn ; il reste actif dans les apps déjà ouvertes jusqu’à leur réouverture. Hisn se désactive lui-même si son démarrage provoque trois plantages en 24 heures. Les plantages des apps de l’App Store et des apps installées par sideloading ne comptent pas (sauf ceux de WhatsApp, Telegram et Signal), afin qu’aucune app ne puisse désactiver la protection ; si l’une de ces apps ne s’ouvre plus, désactivez **Protection** dans **Réglages → Hisn** ou exécutez `sudo hisnctl disable`.

## Désinstallation

Supprimez Hisn dans Sileo ou Zebra, puis redémarrez le userspace (« Redémarrer l’environnement »). Sa suppression rétablit aussi les réglages d’iOS que Hisn avait modifiés. Si vous avez exécuté `hisnctl harden --fix` et voulez retrouver les anciennes autorisations de fichiers, exécutez `sudo hisnctl harden --undo` avant de supprimer Hisn.

Supprimez Hisn avant de supprimer le jailbreak. Sinon, avec le niveau 4, le mode Isolement pour les pages web reste activé et Siri et l’affichage du jour restent désactivés sur l’écran verrouillé, et à partir du niveau 2, AirDrop continue de demander confirmation avant chaque fichier.

## Niveaux de protection

| | 1 Équilibré | 2 Renforcé | 3 Fort | 4 Maximal |
|---|---|---|---|---|
| Changement perceptible | Aucun sur les sites normaux | Outils 3D et audio des sites web désactivés, AirDrop demande toujours confirmation, pas de restauration depuis un ordinateur | Apps web environ 30 % plus lentes | Les sites ont un aspect plus simple |
| CVE bloquées | <!--16.5:1:blocked-->42<!----> | <!--16.5:2:blocked-->67<!----> | <!--16.5:3:blocked-->79<!----> | <!--16.5:4:blocked-->83<!----> |
| CVE patchées | <!--16.5:1:repaired-->6<!----> | <!--16.5:2:repaired-->5<!----> | <!--16.5:3:repaired-->5<!----> | <!--16.5:4:repaired-->5<!----> |
| CVE atténuées | <!--16.5:1:reduced-->9<!----> | <!--16.5:2:reduced-->62<!----> | <!--16.5:3:reduced-->100<!----> | <!--16.5:4:reduced-->144<!----> |
| Activement exploitées : bloquées + patchées + atténuées | <!--16.5:1:xblocked-->8<!----> + <!--16.5:1:xrepaired-->4<!----> + <!--16.5:1:xreduced-->4<!----> | <!--16.5:2:xblocked-->8<!----> + <!--16.5:2:xrepaired-->4<!----> + <!--16.5:2:xreduced-->6<!----> | <!--16.5:3:xblocked-->9<!----> + <!--16.5:3:xrepaired-->4<!----> + <!--16.5:3:xreduced-->8<!----> | <!--16.5:4:xblocked-->10<!----> + <!--16.5:4:xrepaired-->4<!----> + <!--16.5:4:xreduced-->8<!----> |
| Fonctions web utilisables, sur 24 testées | 24 | 22 | 21 | 16 |
| Speedometer 3.0 (sans Hisn : 15,4)¹ | 15,4 | même JIT qu’au niveau 1 | 10,5 | 8,8 |

Les chiffres valent pour iOS 16.5, auquel il manque le correctif d’Apple pour <!--16.5:open-->1639<!----> CVE connues, dont <!--16.5:xopen-->37<!----> activement exploitées.

- Bloquée : le code vulnérable est inaccessible par la voie d’attaque que Hisn couvre, ou les données malformées sont refusées avant de l’atteindre.
- Patchée : Hisn corrige le bug en mémoire, dans les apps, les pages web et la plupart des services système. Les services qui ne chargent pas les tweaks restent vulnérables. CVE-2024-23214 est patchée au niveau 1 et bloquée à partir du niveau 2.
- Atténuée : le bug est plus difficile à exploiter, mais son exploitation peut rester possible. Aux niveaux 3 et 4, <!--16.5:3:general-->37<!----> d’entre elles ne sont couvertes que par un durcissement général (pas de JIT, pas de mémoire RWX).

Désactiver des composants peut aussi protéger contre leurs bugs qui ne sont pas encore publics. [COVERAGE.md](../COVERAGE.md) liste chaque CVE que Hisn couvre ou peut détecter, avec son état à chaque niveau et les éléments sur lesquels il repose, ainsi que les CVE activement exploitées qu’il ne couvre pas sur iOS 16.5. `hisnctl audit --all` liste toutes les CVE que votre version d’iOS ne corrige pas.

CVE activement exploitées que Hisn bloque ou patche sur les versions prises en charge (le **Rapport de vulnérabilités**, dans Réglages, montre celles qui concernent la vôtre) :

| État | CVE |
|---|---|
| Bloquée à partir du niveau 1 | <!--used:1:blocked-->CVE-2022-42856, CVE-2023-23529, CVE-2023-32439, CVE-2023-37450, CVE-2023-41993, CVE-2023-42917, CVE-2024-23222, CVE-2024-44308, CVE-2025-43529, CVE-2026-125350<!----> |
| Bloquée à partir du niveau 3 | <!--used:3:blocked-->CVE-2022-48503, CVE-2023-32435, CVE-2023-43010<!----> |
| Bloquée au niveau 4 | <!--used:4:blocked-->CVE-2022-2294, CVE-2023-5217<!----> |
| Patchée à tous les niveaux | <!--used:1:repaired-->CVE-2022-22620, CVE-2023-32373, CVE-2025-24200, CVE-2025-43200, CVE-2026-86950, CVE-2026-111497<!----> |

<details><summary>Ce que change chaque niveau</summary>

| Niveau | Protection | Contreparties |
|---|---|---|
| 1 Équilibré | Tous les patchs. Compilateurs JIT optimisants désactivés. Formats d’image courants seulement (jusqu’à iOS 17.1), avec vérification des fichiers WebP, TIFF et DNG. Pas d’accès à IOKit pour les pages web (iOS 16 ou ultérieur). Pas de XSLT | Les calculs lourds dans les pages web sont 2 à 10 fois plus lents. Pas de fichiers PDF comme images dans les pages web (iOS 16 ou ultérieur), pas d’aperçus automatiques des cartes de l’app Cartes, des cadrans de montre et des commandes dans iMessage. Certaines anciennes pages XML perdent leur mise en forme (XSLT) |
| 2 Renforcé | WebGL, WebGPU, Web Audio et les fonctions web peu utilisées désactivés. Pas d’aperçus de modèles 3D. Pas de restauration de sauvegardes depuis un ordinateur. AirDrop demande confirmation avant chaque fichier | Certains jeux 3D, cartes, outils audio et envois de dossiers sur les sites web ne fonctionnent pas, et certains appels dans le navigateur n’ont pas de chiffrement de bout en bout. La restauration doit d’abord être autorisée ; vous pouvez toujours sauvegarder |
| 3 Fort | JIT et WebAssembly désactivés | Les calculs lourds sont 4 à 50 fois plus lents, et quelques apps web ne fonctionnent pas |
| 4 Maximal | Mode Isolement d’Apple pour les pages web (iOS 16 ou ultérieur). WebRTC désactivé. Pas de Siri, d’affichage du jour ni de recherche quand l’appareil est verrouillé | Pas d’appels dans le navigateur, pas de polices web, pas de stockage hors ligne, certains envois de fichiers ne fonctionnent pas. Les formules mathématiques s’affichent en texte brut, et les formats vidéo et image peu courants ne se chargent pas. Certains sites modernes semblent incomplets. Certains calculs sont jusqu’à 100 fois plus lents |

</details>

¹ Sans les sous-tests qui utilisent des composants web, car ceux-ci ne fonctionnent pas en mode Isolement.

## Limites

- Les vulnérabilités du noyau, des pilotes et de la plupart des services système ne sont pas corrigées. Cela comprend celles [utilisées par Dopamine et TrollStore](../DESIGN.md#vulnerabilities-used-by-dopamine-and-trollstore).
- Un attaquant qui exécute déjà du code en dehors du bac à sable des apps, ou qui a un accès root ou noyau, peut désactiver Hisn.
- Il n’y a aucune protection en mode sans échec, ni après un redémarrage tant que vous n’avez pas refait le jailbreak.
- BlastDoor, le processus en bac à sable qui analyse les iMessages, ne charge pas les tweaks : Hisn n’y fonctionne donc pas.
- Les vérifications d’images ne s’exécutent pas dans les extensions des apps, comme les extensions de notification et de partage de WhatsApp, Telegram et Signal.
- Les apps qui utilisent encore UIWebView ou qui embarquent leurs propres décodeurs d’images ne sont pas couvertes pour ces parties.
- AirDrop : Hisn patche le bug des certificats (CVE-2026-114015), mais pas une seconde méthode visant les expéditeurs inconnus, pour laquelle Apple n’avait pas publié de correctif en décembre 2026, et il ne peut rien faire si vos clés AirDrop ont déjà été volées. Réglez AirDrop sur « Réception désactivée » quand vous ne l’utilisez pas ([détails](../DESIGN.md#airdrop)).
- CVE-2023-43000, utilisée par Coruna sur iOS 16.2 à 16.5.1, est seulement atténuée, à partir du niveau 3.
- L’analyse ne recherche que des traces publiées. L’absence de détection ne prouve pas qu’un appareil n’a jamais été compromis.

Hisn a été testé avec des fichiers ordinaires et malformés, pas avec de vrais exploits. Une CVE est considérée comme non corrigée si le correctif d’Apple manque à votre version d’iOS ; Apple ne publie pas à quel moment un bug est apparu. Voir [TESTING.md](../TESTING.md).

## Rapports de compatibilité

Hisn utilise des fonctions privées d’iOS qui changent d’une version à l’autre. Les rapports d’autres appareils sont donc bienvenus, surtout ceux d’iPad, d’appareils A8 à A11 et d’iOS 15.0 à 15.3, 17, 18 et 26 ([les plus recherchés](../VERSIONS.md#most-wanted-reports)).

1. Ouvrez un site web dans Safari et ouvrez Messages, puis allez dans **Réglages → Hisn → Aider à améliorer Hisn**.
2. Vérifiez le texte. Il contient le modèle et le processeur de votre appareil, les versions d’iOS et du jailbreak, les réglages de Hisn et ce qui fonctionne sur votre appareil, mais aucun nom d’app, aucun compte ni aucun fichier. Rien n’est envoyé automatiquement.
3. Touchez **Continuer sur GitHub**. Sans compte GitHub, touchez **Copier ou partager** et envoyez le texte à [@yousef_dev921](https://x.com/yousef_dev921) sur X.

[Corriger ou ajouter une CVE](https://github.com/Yousef-Dev921/Hisn/issues/new?template=claim.yml) · [Signaler un problème](https://github.com/Yousef-Dev921/Hisn/issues/new?template=problem.yml)

## Ligne de commande

```
hisnctl status            réglages et éléments installés
hisnctl level 1|2|3|4     définir le niveau de protection
hisnctl verify            vérifier que Hisn est actif dans les apps en cours d’exécution
hisnctl restart           fermer les apps suspendues qui utilisent encore d’anciens réglages
hisnctl report            rapport de compatibilité pour cet appareil
hisnctl audit             CVE connues que cette version d’iOS ne corrige pas
hisnctl scan              rechercher des traces de chaînes d’exploits connues (lecture seule)
hisnctl check FILE        vérifier une image WebP, TIFF ou DNG ou une police
hisnctl harden --check    trouver les autorisations de fichiers non sûres, les mots de passe par défaut, les réglages SSH risqués et les serveurs de débogage
hisnctl disable | enable  désactiver ou activer Hisn
```

`status`, `audit` et `check` fonctionnent sans root ; les autres commandes nécessitent `sudo`. La plupart des commandes acceptent `--json`.

## Compilation

Il vous faut un Mac avec Xcode, [Theos](https://theos.dev) dans `~/theos`, `iPhoneOS16.5.sdk` de [theos/sdks](https://github.com/theos/sdks) dans `~/theos/sdks`, et `brew install ldid xz`.

```
make package FINALPACKAGE=1
make test
```

[Contribuer](../../CONTRIBUTING.md) · [Ajouter un patch](../ADDING_A_FIX.md) · [Conception](../DESIGN.md) · [Base de données CVE](../../db/README.md) · [Politique de sécurité](../../SECURITY.md) · [Journal des modifications](../../CHANGELOG.md)

## Crédits

Les données CVE proviennent des avis de sécurité d’Apple, des commits de WebKit, de la liste KEV de la CISA et des rapports de Google Threat Intelligence et de Kaspersky. Plusieurs patchs s’appuient sur des recherches publiques de [Calif](https://calif.io/research/airdrop) (AirDrop et rendu des polices), des auteurs de BoringSSLCertFix et de cve-2026-114015-fix (certificats TLS), de Quarkslab (CVE-2025-24200) et de jaybird1291 (CVE-2025-43200) ; la vérification du journal d’extinction suit la méthode iShutdown de Kaspersky. Le décodeur Brotli dans `fixes/brotli` est de Google. Hisn et le décodeur sont publiés sous [licence MIT](../../LICENSE).

<p align="center">Développeur : <a href="https://x.com/yousef_dev921">@yousef_dev921</a></p>
<p align="center"><sub>Fait avec ❤️ en Arabie saoudite</sub></p>
