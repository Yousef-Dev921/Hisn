<p align="center"><img src="../images/icon.png" width="104" alt=""></p>
<h1 align="center">Hisn · حصن</h1>
<p align="center"><b>Un tweak de sécurité pour les jailbreaks rootless :<br>patchs et atténuations pour des vulnérabilités connues d’iOS.</b><br>iPhone et iPad · iOS 15.0 à 18.7.1 et 26.0 à 26.0.1</p>
<p align="center"><a href="#installation"><b>Installer</b></a> · <a href="#fonctions">Fonctions</a> · <a href="#niveaux-de-protection">Niveaux de protection</a> · <a href="#limites">Limites</a> · <a href="../COVERAGE.md">Liste des CVE</a> · <a href="#documentation">Documentation</a></p>
<p align="center"><sub><a href="../../README.md">English</a> · <a href="README.ar.md">العربية</a> · <a href="README.zh-Hans.md">简体中文</a> · <a href="README.zh-Hant.md">繁體中文</a> · <a href="README.es.md">Español</a> · <b>Français</b> · <a href="README.de.md">Deutsch</a> · <a href="README.it.md">Italiano</a> · <a href="README.pt-BR.md">Português (Brasil)</a> · <a href="README.ru.md">Русский</a> · <a href="README.tr.md">Türkçe</a> · <a href="README.hi.md">हिन्दी</a> · <a href="README.id.md">Bahasa Indonesia</a> · <a href="README.vi.md">Tiếng Việt</a> · <a href="README.ja.md">日本語</a> · <a href="README.ko.md">한국어</a></sub></p>

Les appareils jailbreakés restent en général sur une ancienne version d’iOS, où les vulnérabilités qu’Apple a corrigées depuis restent ouvertes. Hisn protège les parties d’iOS qui traitent des données non fiables : WebKit, le décodage d’images, iMessage, TLS, AirDrop et les sauvegardes.

Voici le nombre de CVE que Hisn couvre, toutes versions d’iOS prises en charge et tous niveaux de protection confondus :

<div align="center">

| CVE couvertes | Bloquées ou patchées | Couvertes et activement exploitées |
|:---:|:---:|:---:|
| **<!--covered-->188<!---->** | **<!--stopped-->149<!---->** | **<!--xcovered-->28<!---->** |

</div>

Les CVE couvertes qui ne sont ni bloquées ni patchées sont atténuées.

Quand Hisn se contente de désactiver une fonction ou un compilateur et que rien ne montre que cela ait un effet sur une CVE, il s’agit de durcissement général : la CVE n’est pas comptée comme couverte.

> [!IMPORTANT]
> Hisn ne remplace pas les mises à jour d’iOS. Les vulnérabilités du noyau et la plupart des bugs des services système ne peuvent pas être corrigés par un tweak.

## Fonctions

Quatre niveaux de protection : du premier, sans changement perceptible en usage normal, au dernier, avec le mode Isolement d’Apple pour les pages web. Chaque protection a aussi son propre interrupteur.

| Domaine | Ce que fait Hisn |
|---|---|
| **Durcissement de WebKit** | Compilateurs JIT optimisants désactivés à tous les niveaux, JIT entièrement désactivé à partir du niveau 3, et WebGL, Web Audio, WebRTC, XSLT et d’autres fonctions désactivés selon le niveau |
| **Patchs** | Patchs en mémoire pour des vulnérabilités dans les bibliothèques d’Apple, par exemple les certificats TLS (CVE-2026-114015), Brotli (CVE-2026-111497), le rendu des polices (CVE-2026-86950) et iMessage (CVE-2025-43200). Parmi eux, seul le patch TLS compte comme patché ; les autres comptent comme atténués, et celui d’iMessage repose sur une analyse externe du correctif d’Apple. |
| **Images** | Dans les pages web, Mail, Messages, WhatsApp, Telegram et Signal, les fichiers WebP, TIFF et DNG sont vérifiés avant qu’iOS les décode. Jusqu’à iOS 17.1, seuls les formats d’image courants s’y ouvrent |
| **Rapport de vulnérabilités** | Un rapport avec l’état de chaque CVE que votre version d’iOS ne corrige pas, à partir d’une base de données de <!--total-->2205<!----> CVE issues des avis de sécurité d’Apple, la plupart depuis 2021 |
| **Analyse de sécurité** | Une analyse qui recherche les traces publiées du kit d’exploitation Coruna et de la chaîne d’exploits DarkSword, les mots de passe par défaut, et vérifie les réglages SSH et les autorisations de fichiers |

