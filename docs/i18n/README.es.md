<p align="center"><img src="../images/icon.png" width="104" alt=""></p>
<h1 align="center">Hisn · حصن</h1>
<p align="center"><b>Protege los iPhone y iPad con jailbreak de muchas vulnerabilidades conocidas de iOS.</b><br>De código abierto, para jailbreaks rootless. No se modifica ningún archivo de iOS ni del jailbreak.</p>
<p align="center"><a href="../../README.md">English</a> · <a href="README.ar.md">العربية</a> · <a href="README.zh-Hans.md">简体中文</a> · <a href="README.zh-Hant.md">繁體中文</a> · <b>Español</b> · <a href="README.fr.md">Français</a> · <a href="README.de.md">Deutsch</a> · <a href="README.it.md">Italiano</a> · <a href="README.pt-BR.md">Português</a> · <a href="README.ru.md">Русский</a> · <a href="README.tr.md">Türkçe</a> · <a href="README.hi.md">हिन्दी</a> · <a href="README.id.md">Indonesia</a> · <a href="README.vi.md">Tiếng Việt</a> · <a href="README.ja.md">日本語</a> · <a href="README.ko.md">한국어</a></p>

<p align="center">
<picture><source media="(prefers-color-scheme: dark)" srcset="../images/home-dark.png"><img src="../images/home.png" width="200" alt="Hisn en Ajustes"></picture>
<picture><source media="(prefers-color-scheme: dark)" srcset="../images/setup-dark.png"><img src="../images/setup.png" width="200" alt="Configuración personal"></picture>
<picture><source media="(prefers-color-scheme: dark)" srcset="../images/levels-dark.png"><img src="../images/levels.png" width="200" alt="Nivel de protección"></picture>
<picture><source media="(prefers-color-scheme: dark)" srcset="../images/report-dark.png"><img src="../images/report.png" width="200" alt="Informe de vulnerabilidades"></picture>
</p>

Un teléfono con jailbreak suele quedarse en una versión antigua de iOS, así que las vulnerabilidades que Apple ha corregido después siguen abiertas. Hisn cierra decenas de ellas y hace que muchas más sean más difíciles de aprovechar: en páginas web, mensajes, imágenes y conexiones. Nada queda funcionando en segundo plano.

> **Hisn no sustituye a una actualización de iOS.** La mayoría de las vulnerabilidades conocidas, sobre todo las del kernel, no se pueden corregir desde un jailbreak. Para cada CVE, Hisn dice claramente si ayuda o no.

## Qué cubre

| iOS | Procesadores |
|---|---|
| **De 15.0 a 17.3.1** | todos |
| **De 17.4 a 18.7.1** | hasta el A13 |
| **De 26.0 a 26.0.1** | A12 y A13 |

Son las versiones que admite Dopamine 3. Probado en un iPhone 14 con iOS 16.5; para las demás versiones comparamos las fuentes publicadas por Apple. [Qué funciona en tu versión](../VERSIONS.md)

| Vulnerabilidades registradas en | ≤ 2021 | 2022 | 2023 | 2024 | 2025 | 2026 | Total |
|---|---|---|---|---|---|---|---|
| CVE en la base de datos | <!--year:2021-->83<!----> | <!--year:2022-->287<!----> | <!--year:2023-->327<!----> | <!--year:2024-->300<!----> | <!--year:2025-->343<!----> | <!--year:2026-->865<!----> | <!--total-->2205<!----> |

## Necesitamos tu ayuda

