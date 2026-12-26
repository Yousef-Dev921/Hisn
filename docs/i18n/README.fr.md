<p align="center"><img src="../images/icon.png" width="104" alt=""></p>
<h1 align="center">Hisn · حصن</h1>
<p align="center"><b>Protège les iPhone et iPad jailbreakés contre de nombreuses failles connues d’iOS.</b><br>Open source, pour les jailbreaks rootless. Aucun fichier d’iOS ou du jailbreak n’est modifié.</p>
<p align="center"><a href="../../README.md">English</a> · <a href="README.ar.md">العربية</a> · <a href="README.zh-Hans.md">简体中文</a> · <a href="README.zh-Hant.md">繁體中文</a> · <a href="README.es.md">Español</a> · <b>Français</b> · <a href="README.de.md">Deutsch</a> · <a href="README.it.md">Italiano</a> · <a href="README.pt-BR.md">Português</a> · <a href="README.ru.md">Русский</a> · <a href="README.tr.md">Türkçe</a> · <a href="README.hi.md">हिन्दी</a> · <a href="README.id.md">Indonesia</a> · <a href="README.vi.md">Tiếng Việt</a> · <a href="README.ja.md">日本語</a> · <a href="README.ko.md">한국어</a></p>

<p align="center">
<picture><source media="(prefers-color-scheme: dark)" srcset="../images/home-dark.png"><img src="../images/home.png" width="200" alt="Hisn dans Réglages"></picture>
<picture><source media="(prefers-color-scheme: dark)" srcset="../images/setup-dark.png"><img src="../images/setup.png" width="200" alt="Configuration personnelle"></picture>
<picture><source media="(prefers-color-scheme: dark)" srcset="../images/levels-dark.png"><img src="../images/levels.png" width="200" alt="Niveau de protection"></picture>
<picture><source media="(prefers-color-scheme: dark)" srcset="../images/report-dark.png"><img src="../images/report.png" width="200" alt="Rapport de vulnérabilités"></picture>
</p>

Un téléphone jailbreaké reste en général sur une ancienne version d’iOS : les failles corrigées depuis par Apple y restent donc ouvertes. Hisn en ferme des dizaines et en rend beaucoup d’autres plus difficiles à exploiter : dans les pages web, les messages, les images et les connexions. Rien ne reste actif en arrière-plan.

> **Hisn ne remplace pas une mise à jour d’iOS.** La plupart des failles connues, surtout celles du noyau, ne peuvent pas être corrigées depuis un jailbreak. Pour chaque CVE, Hisn indique clairement s’il aide ou non.

## Ce qu’il couvre

| iOS | Processeurs |
|---|---|
| **15.0 à 17.3.1** | tous |
| **17.4 à 18.7.1** | jusqu’à l’A13 |
| **26.0 à 26.0.1** | A12 et A13 |

Ce sont les versions que Dopamine 3 prend en charge. Testé sur un iPhone 14 avec iOS 16.5 ; pour les autres versions, nous avons comparé les sources publiées par Apple. [Ce qui fonctionne sur votre version](../VERSIONS.md)

| Failles enregistrées en | ≤ 2021 | 2022 | 2023 | 2024 | 2025 | 2026 | Total |
|---|---|---|---|---|---|---|---|
| CVE dans la base de données | <!--year:2021-->83<!----> | <!--year:2022-->287<!----> | <!--year:2023-->327<!----> | <!--year:2024-->300<!----> | <!--year:2025-->343<!----> | <!--year:2026-->865<!----> | <!--total-->2205<!----> |

## Nous avons besoin de vous

