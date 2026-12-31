<p align="center"><img src="../images/icon.png" width="104" alt=""></p>
<h1 align="center">Hisn · حصن</h1>
<p align="center"><b>Un tweak de seguridad para jailbreaks rootless:<br>parches y mitigaciones para vulnerabilidades conocidas de iOS.</b><br>iPhone y iPad · iOS 15.0 a 18.7.1 y 26.0 a 26.0.1</p>
<p align="center"><a href="#instalación"><b>Instalar</b></a> · <a href="#funciones">Funciones</a> · <a href="#niveles-de-protección">Niveles de protección</a> · <a href="#limitaciones">Limitaciones</a> · <a href="../COVERAGE.md">Lista de CVE</a> · <a href="#documentación">Documentación</a></p>
<p align="center"><sub><a href="../../README.md">English</a> · <a href="README.ar.md">العربية</a> · <a href="README.zh-Hans.md">简体中文</a> · <a href="README.zh-Hant.md">繁體中文</a> · <b>Español</b> · <a href="README.fr.md">Français</a> · <a href="README.de.md">Deutsch</a> · <a href="README.it.md">Italiano</a> · <a href="README.pt-BR.md">Português (Brasil)</a> · <a href="README.ru.md">Русский</a> · <a href="README.tr.md">Türkçe</a> · <a href="README.hi.md">हिन्दी</a> · <a href="README.id.md">Bahasa Indonesia</a> · <a href="README.vi.md">Tiếng Việt</a> · <a href="README.ja.md">日本語</a> · <a href="README.ko.md">한국어</a></sub></p>

Los dispositivos con jailbreak suelen quedarse en una versión antigua de iOS, donde siguen abiertas vulnerabilidades que Apple ha corregido después. Hisn protege las partes de iOS que procesan datos no fiables: WebKit, la decodificación de imágenes, iMessage, TLS, AirDrop y las copias de seguridad.

Estas son las cifras de CVE que Hisn cubre en el conjunto de las versiones de iOS compatibles y de los niveles de protección:

<div align="center">

| CVE cubiertas | Bloqueadas o parcheadas | Cubiertas y explotadas activamente |
|:---:|:---:|:---:|
| **<!--covered-->188<!---->** | **<!--stopped-->149<!---->** | **<!--xcovered-->28<!---->** |

</div>

Las CVE cubiertas que no están bloqueadas ni parcheadas están mitigadas.

Cuando Hisn solo desactiva una función o un compilador y nada demuestra que eso afecte a una CVE, se trata de refuerzo general: no se cuenta como cubierta.

> [!IMPORTANT]
> Hisn no sustituye a las actualizaciones de iOS. Las vulnerabilidades del kernel y la mayoría de los fallos de los servicios del sistema no se pueden corregir desde un tweak.

## Funciones

Cuatro niveles de protección, desde uno sin cambios apreciables en el uso normal hasta el modo de aislamiento de Apple para páginas web. Cada protección tiene además su propio interruptor.

| Área | Qué hace Hisn |
|---|---|
| **Refuerzo de WebKit** | Compiladores JIT optimizadores desactivados en todos los niveles, JIT completamente desactivado a partir del nivel 3, y WebGL, Web Audio, WebRTC, XSLT y otras funciones desactivadas según el nivel |
| **Parches** | Parches en memoria para vulnerabilidades de las bibliotecas de Apple, como las de certificados TLS (CVE-2026-114015), Brotli (CVE-2026-111497), renderizado de tipos de letra (CVE-2026-86950) e iMessage (CVE-2025-43200). De ellos, solo el de TLS cuenta como parcheado; los demás cuentan como mitigados, y el de iMessage se basa en un análisis externo de la corrección de Apple. |
| **Imágenes** | En las páginas web, Mail, Mensajes, WhatsApp, Telegram y Signal, los archivos WebP, TIFF y DNG se comprueban antes de que iOS los decodifique. Hasta iOS 17.1, ahí solo se abren los formatos de imagen comunes |
| **Informe de vulnerabilidades** | Un informe con el estado de cada CVE que tu versión de iOS no corrige, a partir de una base de datos de <!--total-->2205<!----> CVE de los avisos de seguridad de Apple, en su mayoría de 2021 en adelante |
| **Análisis de seguridad** | Un análisis de rastros publicados del kit de exploits Coruna y de la cadena de exploits DarkSword, contraseñas predeterminadas, ajustes de SSH y permisos de archivo |