- Aucun daemon qui tourne en permanence, et aucun fichier système d’iOS n’est modifié.
- Le propriétaire et les autorisations des fichiers du jailbreak ne changent que si vous exécutez `sudo hisnctl harden --fix` (`--undo` les rétablit).
- Certaines protections modifient des réglages d’iOS prévus par Apple, et la suppression de Hisn les rétablit.
- Le niveau 1 obtient le même score Speedometer 3.0 qu’un appareil sans Hisn.
- Réglages en 16 langues, et `hisnctl` pour la ligne de commande.

## Versions prises en charge

| iOS | Processeurs |
|---|---|
| 15.0 à 17.3.1 | tous |
| 17.4 à 18.7.1 | jusqu’à l’A13 |
| 26.0 à 26.0.1 | A12 et A13 |

Ce sont les versions que Dopamine 3 prend en charge. Hisn a été testé sur un iPhone 14 avec iOS 16.5 et Dopamine 3.0.13 ; les autres jailbreaks, comme palera1n (rootless) et RootHide, n’ont pas été testés. La prise en charge des autres versions repose sur le code source de WebKit et les SDK publiés par Apple ; voir [ce qui devrait fonctionner sur chaque version](../VERSIONS.md).

## Installation

Hisn a besoin d’un jailbreak rootless avec ElleKit et PreferenceLoader.