Hasta ahora, Hisn solo ha funcionado en un único dispositivo. Hacen falta sobre todo informes de iPad, de procesadores A8 a A11 y de iOS 15.0 a 15.3, 17, 18 y 26. [Los informes que más faltan](../VERSIONS.md#most-wanted-reports)

1. Abre un sitio web en Safari y abre Mensajes. Después abre **Ajustes → Hisn → Ayudar a mejorar Hisn**. En unos segundos verás lo que funciona en tu versión.
2. Lee el texto. Hisn no envía nada por su cuenta. El texto indica el modelo de tu dispositivo, la versión de iOS y los ajustes de Hisn, pero no incluye apps, cuentas ni archivos.
3. Toca **Continuar en GitHub**. Si no tienes cuenta de GitHub, toca **Copiar o compartir** y envía el texto a [@yousef_dev921](https://x.com/yousef_dev921) en X.

Dos informes sin problemas, de dos personas distintas, confirman una versión para un tipo de procesador.

[Corregir o añadir un CVE](https://github.com/Yousef-Dev921/Hisn/issues/new?template=claim.yml) · [Informar de un problema](https://github.com/Yousef-Dev921/Hisn/issues/new?template=problem.yml) · [Añadir una corrección](../ADDING_A_FIX.md)

## Cuatro niveles

| | 1 Equilibrado | 2 Reforzado | 3 Fuerte | 4 Máximo |
|---|---|---|---|---|
| **Qué notas** | Nada en los sitios normales | Sin funciones web poco usadas, nada va más lento | Las apps web son alrededor de un tercio más lentas | Los sitios web se ven más sencillos |
| **Cerrada** | <!--16.5:1:blocked-->41<!----> | <!--16.5:2:blocked-->66<!----> | <!--16.5:3:blocked-->79<!----> | <!--16.5:4:blocked-->83<!----> |
| **Reparada** | <!--16.5:1:repaired-->6<!----> | <!--16.5:2:repaired-->5<!----> | <!--16.5:3:repaired-->5<!----> | <!--16.5:4:repaired-->5<!----> |
| **Dificultada** | <!--16.5:1:reduced-->10<!----> | <!--16.5:2:reduced-->63<!----> | <!--16.5:3:reduced-->100<!----> | <!--16.5:4:reduced-->144<!----> |
| Usadas en ataques reales: cerradas + reparadas + dificultadas | <!--16.5:1:xblocked-->8<!----> + <!--16.5:1:xrepaired-->4<!----> + <!--16.5:1:xreduced-->4<!----> | <!--16.5:2:xblocked-->8<!----> + <!--16.5:2:xrepaired-->4<!----> + <!--16.5:2:xreduced-->6<!----> | <!--16.5:3:xblocked-->9<!----> + <!--16.5:3:xrepaired-->4<!----> + <!--16.5:3:xreduced-->8<!----> | <!--16.5:4:xblocked-->10<!----> + <!--16.5:4:xrepaired-->4<!----> + <!--16.5:4:xreduced-->8<!----> |
| Funciones web disponibles, de 24 probadas | 24 | 22 | 21 | 16 |
| Speedometer 3.0 (sin Hisn: 15.4)¹ | 15.4 | como el nivel 1² | 10.5 | 8.8 |

Las cifras son para iOS 16.5, que no tiene corrección para <!--16.5:open-->1639<!----> CVE conocidos, <!--16.5:xopen-->37<!----> de ellos usados en ataques reales. **Cerrada:** un ataque no puede llegar a la vulnerabilidad. **Reparada:** Hisn corrige el propio fallo en las apps, las páginas web y los servicios del sistema a los que llega; en los demás sigue presente. **Dificultada:** al ataque le falta algo que necesita, pero puede encontrar otro camino. **[Cada CVE en cada nivel, y en qué se basa la afirmación](../COVERAGE.md)**

Estas vulnerabilidades se han usado en ataques reales. Hisn las cierra o repara en la mayoría de las versiones de iOS que las tienen; el **Informe de vulnerabilidades**, en Ajustes, muestra cuáles afectan a la tuya.

| Usadas en ataques reales | CVE |
|---|---|
| **Cerrada** desde el nivel 1 | <!--used:1:blocked-->CVE-2022-42856, CVE-2023-23529, CVE-2023-32439, CVE-2023-37450, CVE-2023-41993, CVE-2023-42917, CVE-2024-23222, CVE-2024-44308, CVE-2025-43529, CVE-2026-125350<!----> |
| **Cerrada** desde el nivel 3 | <!--used:3:blocked-->CVE-2022-48503, CVE-2023-32435, CVE-2023-43010<!----> |
| **Cerrada** en el nivel 4 | <!--used:4:blocked-->CVE-2022-2294, CVE-2023-5217<!----> |
| **Reparada** en todos los niveles | <!--used:1:repaired-->CVE-2022-22620, CVE-2023-32373, CVE-2025-24200, CVE-2025-43200, CVE-2026-86950, CVE-2026-111497<!----> |

<details><summary>Qué hace cada nivel</summary>

| Nivel | Lo que añade | Lo que pierdes |
|---|---|---|
| **1 Equilibrado** | Correcciones para vulnerabilidades del propio iOS: certificados de servidor, datos web comprimidos, dibujo de letras, animaciones web, copias de seguridad, iMessages reenviados, USB con el teléfono bloqueado. Solo formatos de imagen habituales en Safari, Mail y las apps de mensajería (hasta iOS 17.1). Las imágenes WebP, TIFF y DNG se comprueban antes de que iOS las abra. Las páginas web pierden el acceso directo al hardware y los compiladores JavaScript optimizadores | Los cálculos pesados en páginas web son entre 2 y 10 veces más lentos. Los archivos PDF como imágenes en páginas web, las previsualizaciones automáticas de pases de Cartera en iMessage y XSLT |
| **2 Reforzado** | Sin WebGL ni WebGPU, sin Web Audio, sin funciones web poco usadas, sin previsualizaciones de modelos 3D, sin restauración de copias de seguridad desde un ordenador, AirDrop pregunta antes de cada archivo | Algunos juegos y mapas en 3D, herramientas de audio y subidas de carpetas en sitios web, y el cifrado de extremo a extremo en algunas llamadas del navegador. Restaurar desde un ordenador, hasta que lo permitas; puedes seguir haciendo copias de seguridad. Un toque para los archivos de AirDrop de tus propios dispositivos |
| **3 Fuerte** | Ningún compilador JavaScript, sin WebAssembly | Los cálculos pesados son entre 4 y 50 veces más lentos, y algunas apps web dejan de funcionar |
| **4 Máximo** | El modo de aislamiento de Apple para las páginas web (iOS 16 o posterior), sin WebRTC. Siri, la visualización Hoy y Buscar están desactivados mientras el teléfono está bloqueado | Las llamadas en el navegador, los tipos de letra web, el almacenamiento sin conexión y las subidas que leen tu archivo. Algunos sitios modernos quedan incompletos. Algunos cálculos son hasta 100 veces más lentos |

</details>

¹ Sin sus partes hechas con componentes web, que no funcionan en el modo de aislamiento de Apple. ² No se midió en el nivel 2, que usa los mismos compiladores que el nivel 1.

La **Configuración personal** hace como máximo diez preguntas sencillas, por ejemplo si haces llamadas en el navegador, y elige los ajustes según tus respuestas. Cada protección tiene además su propio interruptor en **Avanzado**.

## Instalación

1. Descarga el archivo `.deb` de la página [Releases](https://github.com/Yousef-Dev921/Hisn/releases) y ábrelo en Sileo o Zebra, o ejecuta `dpkg -i` como root.
2. En tu app de jailbreak, toca una vez **Reiniciar espacio de usuario**, para que los servicios del sistema también reciban las correcciones.
3. Abre **Ajustes → Hisn** y responde a las preguntas, o sáltatelas.

Las páginas siguen el idioma de tu teléfono (16 idiomas). Después de un cambio, Hisn ofrece cerrar las apps en pausa en segundo plano, para que se inicien con los nuevos ajustes cuando las abras. Las apps en uso no se tocan nunca. En una app en pausa puede perderse el texto que no hayas guardado o enviado.

Si un sitio o una app funciona mal, elige primero un nivel más bajo. `hisnctl disable` desactiva Hisn en todas las apps que abras a partir de entonces. Si el propio Hisn falla tres veces al iniciarse, se desactiva y Ajustes te avisa.

## Qué no puede hacer

- Corregir vulnerabilidades del kernel, de los controladores o de la mayoría de los servicios del sistema. Esto incluye las vulnerabilidades que [usan los propios Dopamine y TrollStore](../DESIGN.md#flaws-that-the-jailbreak-and-trollstore-use-themselves).
- Detener a un atacante que ya controla el teléfono.
- Proteger las páginas web dentro de las pocas apps antiguas que aún usan UIWebView de Apple, los decodificadores de imagen que una app incluye por su cuenta, ni nada mientras el teléfono está en modo seguro o, tras un reinicio, hasta que vuelvas a activar el jailbreak.
- Actuar dentro de BlastDoor, el proceso aislado en el que iOS lee los iMessages.
- Demostrar que un teléfono está limpio. La revisión de seguridad solo busca rastros publicados de programas espía conocidos.

Un ejemplo de los límites: en iOS 16.2 a 16.5.1, el kit espía Coruna entraba por CVE-2023-43000. Hisn lo dificulta a partir del nivel 3, pero no lo cierra.

No se usó ningún exploit real en las pruebas: «cerrada» significa que la función con el código defectuoso había desaparecido o que se rechazaron datos dañinos, y «reparada», que el código corregido estaba en su sitio. «Sin corrección» no significa vulnerabilidad demostrada, porque Apple no dice cuándo apareció un fallo. [Qué se probó y cómo](../TESTING.md)

<details><summary><b>Línea de comandos</b></summary>

```
hisnctl status            ajustes y componentes instalados
hisnctl level 1|2|3|4     elegir un nivel
hisnctl verify            ¿está Hisn realmente activo en las apps abiertas?
hisnctl restart           cerrar las apps en pausa que aún usan los ajustes anteriores
hisnctl report            qué funciona en esta versión de iOS, como texto para enviar
hisnctl audit             CVE conocidos que tu versión de iOS no corrige
hisnctl scan              buscar rastros de ataques conocidos (no cambia nada)
hisnctl check FILE        revisar una imagen WebP, TIFF o DNG o un tipo de letra antes de abrirlo
hisnctl harden --check    permisos de archivos arriesgados y ajustes de SSH
hisnctl disable | enable  desactivar o activar todo
```

`status`, `audit` y `check` funcionan sin root; los demás comandos lo necesitan (`sudo`). Con `--json`, la mayoría da una salida legible por máquina.

</details>

## Compilar y colaborar

Necesitas un Mac con Xcode, [Theos](https://theos.dev) en `~/theos`, `brew install ldid xz` y `iPhoneOS16.5.sdk` de [theos/sdks](https://github.com/theos/sdks) en `~/theos/sdks`. Después ejecuta `make package FINALPACKAGE=1`. `make test` solo necesita Xcode y ejecuta todas las pruebas que un Mac puede hacer.

[Cómo contribuir](../../CONTRIBUTING.md) · [Añadir una corrección](../ADDING_A_FIX.md) · [Informar de un problema de seguridad](../../SECURITY.md) · [Cómo funciona Hisn y por qué](../DESIGN.md) · [La base de datos de CVE](../../db/README.md) · [Cambios](../../CHANGELOG.md)

Licencia MIT, también para el decodificador brotli de Google en `fixes/brotli`. Datos: avisos de seguridad de Apple, commits de WebKit, la lista de vulnerabilidades explotadas de CISA y los informes de Google sobre Coruna y DarkSword.

<p align="center">Desarrollador: <a href="https://x.com/yousef_dev921">@yousef_dev921</a></p>
<p align="center"><sub>Hecho con ❤️ en Arabia Saudí</sub></p>