Jusqu’ici, Hisn n’a tourné que sur un seul appareil. Il manque surtout des rapports d’iPad, de processeurs A8 à A11 et d’iOS 15.0 à 15.3, 17, 18 et 26. [Rapports les plus attendus](../VERSIONS.md#most-wanted-reports)

1. Ouvrez un site web dans Safari, puis l’app Messages. Ouvrez ensuite **Réglages → Hisn → Aider à améliorer Hisn** : en quelques secondes, vous voyez ce qui fonctionne sur votre version.
2. Lisez le texte. Hisn n’envoie rien de lui-même. Le texte indique le modèle de votre appareil, la version d’iOS et les réglages de Hisn, mais aucune app, aucun compte ni aucun fichier.
3. Touchez **Continuer sur GitHub**. Sans compte GitHub, touchez **Copier ou partager** et envoyez le texte à [@yousef_dev921](https://x.com/yousef_dev921) sur X.

Deux rapports sans problème, de deux personnes différentes, confirment une version pour un type de processeur.

[Corriger ou ajouter une CVE](https://github.com/Yousef-Dev921/Hisn/issues/new?template=claim.yml) · [Signaler un problème](https://github.com/Yousef-Dev921/Hisn/issues/new?template=problem.yml) · [Ajouter un correctif](../ADDING_A_FIX.md)

## Quatre niveaux

| | 1 Équilibré | 2 Renforcé | 3 Fort | 4 Maximal |
|---|---|---|---|---|
| **Ce que vous remarquez** | Rien sur les sites ordinaires | Des fonctions web rares s’arrêtent, sans ralentissement | Les apps web sont environ un tiers plus lentes | Les sites ont un aspect plus sobre |
| **Fermée** | <!--16.5:1:blocked-->41<!----> | <!--16.5:2:blocked-->66<!----> | <!--16.5:3:blocked-->79<!----> | <!--16.5:4:blocked-->83<!----> |
| **Réparée** | <!--16.5:1:repaired-->6<!----> | <!--16.5:2:repaired-->5<!----> | <!--16.5:3:repaired-->5<!----> | <!--16.5:4:repaired-->5<!----> |
| **Entravée** | <!--16.5:1:reduced-->10<!----> | <!--16.5:2:reduced-->63<!----> | <!--16.5:3:reduced-->100<!----> | <!--16.5:4:reduced-->144<!----> |
| Exploitées dans des attaques : fermées + réparées + entravées | <!--16.5:1:xblocked-->8<!----> + <!--16.5:1:xrepaired-->4<!----> + <!--16.5:1:xreduced-->4<!----> | <!--16.5:2:xblocked-->8<!----> + <!--16.5:2:xrepaired-->4<!----> + <!--16.5:2:xreduced-->6<!----> | <!--16.5:3:xblocked-->9<!----> + <!--16.5:3:xrepaired-->4<!----> + <!--16.5:3:xreduced-->8<!----> | <!--16.5:4:xblocked-->10<!----> + <!--16.5:4:xrepaired-->4<!----> + <!--16.5:4:xreduced-->8<!----> |
| Fonctions web qui marchent, sur 24 testées | 24 | 22 | 21 | 16 |
| Speedometer 3.0 (sans Hisn : 15.4)¹ | 15.4 | comme au niveau 1² | 10.5 | 8.8 |

Les nombres valent pour iOS 16.5, qui n’a pas de correctif pour <!--16.5:open-->1639<!----> CVE connues, dont <!--16.5:xopen-->37<!----> exploitées dans des attaques réelles. **Fermée :** une attaque ne peut pas atteindre la faille. **Réparée :** Hisn corrige l’erreur elle-même dans les apps, les pages web et les services système qu’il peut atteindre ; elle reste présente dans les autres. **Entravée :** il manque à l’attaque un élément nécessaire, mais elle peut trouver un autre chemin. **[Chaque CVE à chaque niveau, et sur quoi repose l’affirmation](../COVERAGE.md)**

Ces failles ont été exploitées dans des attaques réelles. Hisn les ferme ou les répare sur la plupart des versions d’iOS qui les contiennent ; le **Rapport de vulnérabilités**, dans Réglages, montre celles qui concernent la vôtre.

| Exploitées dans des attaques réelles | CVE |
|---|---|
| **Fermée** dès le niveau 1 | <!--used:1:blocked-->CVE-2022-42856, CVE-2023-23529, CVE-2023-32439, CVE-2023-37450, CVE-2023-41993, CVE-2023-42917, CVE-2024-23222, CVE-2024-44308, CVE-2025-43529, CVE-2026-125350<!----> |
| **Fermée** dès le niveau 3 | <!--used:3:blocked-->CVE-2022-48503, CVE-2023-32435, CVE-2023-43010<!----> |
| **Fermée** au niveau 4 | <!--used:4:blocked-->CVE-2022-2294, CVE-2023-5217<!----> |
| **Réparée** à tous les niveaux | <!--used:1:repaired-->CVE-2022-22620, CVE-2023-32373, CVE-2025-24200, CVE-2025-43200, CVE-2026-86950, CVE-2026-111497<!----> |

<details><summary>Ce que fait chaque niveau</summary>

| Niveau | Ce qu’il ajoute | Ce que vous perdez |
|---|---|---|
| **1 Équilibré** | Des correctifs pour des failles d’iOS même : certificats de serveur, données web compressées, dessin des lettres, animations web, sauvegardes, renvoi d’iMessages, USB quand le téléphone est verrouillé. Seulement les formats d’image courants dans Safari, Mail et les apps de messagerie (jusqu’à iOS 17.1). Les images WebP, TIFF et DNG sont vérifiées avant qu’iOS les ouvre. Les pages web perdent l’accès direct au matériel et les compilateurs JavaScript optimisants | Les calculs lourds dans les pages web sont 2 à 10 fois plus lents. Les fichiers PDF affichés comme images dans les pages web, les aperçus automatiques des cartes de l’app Cartes dans iMessage, et XSLT |
| **2 Renforcé** | Pas de WebGL ni de WebGPU, pas de Web Audio, pas de fonctions web peu utilisées, pas d’aperçus de modèles 3D, pas de restauration de sauvegardes depuis un ordinateur, AirDrop demande avant chaque fichier | Certains jeux et plans en 3D, des outils audio et l’envoi de dossiers sur des sites web, ainsi que le chiffrement de bout en bout de certains appels dans le navigateur. La restauration depuis un ordinateur, tant que vous ne l’autorisez pas ; vous pouvez toujours sauvegarder. Un toucher pour les fichiers AirDrop de vos propres appareils |
| **3 Fort** | Aucun compilateur JavaScript, pas de WebAssembly | Les calculs lourds sont 4 à 50 fois plus lents, et quelques apps web cessent de fonctionner |
| **4 Maximal** | Le mode Isolement d’Apple pour les pages web (iOS 16 ou ultérieur), pas de WebRTC. Siri, l’affichage du jour et la recherche sont désactivés tant que le téléphone est verrouillé | Les appels dans le navigateur, les polices web, le stockage hors ligne et les envois qui lisent votre fichier. Certains sites modernes restent incomplets. Certains calculs sont jusqu’à 100 fois plus lents |

</details>

¹ Sans ses parties faites de composants web, qui ne fonctionnent pas dans le mode Isolement d’Apple. ² Non mesuré au niveau 2, qui utilise les mêmes compilateurs que le niveau 1.

La **Configuration personnelle** pose au plus dix questions simples, par exemple si vous passez des appels dans le navigateur, et choisit les réglages d’après vos réponses. Chaque protection a aussi son propre interrupteur dans **Avancé**.

## Installation

1. Téléchargez le fichier `.deb` depuis la page [Releases](https://github.com/Yousef-Dev921/Hisn/releases) et ouvrez-le dans Sileo ou Zebra, ou exécutez `dpkg -i` en root.
2. Dans votre app de jailbreak, touchez une fois **Redémarrer l'environnement**, pour que les services système reçoivent aussi les correctifs.
3. Ouvrez **Réglages → Hisn** et répondez aux questions, ou passez-les.

Les pages suivent la langue de votre téléphone (16 langues). Après un changement, Hisn propose de fermer les apps en pause en arrière-plan, pour qu’elles démarrent avec les nouveaux réglages quand vous les rouvrez. Les apps en cours d’utilisation ne sont jamais touchées. Dans une app en pause, un texte que vous n’avez pas enregistré ou envoyé peut toutefois être perdu.

Si un site ou une app se comporte mal, choisissez d’abord un niveau inférieur. `hisnctl disable` désactive Hisn pour toutes les apps que vous ouvrez ensuite. Si Hisn lui-même plante trois fois au démarrage, il se désactive et Réglages vous le signale.

## Ce qu’il ne peut pas faire

- Corriger les failles du noyau, des pilotes ou de la plupart des services système. Cela comprend les failles que [Dopamine et TrollStore utilisent eux-mêmes](../DESIGN.md#flaws-that-the-jailbreak-and-trollstore-use-themselves).
- Arrêter un attaquant qui contrôle déjà le téléphone.
- Protéger les pages web dans les quelques anciennes apps qui utilisent encore UIWebView d’Apple, les décodeurs d’images qu’une app embarque, ni quoi que ce soit quand le téléphone est en mode sans échec ou, après un redémarrage, tant que vous n’avez pas réactivé le jailbreak.
- Agir dans BlastDoor, le processus isolé dans lequel iOS lit les iMessages.
- Prouver qu’un téléphone est sain. Le contrôle de sécurité recherche seulement les traces publiées de logiciels espions connus.

Un exemple des limites : sous iOS 16.2 à 16.5.1, le kit d’espionnage Coruna entrait par CVE-2023-43000. Hisn entrave cette faille à partir du niveau 3, mais ne la ferme pas.

Aucun exploit réel n’a été utilisé pour les tests : « fermée » signifie que la fonction contenant le code défectueux avait disparu ou que des données dangereuses ont été refusées, et « réparée » que le code corrigé était en place. « Pas de correctif » ne veut pas dire vulnérabilité prouvée, car Apple n’indique pas quand une faille est apparue. [Ce qui a été testé, et comment](../TESTING.md)

<details><summary><b>Ligne de commande</b></summary>

```
hisnctl status            réglages et éléments installés
hisnctl level 1|2|3|4     choisir un niveau
hisnctl verify            Hisn est-il vraiment actif dans les apps ouvertes ?
hisnctl restart           fermer les apps en pause qui utilisent encore les anciens réglages
hisnctl report            ce qui fonctionne sur cette version d’iOS, en texte à envoyer
hisnctl audit             CVE connues que votre version d’iOS ne corrige pas
hisnctl scan              chercher des traces d’attaques connues (ne modifie rien)
hisnctl check FILE        vérifier une image WebP, TIFF ou DNG ou une police avant de l’ouvrir
hisnctl harden --check    autorisations de fichiers risquées et réglages SSH
hisnctl disable | enable  tout désactiver ou réactiver
```

`status`, `audit` et `check` fonctionnent sans root ; les autres commandes en ont besoin (`sudo`). Avec `--json`, la plupart produisent une sortie lisible par une machine.

</details>

## Compiler et participer

Il vous faut un Mac avec Xcode, [Theos](https://theos.dev) dans `~/theos`, `brew install ldid xz` et `iPhoneOS16.5.sdk` de [theos/sdks](https://github.com/theos/sdks) dans `~/theos/sdks`. Lancez ensuite `make package FINALPACKAGE=1`. `make test` n’a besoin que de Xcode et lance tous les tests qu’un Mac peut exécuter.

[Contribuer](../../CONTRIBUTING.md) · [Ajouter un correctif](../ADDING_A_FIX.md) · [Signaler un problème de sécurité](../../SECURITY.md) · [Comment fonctionne Hisn, et pourquoi](../DESIGN.md) · [La base de données des CVE](../../db/README.md) · [Changements](../../CHANGELOG.md)

Licence MIT, également pour le décodeur brotli de Google dans `fixes/brotli`. Données : avis de sécurité d’Apple, commits de WebKit, liste des failles exploitées de la CISA et rapports de Google sur Coruna et DarkSword.

<p align="center">Développeur : <a href="https://x.com/yousef_dev921">@yousef_dev921</a></p>
<p align="center"><sub>Fait avec ❤️ en Arabie saoudite</sub></p>