- Ningún daemon en ejecución permanente y ningún cambio en los archivos de sistema de iOS.
- El propietario y los permisos de los archivos del jailbreak solo cambian si ejecutas `sudo hisnctl harden --fix` (`--undo` los restaura).
- Algunas protecciones cambian ajustes propios de iOS, y al eliminar Hisn se restauran.
- El nivel 1 obtiene la misma puntuación en Speedometer 3.0 que un dispositivo sin Hisn.
- Ajustes en 16 idiomas y `hisnctl` para la línea de comandos.

## Versiones compatibles

| iOS | Procesadores |
|---|---|
| 15.0 a 17.3.1 | todos |
| 17.4 a 18.7.1 | hasta el A13 |
| 26.0 a 26.0.1 | A12 y A13 |

Son las versiones que admite Dopamine 3. Hisn se ha probado en un iPhone 14 con iOS 16.5 y Dopamine 3.0.13; otros jailbreaks, como palera1n (rootless) y RootHide, no se han probado. La compatibilidad con las demás versiones se basa en el código fuente de WebKit y los SDK publicados por Apple; consulta [qué se espera que funcione en cada versión](../VERSIONS.md).

## Instalación

Hisn necesita un jailbreak rootless con ElleKit y PreferenceLoader.

1. Descarga el `.deb` de la [última versión](https://github.com/Yousef-Dev921/Hisn/releases/latest) e instálalo con Sileo o Zebra, o ejecuta `dpkg -i` como root.
2. Toca **Reiniciar espacio de usuario** en tu app de jailbreak, para que también se parcheen los servicios del sistema en ejecución.
3. Abre **Ajustes → Hisn** y elige un nivel, o deja que la **Configuración rápida** elija los ajustes con un máximo de 10 preguntas.

Después de un cambio, hay que cerrar y volver a abrir las apps abiertas. Hisn puede cerrar por ti las que están suspendidas en segundo plano.

### Solución de problemas

- Si un sitio o una app deja de funcionar, elige un nivel más bajo o desactiva una sola protección en **Avanzado**.
- `sudo hisnctl disable` desactiva Hisn; en las apps ya abiertas sigue activo hasta que se vuelvan a abrir.
- Hisn se desactiva solo si su arranque provoca tres fallos en 24 horas.
- Los fallos de las apps de la App Store y de las instaladas por sideloading (excepto WhatsApp, Telegram y Signal) no cuentan, para que una app no pueda desactivar la protección; si una de esas apps deja de abrirse, desactiva **Protección** en **Ajustes → Hisn** o ejecuta `sudo hisnctl disable`.

### Desinstalación

Elimina Hisn en Sileo o Zebra y después reinicia el espacio de usuario. Al eliminarlo, también se restauran los ajustes de iOS que Hisn había cambiado. Si ejecutaste `hisnctl harden --fix` y quieres recuperar los permisos de archivo anteriores, ejecuta `sudo hisnctl harden --undo` antes de eliminar Hisn.

> [!WARNING]
> Elimina Hisn antes de quitar el jailbreak. De lo contrario, el nivel 4 deja activado el modo de aislamiento para las páginas web y desactivadas Siri, la visualización Hoy y la búsqueda en la pantalla bloqueada, y desde el nivel 2 AirDrop sigue preguntando antes de cada archivo.

## Niveles de protección

| | 1 Equilibrado | 2 Reforzado | 3 Fuerte | 4 Máximo |
|---|---|---|---|---|
| Cambio apreciable | Ninguno en sitios normales | 3D y herramientas de audio de sitios web desactivados, AirDrop siempre pregunta, sin restauración desde un ordenador | Apps web alrededor de un 30 % más lentas | Los sitios web se ven más sencillos |
| CVE bloqueadas | <!--16.5:1:blocked-->42<!----> | <!--16.5:2:blocked-->64<!----> | <!--16.5:3:blocked-->76<!----> | <!--16.5:4:blocked-->80<!----> |
| CVE parcheadas | <!--16.5:1:repaired-->1<!----> | <!--16.5:2:repaired-->1<!----> | <!--16.5:3:repaired-->1<!----> | <!--16.5:4:repaired-->1<!----> |
| CVE mitigadas | <!--16.5:1:reduced-->14<!----> | <!--16.5:2:reduced-->20<!----> | <!--16.5:3:reduced-->21<!----> | <!--16.5:4:reduced-->34<!----> |
| Con explotación activa: bloqueadas + parcheadas + mitigadas | <!--16.5:1:xblocked-->8<!----> + <!--16.5:1:xrepaired-->0<!----> + <!--16.5:1:xreduced-->8<!----> | <!--16.5:2:xblocked-->8<!----> + <!--16.5:2:xrepaired-->0<!----> + <!--16.5:2:xreduced-->9<!----> | <!--16.5:3:xblocked-->8<!----> + <!--16.5:3:xrepaired-->0<!----> + <!--16.5:3:xreduced-->10<!----> | <!--16.5:4:xblocked-->9<!----> + <!--16.5:4:xrepaired-->0<!----> + <!--16.5:4:xreduced-->11<!----> |
| CVE con solo refuerzo general (no se cuentan) | <!--16.5:1:general-->0<!----> | <!--16.5:2:general-->37<!----> | <!--16.5:3:general-->73<!----> | <!--16.5:4:general-->90<!----> |
| Funciones web que siguen funcionando, de 24 probadas | 24 | 22 | 21 | 16 |
| Speedometer 3.0 (15.4 sin Hisn)¹ | 15.4 | mismo JIT que el nivel 1 | 10.5 | 8.8 |

Las cifras son para iOS 16.5, que no tiene la corrección de Apple para <!--16.5:open-->1642<!----> CVE conocidas, <!--16.5:xopen-->38<!----> de ellas explotadas activamente.

¹ Sin las subpruebas que usan componentes web, que no funcionan en el modo de aislamiento.

<details><summary><b>Qué cambia en cada nivel</b></summary>

| Nivel | Protección | Inconvenientes |
|---|---|---|
| 1 Equilibrado | Todos los parches. Compiladores JIT optimizadores desactivados. Solo formatos de imagen comunes (hasta iOS 17.1), con comprobación de WebP, TIFF y DNG. Sin acceso a IOKit para las páginas web (iOS 16 y posteriores). Sin XSLT | Los cálculos pesados en páginas web son entre 2 y 10 veces más lentos. Sin archivos PDF como imágenes en páginas web (iOS 16 y posteriores), sin previsualizaciones automáticas de pases de Cartera, esferas de reloj ni pedidos en iMessage. Algunas páginas XML antiguas pierden su formato (XSLT) |
| 2 Reforzado | WebGL, WebGPU, Web Audio y las funciones web poco usadas, desactivados. Sin previsualizaciones de modelos 3D (USDZ, Reality). Sin restauración de copias de seguridad desde un ordenador. AirDrop pregunta antes de cada archivo | Algunos juegos 3D, mapas, herramientas de audio y subidas de carpetas en sitios web no funcionan, y algunas llamadas del navegador no tienen cifrado de extremo a extremo. Para restaurar, primero hay que permitirlo; hacer copias de seguridad sigue funcionando |
| 3 Fuerte | JIT y WebAssembly desactivados | Los cálculos pesados son entre 4 y 50 veces más lentos, y unas pocas apps web no funcionan |
| 4 Máximo | El modo de aislamiento de Apple para páginas web (iOS 16 y posteriores). WebRTC desactivado. Sin Siri, visualización Hoy ni búsqueda con el dispositivo bloqueado | Sin llamadas en el navegador, la mayoría de los tipos de letra web no se cargan, sin almacenamiento sin conexión, algunas subidas de archivos no funcionan. Las fórmulas matemáticas aparecen como texto sin formato, y los formatos de vídeo e imagen menos comunes no se cargan. Algunos sitios modernos se ven incompletos. Algunos cálculos son hasta 100 veces más lentos |

</details>

### Qué significan los estados

| Estado | Significado |
|---|---|
| Bloqueada | No se puede llegar al código vulnerable por la vía de ataque que cubre Hisn, o los datos mal formados se rechazan antes de llegar a él |
| Parcheada | Hisn corrige el fallo en la memoria, en las apps, las páginas web y la mayoría de los servicios del sistema. Los servicios que no cargan tweaks siguen siendo vulnerables |
| Mitigada | Más difícil de atacar, pero no corregida. Hisn cierra una vía hacia el fallo, o quita algo que un ataque contra él necesita, y algo que se sabe de esta CVE demuestra que esto importa. Un ataque aún puede funcionar |
| Refuerzo general | Hisn ha desactivado una función o un compilador, pero nada demuestra que eso cambie algo para este fallo. No se cuenta como mitigada ni cubierta: considera la CVE abierta |

Desactivar componentes también puede proteger frente a fallos en ellos que aún no son públicos. La [lista de CVE](../COVERAGE.md) enumera todas las CVE que Hisn cubre o puede detectar, con su estado en cada nivel y las pruebas en que se basa, y las explotadas activamente que no cubre en iOS 16.5. `hisnctl audit --all` enumera todas las CVE que tu versión de iOS no corrige. [NOT_COVERED.md](../NOT_COVERED.md) enumera las CVE que Hisn no cubre en ninguna versión de iOS; no incluye las que cubre solo en algunas versiones.

<details><summary><b>Partes de iOS con más CVE cubiertas, en el conjunto de las versiones compatibles</b></summary>

*Apple suele nombrar solo «WebKit»; las funciones que aparecen aquí las ha deducido Hisn de las correcciones, no son una afirmación de Apple.*

<!--parts-->

| Componente | Protección (Nivel) | CVE |
|---|---|---|
| **Compiladores JIT optimizadores**<br>Convierten el código web que se usa a menudo en código máquina muy rápido. | JIT de JavaScript: Solo Baseline (1) | Bloqueada: 57, Mitigada: 2 |
| **WebAssembly**<br>Ejecuta código compilado en sitios web a gran velocidad, por ejemplo en juegos. | JIT de JavaScript: Desactivado (3) | Bloqueada: 32 |
| **WebGL**<br>Dibuja gráficos 3D en sitios web, por ejemplo en juegos y mapas. | Desactivado: Gráficos 3D (2)<br>Espacio de color de WebGL (1)<br>Modo de aislamiento para la web (4) | Bloqueada: 11, Mitigada: 3 |
| **Siri**<br>Escucha peticiones por voz, responde preguntas y controla apps. | Sin Siri ni visualización Hoy al estar bloqueado (4) | Mitigada: 13 |
| **Web Audio**<br>Crea y modifica sonido en sitios web, por ejemplo en juegos y herramientas de música. | Desactivado: Procesamiento de audio (2) | Bloqueada: 9 |
| **XSLT**<br>Da formato a páginas XML, por ejemplo en sitios web antiguos y en algunas fuentes RSS. | Desactivado: Páginas XML con formato (1) | Bloqueada: 7, Mitigada: 1 |
| **WebGPU**<br>Permite a los sitios web usar el chip gráfico para gráficos 3D y cálculos. | Desactivado: Gráficos 3D (2) | Bloqueada: 7 |
| **WebRTC**<br>Hace posibles las llamadas de voz y vídeo en el navegador. | Desactivado: Llamadas en el navegador (4)<br>Desactivado: Funciones web poco usadas (2) | Bloqueada: 5, Mitigada: 1 |

<!--/parts-->

</details>

<details><summary><b>CVE explotadas activamente que Hisn bloquea o parchea</b></summary>

En las versiones compatibles. El **Informe de vulnerabilidades**, en Ajustes, muestra las que afectan a la tuya.

| Estado | CVE |
|---|---|
| Bloqueada desde el nivel 1 | <!--used:1:blocked-->CVE-2022-42856, CVE-2023-23529, CVE-2023-32439, CVE-2023-37450, CVE-2023-41993, CVE-2023-42917, CVE-2024-23222, CVE-2024-44308, CVE-2025-43529, CVE-2026-125350<!----> |
| Bloqueada desde el nivel 3 | <!--used:3:blocked-->CVE-2022-48503, CVE-2023-32435<!----> |
| Bloqueada en el nivel 4 | <!--used:4:blocked-->CVE-2022-2294, CVE-2023-5217<!----> |
| Parcheada en todos los niveles | <!--used:1:repaired-->CVE-2022-22620, CVE-2023-32373<!----> |

</details>

## Limitaciones

- No se corrigen las vulnerabilidades del kernel, de los controladores ni de la mayoría de los servicios del sistema. Esto incluye las que [usan Dopamine y TrollStore](../DESIGN.md#vulnerabilities-used-by-dopamine-and-trollstore).
- Un atacante que ya ejecuta código fuera de la sandbox de las apps, o que tiene acceso root o acceso al kernel, puede desactivar Hisn.
- No hay protección en modo seguro ni, tras un reinicio, hasta que vuelvas a hacer el jailbreak.
- BlastDoor, el proceso en sandbox que analiza los iMessages, no carga tweaks, así que Hisn no se ejecuta en él.
- El proceso de GPU de WebKit, que probablemente dibuja el texto de las páginas web, no carga tweaks. El parche de tipos de letra (CVE-2026-86950) no llega a él.
- A partir de iOS 17, un tipo de letra dentro de una imagen SVG puede cargarse incluso en el nivel 4.
- Las comprobaciones de imágenes no se ejecutan en las extensiones de las apps, como las de notificaciones y de compartir de WhatsApp, Telegram y Signal.
- Las apps que aún usan UIWebView o que incluyen sus propios decodificadores de imagen no están cubiertas en esas partes.
- AirDrop: Hisn parchea el fallo de certificados (CVE-2026-114015), pero no un segundo método para remitentes desconocidos que en diciembre de 2026 no tenía corrección de Apple, y no puede ayudar si ya te han robado las claves de AirDrop. Pon AirDrop en Recepción desactivada cuando no lo uses ([detalles](../DESIGN.md#airdrop)).
- CVE-2023-43000, usada por Coruna en iOS 16.2 a 16.5.1, no está cubierta: a partir del nivel 3 solo hay refuerzo general, que no se cuenta.
- El análisis solo busca rastros publicados. Un resultado limpio no demuestra que un dispositivo nunca se haya visto comprometido.

Hisn se ha probado con archivos normales y mal formados, no con exploits reales. Una CVE cuenta como no corregida si tu versión de iOS no tiene la corrección de Apple; Apple no publica cuándo se introdujo un fallo. Consulta [cómo se ha probado Hisn](../TESTING.md).

## Informes de compatibilidad

Hisn usa funciones privadas de iOS que cambian entre versiones, así que los informes de otros dispositivos son bienvenidos, sobre todo de iPad, de dispositivos con A8 a A11 y de iOS 15.0 a 15.3, 17, 18 y 26 ([los que más faltan](../VERSIONS.md#most-wanted-reports)).

1. Abre un sitio web en Safari y abre Mensajes. Después ve a **Ajustes → Hisn → Ayudar a mejorar Hisn**.
2. Revisa el texto. Contiene el modelo y el procesador de tu dispositivo, las versiones de iOS y del jailbreak, los ajustes de Hisn, lo que funciona en tu dispositivo y cuántas imágenes y otros datos ha rechazado Hisn, pero no incluye cuentas, archivos ni nombres de apps. No se envía nada automáticamente.
3. Toca **Continuar en GitHub**. Si no tienes cuenta de GitHub, toca **Copiar o compartir** y envía el texto a [@yousef_dev921](https://x.com/yousef_dev921) en X.

Formularios: [Informe de compatibilidad](https://github.com/Yousef-Dev921/Hisn/issues/new?template=version.yml) · [Corregir o añadir una CVE](https://github.com/Yousef-Dev921/Hisn/issues/new?template=claim.yml) · [Informar de un problema](https://github.com/Yousef-Dev921/Hisn/issues/new?template=problem.yml)

## Línea de comandos

| Comando | Qué hace |
|---|---|
| `hisnctl status` | Ajustes y componentes instalados |
| `hisnctl level 1\|2\|3\|4` | Elegir el nivel de protección |
| `hisnctl verify` | Comprobar que Hisn está activo en las apps en ejecución |
| `hisnctl restart` | Cerrar las apps suspendidas que aún usan los ajustes anteriores |
| `hisnctl report` | Informe de compatibilidad de este dispositivo |
| `hisnctl audit` | CVE conocidas que esta versión de iOS no corrige |
| `hisnctl scan` | Buscar rastros de cadenas de exploits conocidas (solo lectura) |
| `hisnctl check FILE` | Comprobar una imagen WebP, TIFF o DNG o un tipo de letra |
| `hisnctl harden --check` | Buscar permisos de archivo inseguros, contraseñas predeterminadas, ajustes de SSH arriesgados y servidores de depuración |
| `hisnctl harden --fix` | Cambiar el propietario y los permisos de los archivos del jailbreak |
| `hisnctl harden --undo` | Restaurar su propietario y sus permisos anteriores |
| `hisnctl disable \| enable` | Desactivar o activar Hisn |

`status`, `audit` y `check` funcionan sin root; los demás comandos necesitan `sudo`. La mayoría de los comandos admite `--json`.

## Compilación

Necesitas un Mac con Xcode, [Theos](https://theos.dev) en `~/theos`, `iPhoneOS16.5.sdk` de [theos/sdks](https://github.com/theos/sdks) en `~/theos/sdks` y `brew install ldid xz`.

```sh
make package FINALPACKAGE=1
make test
```

## Documentación

| Página | Qué contiene |
|---|---|
| [Lista de CVE](../COVERAGE.md) | Cada CVE que Hisn cubre o puede detectar, con su estado en cada nivel y las pruebas en que se basa |
| [Versiones compatibles](../VERSIONS.md) | Qué se espera que funcione en cada versión de iOS y qué informes hacen falta |
| [Diseño](../DESIGN.md) | Cómo funciona Hisn |
| [Pruebas](../TESTING.md) | Qué se ha probado, cómo, y qué no |
| [Base de datos de CVE](../../db/README.md) | De dónde salen los datos y las reglas de cada estado |
| [Añadir un parche](../ADDING_A_FIX.md) | Cómo añadir un parche o una protección |
| [Cómo contribuir](../../CONTRIBUTING.md) | Cómo ayudar, compilar y probar |
| [Política de seguridad](../../SECURITY.md) | Cómo informar en privado de una vulnerabilidad de Hisn |
| [Registro de cambios](../../CHANGELOG.md) | Qué ha cambiado en cada versión |
| [Licencia](../../LICENSE) | MIT |

## Créditos

Los datos de las CVE proceden de los avisos de seguridad de Apple, los commits de WebKit, la lista KEV de la CISA e informes de Google Threat Intelligence y Kaspersky. Varios parches se basan en investigaciones públicas de [Calif](https://calif.io/research/airdrop) (AirDrop y renderizado de tipos de letra), de los autores de BoringSSLCertFix y cve-2026-114015-fix (certificados TLS), de Quarkslab (CVE-2025-24200) y de jaybird1291 (CVE-2025-43200); la comprobación del registro de apagado sigue el método iShutdown de Kaspersky. El decodificador Brotli de `fixes/brotli` es de Google. Hisn y el decodificador se publican bajo la [licencia MIT](../../LICENSE).

<p align="center">Desarrollador: <a href="https://x.com/yousef_dev921">@yousef_dev921</a></p>
<p align="center"><sub>Hecho con ❤️ en Arabia Saudí</sub></p>