1. Téléchargez le fichier `.deb` depuis la [dernière version](https://github.com/Yousef-Dev921/Hisn/releases/latest) et installez-le avec Sileo ou Zebra, ou exécutez `dpkg -i` en root.
2. Touchez **Redémarrer l’environnement** dans votre app de jailbreak, pour que les services système en cours d’exécution soient patchés aussi.
3. Ouvrez **Réglages → Hisn** et choisissez un niveau, ou laissez la **Configuration rapide** choisir les réglages avec 10 questions au maximum.

Après une modification, les apps ouvertes doivent être rouvertes. Hisn peut fermer pour vous les apps suspendues en arrière-plan.

### Dépannage

- Si un site ou une app ne fonctionne plus, choisissez un niveau inférieur ou désactivez une seule protection dans **Avancé**.
- `sudo hisnctl disable` désactive Hisn ; il reste actif dans les apps déjà ouvertes jusqu’à leur réouverture.
- Hisn se désactive lui-même si son démarrage provoque trois plantages en 24 heures.
- Les plantages des apps de l’App Store et des apps installées par sideloading ne comptent pas (sauf ceux de WhatsApp, Telegram et Signal), afin qu’aucune app ne puisse désactiver la protection ; si l’une de ces apps ne s’ouvre plus, désactivez **Protection** dans **Réglages → Hisn** ou exécutez `sudo hisnctl disable`.

### Désinstallation

Supprimez Hisn dans Sileo ou Zebra, puis redémarrez le userspace (« Redémarrer l’environnement »). Sa suppression rétablit aussi les réglages d’iOS que Hisn avait modifiés. Si vous avez exécuté `hisnctl harden --fix` et voulez retrouver les anciennes autorisations de fichiers, exécutez `sudo hisnctl harden --undo` avant de supprimer Hisn.

> [!WARNING]
> Supprimez Hisn avant de supprimer le jailbreak. Sinon, avec le niveau 4, le mode Isolement pour les pages web reste activé et Siri, l’affichage du jour et la recherche restent désactivés sur l’écran verrouillé, et à partir du niveau 2, AirDrop continue de demander confirmation avant chaque fichier.

## Niveaux de protection

| | 1 Équilibré | 2 Renforcé | 3 Fort | 4 Maximal |
|---|---|---|---|---|
| Changement perceptible | Aucun sur les sites normaux | Outils 3D et audio des sites web désactivés, AirDrop demande toujours confirmation, pas de restauration depuis un ordinateur | Apps web environ 30 % plus lentes | Les sites ont un aspect plus simple |
| CVE bloquées | <!--16.5:1:blocked-->42<!----> | <!--16.5:2:blocked-->64<!----> | <!--16.5:3:blocked-->76<!----> | <!--16.5:4:blocked-->80<!----> |
| CVE patchées | <!--16.5:1:repaired-->1<!----> | <!--16.5:2:repaired-->1<!----> | <!--16.5:3:repaired-->1<!----> | <!--16.5:4:repaired-->1<!----> |
| CVE atténuées | <!--16.5:1:reduced-->14<!----> | <!--16.5:2:reduced-->20<!----> | <!--16.5:3:reduced-->21<!----> | <!--16.5:4:reduced-->34<!----> |
| Activement exploitées : bloquées + patchées + atténuées | <!--16.5:1:xblocked-->8<!----> + <!--16.5:1:xrepaired-->0<!----> + <!--16.5:1:xreduced-->8<!----> | <!--16.5:2:xblocked-->8<!----> + <!--16.5:2:xrepaired-->0<!----> + <!--16.5:2:xreduced-->9<!----> | <!--16.5:3:xblocked-->8<!----> + <!--16.5:3:xrepaired-->0<!----> + <!--16.5:3:xreduced-->10<!----> | <!--16.5:4:xblocked-->9<!----> + <!--16.5:4:xrepaired-->0<!----> + <!--16.5:4:xreduced-->11<!----> |
| CVE avec durcissement général seulement (non comptées) | <!--16.5:1:general-->0<!----> | <!--16.5:2:general-->37<!----> | <!--16.5:3:general-->73<!----> | <!--16.5:4:general-->90<!----> |
| Fonctions web utilisables, sur 24 testées | 24 | 22 | 21 | 16 |
| Speedometer 3.0 (sans Hisn : 15,4)¹ | 15,4 | même JIT qu’au niveau 1 | 10,5 | 8,8 |

Les chiffres valent pour iOS 16.5, auquel il manque le correctif d’Apple pour <!--16.5:open-->1642<!----> CVE connues, dont <!--16.5:xopen-->38<!----> activement exploitées.

¹ Sans les sous-tests qui utilisent des composants web, car ceux-ci ne fonctionnent pas en mode Isolement.

<details><summary><b>Ce que change chaque niveau</b></summary>

| Niveau | Protection | Contreparties |
|---|---|---|
| 1 Équilibré | Tous les patchs. Compilateurs JIT optimisants désactivés. Formats d’image courants seulement (jusqu’à iOS 17.1), avec vérification des fichiers WebP, TIFF et DNG. Pas d’accès à IOKit pour les pages web (iOS 16 ou ultérieur). Pas de XSLT | Les calculs lourds dans les pages web sont 2 à 10 fois plus lents. Pas de fichiers PDF comme images dans les pages web (iOS 16 ou ultérieur), pas d’aperçus automatiques des cartes de l’app Cartes, des cadrans de montre et des commandes dans iMessage. Certaines anciennes pages XML perdent leur mise en forme (XSLT) |
| 2 Renforcé | WebGL, WebGPU, Web Audio et les fonctions web peu utilisées désactivés. Pas d’aperçus de modèles 3D (USDZ, Reality). Pas de restauration de sauvegardes depuis un ordinateur. AirDrop demande confirmation avant chaque fichier | Certains jeux 3D, cartes, outils audio et envois de dossiers sur les sites web ne fonctionnent pas, et certains appels dans le navigateur n’ont pas de chiffrement de bout en bout. La restauration doit d’abord être autorisée ; vous pouvez toujours sauvegarder |
| 3 Fort | JIT et WebAssembly désactivés | Les calculs lourds sont 4 à 50 fois plus lents, et quelques apps web ne fonctionnent pas |
| 4 Maximal | Mode Isolement d’Apple pour les pages web (iOS 16 ou ultérieur). WebRTC désactivé. Pas de Siri, d’affichage du jour ni de recherche quand l’appareil est verrouillé | Pas d’appels dans le navigateur, la plupart des polices web ne se chargent pas, pas de stockage hors ligne, certains envois de fichiers ne fonctionnent pas. Les formules mathématiques s’affichent en texte brut, et les formats vidéo et image peu courants ne se chargent pas. Certains sites modernes semblent incomplets. Certains calculs sont jusqu’à 100 fois plus lents |

</details>

### Signification des états

| État | Signification |
|---|---|
| Bloquée | Le code vulnérable est inaccessible par la voie d’attaque que Hisn couvre, ou les données malformées sont refusées avant de l’atteindre |
| Patchée | Hisn corrige le bug en mémoire, dans les apps, les pages web et la plupart des services système. Les services qui ne chargent pas les tweaks restent vulnérables |
| Atténuée | Plus difficile à attaquer, mais pas corrigée. Hisn ferme une voie vers le bug ou supprime un élément dont une attaque a besoin, et un élément connu sur cette CVE montre que cela compte. Une attaque peut quand même réussir |
| Durcissement général | Hisn a désactivé une fonction ou un compilateur, mais rien ne montre que cela change quoi que ce soit pour ce bug. La CVE n’est comptée ni comme atténuée ni comme couverte : considérez-la comme ouverte |

Désactiver des composants peut aussi protéger contre leurs bugs qui ne sont pas encore publics. La [liste des CVE](../COVERAGE.md) recense chaque CVE que Hisn couvre ou peut détecter, avec son état à chaque niveau et les éléments sur lesquels il repose, ainsi que les CVE activement exploitées qu’il ne couvre pas sur iOS 16.5. `hisnctl audit --all` liste toutes les CVE que votre version d’iOS ne corrige pas. [NOT_COVERED.md](../NOT_COVERED.md) liste les CVE que Hisn ne couvre sur aucune version d’iOS ; celles qu’il ne couvre que sur certaines versions n’y figurent pas.

<details><summary><b>Parties d’iOS avec le plus de CVE couvertes, toutes versions prises en charge confondues</b></summary>

*Apple ne cite le plus souvent que « WebKit » ; les fonctions nommées ici sont déduites des correctifs par Hisn et ne viennent pas d’Apple.*

<!--parts-->

| Composant | Protection (Niveau) | CVE |
|---|---|---|
| **Compilateurs JIT optimisants**<br>Transforment le code fréquemment utilisé des sites web en code machine très rapide. | JIT JavaScript : Baseline seul (1) | Bloquée : 57, Atténuée : 2 |
| **WebAssembly**<br>Exécute du code compilé à grande vitesse sur les sites web, par exemple dans des jeux. | JIT JavaScript : Désactivé (3) | Bloquée : 32 |
| **WebGL**<br>Dessine des graphismes 3D sur les sites web, par exemple dans des jeux et des cartes. | Désactivé : Graphismes 3D (2)<br>Espace colorimétrique WebGL (1)<br>Mode Isolement pour le web (4) | Bloquée : 11, Atténuée : 3 |
| **Siri**<br>Écoute les demandes vocales, répond aux questions et contrôle des apps. | Ni Siri ni affichage du jour si verrouillé (4) | Atténuée : 13 |
| **Web Audio**<br>Crée et modifie du son sur les sites web, par exemple dans des jeux et des outils musicaux. | Désactivé : Traitement audio (2) | Bloquée : 9 |
| **XSLT**<br>Met en forme des pages XML, par exemple sur d’anciens sites web et dans certains flux RSS. | Désactivé : Pages XML mises en forme (1) | Bloquée : 7, Atténuée : 1 |
| **WebGPU**<br>Permet aux sites web d’utiliser la puce graphique pour les graphismes 3D et les calculs. | Désactivé : Graphismes 3D (2) | Bloquée : 7 |
| **WebRTC**<br>Permet les appels vocaux et vidéo dans le navigateur. | Désactivé : Appels dans le navigateur (4)<br>Désactivé : Fonctions web peu utilisées (2) | Bloquée : 5, Atténuée : 1 |

<!--/parts-->

</details>

<details><summary><b>CVE activement exploitées que Hisn bloque ou patche</b></summary>

Sur les versions prises en charge. Le **Rapport de vulnérabilités**, dans Réglages, montre celles qui concernent la vôtre.

| État | CVE |
|---|---|
| Bloquée à partir du niveau 1 | <!--used:1:blocked-->CVE-2022-42856, CVE-2023-23529, CVE-2023-32439, CVE-2023-37450, CVE-2023-41993, CVE-2023-42917, CVE-2024-23222, CVE-2024-44308, CVE-2025-43529, CVE-2026-125350<!----> |
| Bloquée à partir du niveau 3 | <!--used:3:blocked-->CVE-2022-48503, CVE-2023-32435<!----> |
| Bloquée au niveau 4 | <!--used:4:blocked-->CVE-2022-2294, CVE-2023-5217<!----> |
| Patchée à tous les niveaux | <!--used:1:repaired-->CVE-2022-22620, CVE-2023-32373<!----> |

</details>

## Limites

- Les vulnérabilités du noyau, des pilotes et de la plupart des services système ne sont pas corrigées. Cela comprend celles [utilisées par Dopamine et TrollStore](../DESIGN.md#vulnerabilities-used-by-dopamine-and-trollstore).
- Un attaquant qui exécute déjà du code en dehors du bac à sable des apps, ou qui a un accès root ou noyau, peut désactiver Hisn.
- Il n’y a aucune protection en mode sans échec, ni après un redémarrage tant que vous n’avez pas refait le jailbreak.
- BlastDoor, le processus en bac à sable qui analyse les iMessages, ne charge pas les tweaks : Hisn n’y fonctionne donc pas.
- Le processus GPU de WebKit, qui dessine probablement le texte des pages web, ne charge pas les tweaks. Le patch des polices (CVE-2026-86950) ne l’atteint pas.
- À partir d’iOS 17, une police contenue dans une image SVG peut se charger même au niveau 4.
- Les vérifications d’images ne s’exécutent pas dans les extensions des apps, comme les extensions de notification et de partage de WhatsApp, Telegram et Signal.
- Les apps qui utilisent encore UIWebView ou qui embarquent leurs propres décodeurs d’images ne sont pas couvertes pour ces parties.
- AirDrop : Hisn patche le bug des certificats (CVE-2026-114015), mais pas une seconde méthode visant les expéditeurs inconnus, pour laquelle Apple n’avait pas publié de correctif en décembre 2026, et il ne peut rien faire si vos clés AirDrop ont déjà été volées. Réglez AirDrop sur « Réception désactivée » quand vous ne l’utilisez pas ([détails](../DESIGN.md#airdrop)).
- La CVE-2023-43000, utilisée par Coruna sur iOS 16.2 à 16.5.1, n’est pas couverte : à partir du niveau 3, il n’y a qu’un durcissement général, qui n’est pas compté.
- L’analyse ne recherche que des traces publiées. L’absence de détection ne prouve pas qu’un appareil n’a jamais été compromis.

Hisn a été testé avec des fichiers ordinaires et malformés, pas avec de vrais exploits. Une CVE est considérée comme non corrigée si le correctif d’Apple manque à votre version d’iOS ; Apple ne publie pas à quel moment un bug est apparu. Voir [comment Hisn a été testé](../TESTING.md).

## Rapports de compatibilité

Hisn utilise des fonctions privées d’iOS qui changent d’une version à l’autre. Les rapports d’autres appareils sont donc bienvenus, surtout ceux d’iPad, d’appareils A8 à A11 et d’iOS 15.0 à 15.3, 17, 18 et 26 ([les plus recherchés](../VERSIONS.md#most-wanted-reports)).

1. Ouvrez un site web dans Safari et ouvrez Messages, puis allez dans **Réglages → Hisn → Aider à améliorer Hisn**.
2. Vérifiez le texte. Il contient le modèle et le processeur de votre appareil, les versions d’iOS et du jailbreak, les réglages de Hisn, ce qui fonctionne sur votre appareil et combien d’images et d’autres données Hisn a refusées, mais aucun nom d’app, aucun compte ni aucun fichier. Rien n’est envoyé automatiquement.
3. Touchez **Continuer sur GitHub**. Sans compte GitHub, touchez **Copier ou partager** et envoyez le texte à [@yousef_dev921](https://x.com/yousef_dev921) sur X.

Formulaires : [Rapport de compatibilité](https://github.com/Yousef-Dev921/Hisn/issues/new?template=version.yml) · [Corriger ou ajouter une CVE](https://github.com/Yousef-Dev921/Hisn/issues/new?template=claim.yml) · [Signaler un problème](https://github.com/Yousef-Dev921/Hisn/issues/new?template=problem.yml)

## Ligne de commande

| Commande | Ce qu’elle fait |
|---|---|
| `hisnctl status` | Réglages et éléments installés |
| `hisnctl level 1\|2\|3\|4` | Définir le niveau de protection |
| `hisnctl verify` | Vérifier que Hisn est actif dans les apps en cours d’exécution |
| `hisnctl restart` | Fermer les apps suspendues qui utilisent encore d’anciens réglages |
| `hisnctl report` | Rapport de compatibilité pour cet appareil |
| `hisnctl audit` | CVE connues que cette version d’iOS ne corrige pas |
| `hisnctl scan` | Rechercher des traces de chaînes d’exploits connues (lecture seule) |
| `hisnctl check FILE` | Vérifier une image WebP, TIFF ou DNG ou une police |
| `hisnctl harden --check` | Trouver les autorisations de fichiers non sûres, les mots de passe par défaut, les réglages SSH risqués et les serveurs de débogage |
| `hisnctl harden --fix` | Changer le propriétaire et les autorisations des fichiers du jailbreak |
| `hisnctl harden --undo` | Rétablir leur ancien propriétaire et leurs anciennes autorisations |
| `hisnctl disable \| enable` | Désactiver ou activer Hisn |

`status`, `audit` et `check` fonctionnent sans root ; les autres commandes nécessitent `sudo`. La plupart des commandes acceptent `--json`.

## Compilation

Il vous faut un Mac avec Xcode, [Theos](https://theos.dev) dans `~/theos`, `iPhoneOS16.5.sdk` de [theos/sdks](https://github.com/theos/sdks) dans `~/theos/sdks`, et `brew install ldid xz`.

```sh
make package FINALPACKAGE=1
make test
```

## Documentation

| Page | Contenu |
|---|---|
| [Liste des CVE](../COVERAGE.md) | Chaque CVE que Hisn couvre ou peut détecter, avec son état à chaque niveau et les éléments sur lesquels il repose |
| [Versions prises en charge](../VERSIONS.md) | Ce qui devrait fonctionner sur chaque version d’iOS, et les rapports recherchés |
| [Conception](../DESIGN.md) | Comment Hisn fonctionne |
| [Tests](../TESTING.md) | Ce qui a été testé, comment, et ce qui ne l’a pas été |
| [Base de données CVE](../../db/README.md) | D’où viennent les données et les règles de chaque état |
| [Ajouter un patch](../ADDING_A_FIX.md) | Comment ajouter un patch ou une protection |
| [Contribuer](../../CONTRIBUTING.md) | Comment aider, compiler et tester |
| [Politique de sécurité](../../SECURITY.md) | Comment signaler en privé une vulnérabilité de Hisn |
| [Journal des modifications](../../CHANGELOG.md) | Ce qui a changé dans chaque version |
| [Licence](../../LICENSE) | MIT |

## Crédits

Les données CVE proviennent des avis de sécurité d’Apple, des commits de WebKit, de la liste KEV de la CISA et des rapports de Google Threat Intelligence et de Kaspersky. Plusieurs patchs s’appuient sur des recherches publiques de [Calif](https://calif.io/research/airdrop) (AirDrop et rendu des polices), des auteurs de BoringSSLCertFix et de cve-2026-114015-fix (certificats TLS), de Quarkslab (CVE-2025-24200) et de jaybird1291 (CVE-2025-43200) ; la vérification du journal d’extinction suit la méthode iShutdown de Kaspersky. Le décodeur Brotli dans `fixes/brotli` est de Google. Hisn et le décodeur sont publiés sous [licence MIT](../../LICENSE).

<p align="center">Développeur : <a href="https://x.com/yousef_dev921">@yousef_dev921</a></p>
<p align="center"><sub>Fait avec ❤️ en Arabie saoudite</sub></p>
