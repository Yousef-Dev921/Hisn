<p align="center"><img src="../images/icon.png" width="104" alt=""></p>
<h1 align="center">Hisn · حصن</h1>
<p align="center"><b>Protege iPhones e iPads com jailbreak contra muitas falhas conhecidas do iOS.</b><br>Código aberto, para jailbreaks rootless. Nenhum arquivo do iOS ou do jailbreak é alterado.</p>
<p align="center"><a href="../../README.md">English</a> · <a href="README.ar.md">العربية</a> · <a href="README.zh-Hans.md">简体中文</a> · <a href="README.zh-Hant.md">繁體中文</a> · <a href="README.es.md">Español</a> · <a href="README.fr.md">Français</a> · <a href="README.de.md">Deutsch</a> · <a href="README.it.md">Italiano</a> · <b>Português</b> · <a href="README.ru.md">Русский</a> · <a href="README.tr.md">Türkçe</a> · <a href="README.hi.md">हिन्दी</a> · <a href="README.id.md">Indonesia</a> · <a href="README.vi.md">Tiếng Việt</a> · <a href="README.ja.md">日本語</a> · <a href="README.ko.md">한국어</a></p>

<p align="center">
<picture><source media="(prefers-color-scheme: dark)" srcset="../images/home-dark.png"><img src="../images/home.png" width="200" alt="Hisn em Ajustes"></picture>
<picture><source media="(prefers-color-scheme: dark)" srcset="../images/setup-dark.png"><img src="../images/setup.png" width="200" alt="Configuração Pessoal"></picture>
<picture><source media="(prefers-color-scheme: dark)" srcset="../images/levels-dark.png"><img src="../images/levels.png" width="200" alt="Nível de Proteção"></picture>
<picture><source media="(prefers-color-scheme: dark)" srcset="../images/report-dark.png"><img src="../images/report.png" width="200" alt="Relatório de Vulnerabilidades"></picture>
</p>

Um telefone com jailbreak costuma ficar em uma versão antiga do iOS, por isso as falhas que a Apple corrigiu depois continuam abertas. O Hisn fecha dezenas delas e torna muitas outras mais difíceis de usar: em páginas web, mensagens, imagens e conexões. Nada fica rodando em segundo plano.

> **O Hisn não substitui uma atualização do iOS.** A maioria das falhas conhecidas, principalmente as do kernel, não pode ser corrigida a partir de um jailbreak. Para cada CVE, o Hisn diz abertamente se ajuda.

## O que ele abrange

| iOS | Processadores |
|---|---|
| **15.0 a 17.3.1** | todos |
| **17.4 a 18.7.1** | até o A13 |
| **26.0 a 26.0.1** | A12 e A13 |

Essas são as versões do Dopamine 3. Testado em um iPhone 14 com iOS 16.5; para as outras versões, comparamos as fontes publicadas pela Apple. [O que funciona na sua versão](../VERSIONS.md)

| Falhas registradas em | ≤ 2021 | 2022 | 2023 | 2024 | 2025 | 2026 | Todas |
|---|---|---|---|---|---|---|---|
| CVEs no banco de dados | <!--year:2021-->83<!----> | <!--year:2022-->287<!----> | <!--year:2023-->327<!----> | <!--year:2024-->300<!----> | <!--year:2025-->343<!----> | <!--year:2026-->865<!----> | <!--total-->2205<!----> |

## Precisamos da sua ajuda

Até agora, o Hisn só rodou em um único aparelho. Faltam principalmente relatórios de iPads, de processadores A8 a A11 e do iOS 15.0 a 15.3, 17, 18 e 26. [Relatórios mais procurados](../VERSIONS.md#most-wanted-reports)

1. Abra um site no Safari e abra o app Mensagens. Depois abra **Ajustes → Hisn → Ajudar a Melhorar o Hisn**. Em poucos segundos, você vê o que funciona na sua versão.
2. Leia o texto. O Hisn não envia nada por conta própria. O texto informa o modelo do aparelho, a versão do iOS e os ajustes do Hisn, mas nenhum app, conta ou arquivo.
3. Toque em **Continuar no GitHub**. Se você não tem conta no GitHub, toque em **Copiar ou Compartilhar** e envie o texto para [@yousef_dev921](https://x.com/yousef_dev921) no X.

Dois relatórios sem problemas, de duas pessoas diferentes, confirmam uma versão para um tipo de processador.

[Corrigir ou adicionar um CVE](https://github.com/Yousef-Dev921/Hisn/issues/new?template=claim.yml) · [Relatar um problema](https://github.com/Yousef-Dev921/Hisn/issues/new?template=problem.yml) · [Adicionar uma correção](../ADDING_A_FIX.md)

## Quatro níveis

| | 1 Equilibrado | 2 Reforçado | 3 Forte | 4 Máximo |
|---|---|---|---|---|
| **O que você percebe** | Nada em sites comuns | Recursos web raros param, sem lentidão | Apps web ficam cerca de um terço mais lentos | Sites com visual mais simples |
| **Fechada** | <!--16.5:1:blocked-->41<!----> | <!--16.5:2:blocked-->66<!----> | <!--16.5:3:blocked-->79<!----> | <!--16.5:4:blocked-->83<!----> |
| **Corrigida** | <!--16.5:1:repaired-->6<!----> | <!--16.5:2:repaired-->5<!----> | <!--16.5:3:repaired-->5<!----> | <!--16.5:4:repaired-->5<!----> |
| **Dificultada** | <!--16.5:1:reduced-->10<!----> | <!--16.5:2:reduced-->63<!----> | <!--16.5:3:reduced-->100<!----> | <!--16.5:4:reduced-->144<!----> |
| Usadas em ataques reais: fechadas + corrigidas + dificultadas | <!--16.5:1:xblocked-->8<!----> + <!--16.5:1:xrepaired-->4<!----> + <!--16.5:1:xreduced-->4<!----> | <!--16.5:2:xblocked-->8<!----> + <!--16.5:2:xrepaired-->4<!----> + <!--16.5:2:xreduced-->6<!----> | <!--16.5:3:xblocked-->9<!----> + <!--16.5:3:xrepaired-->4<!----> + <!--16.5:3:xreduced-->8<!----> | <!--16.5:4:xblocked-->10<!----> + <!--16.5:4:xrepaired-->4<!----> + <!--16.5:4:xreduced-->8<!----> |
| Recursos web que funcionam, de 24 testados | 24 | 22 | 21 | 16 |
| Speedometer 3.0 (sem o Hisn: 15.4)¹ | 15.4 | como no nível 1² | 10.5 | 8.8 |

Os números são para o iOS 16.5, que não tem correção para <!--16.5:open-->1639<!----> CVEs conhecidos, <!--16.5:xopen-->37<!----> deles usados em ataques reais. **Fechada:** um ataque não consegue alcançar a falha. **Corrigida:** o Hisn corrige o próprio erro nos apps, nas páginas web e nos serviços do sistema que consegue alcançar; nos demais, ele continua. **Dificultada:** falta ao ataque algo de que precisa, mas ele pode achar outro caminho. **[Cada CVE em cada nível, e em que a afirmação se baseia](../COVERAGE.md)**

Estas falhas foram usadas em ataques reais. O Hisn as fecha ou corrige na maioria das versões do iOS que as têm; o **Relatório de Vulnerabilidades**, em Ajustes, mostra quais afetam a sua.

| Usadas em ataques reais | CVE |
|---|---|
| **Fechada** a partir do nível 1 | <!--used:1:blocked-->CVE-2022-42856, CVE-2023-23529, CVE-2023-32439, CVE-2023-37450, CVE-2023-41993, CVE-2023-42917, CVE-2024-23222, CVE-2024-44308, CVE-2025-43529, CVE-2026-125350<!----> |
| **Fechada** a partir do nível 3 | <!--used:3:blocked-->CVE-2022-48503, CVE-2023-32435, CVE-2023-43010<!----> |
| **Fechada** no nível 4 | <!--used:4:blocked-->CVE-2022-2294, CVE-2023-5217<!----> |
| **Corrigida** em todos os níveis | <!--used:1:repaired-->CVE-2022-22620, CVE-2023-32373, CVE-2025-24200, CVE-2025-43200, CVE-2026-86950, CVE-2026-111497<!----> |

<details><summary>O que cada nível faz</summary>

| Nível | Acrescenta | Você perde |
|---|---|---|
| **1 Equilibrado** | Correções para falhas do próprio iOS: certificados de servidor, dados da web comprimidos, desenho de letras, animações em páginas web, backups, reenvio de mensagens do iMessage, USB com o telefone bloqueado. Apenas formatos de imagem comuns no Safari, no Mail e nos apps de mensagens (até o iOS 17.1). Imagens WebP, TIFF e DNG são verificadas antes que o iOS as abra. Páginas web perdem o acesso direto ao hardware e os compiladores otimizadores de JavaScript | Cálculos pesados em páginas web ficam de 2 a 10 vezes mais lentos. Arquivos PDF como imagens em páginas web, pré-visualizações automáticas de cartões da Carteira no iMessage e XSLT |
| **2 Reforçado** | Sem WebGL nem WebGPU, sem Web Audio, sem recursos web pouco usados, sem prévias de modelos 3D, sem restauração de backups pelo computador, AirDrop pergunta antes de cada arquivo | Alguns jogos e mapas 3D, ferramentas de áudio e envio de pastas em sites, e a criptografia de ponta a ponta em algumas chamadas no navegador. A restauração pelo computador, até você permitir; fazer backup continua funcionando. Um toque para arquivos do AirDrop dos seus próprios dispositivos |
| **3 Forte** | Nenhum compilador JavaScript, sem WebAssembly | Cálculos pesados ficam de 4 a 50 vezes mais lentos, e alguns apps web param de funcionar |
| **4 Máximo** | Modo de Isolamento da Apple para páginas web (iOS 16 ou posterior), sem WebRTC. Siri, Visualização Hoje e Busca ficam desativadas com o telefone bloqueado | Chamadas no navegador, fontes web, armazenamento offline e envios que leem o seu arquivo. Alguns sites modernos ficam incompletos. Alguns cálculos ficam até 100 vezes mais lentos |

</details>

¹ Sem as partes feitas com componentes web, que não funcionam no Modo de Isolamento da Apple. ² Não medido no nível 2, que usa os mesmos compiladores do nível 1.

A **Configuração Pessoal** faz no máximo dez perguntas simples, por exemplo se você faz chamadas no navegador, e escolhe os ajustes pelas suas respostas. Cada proteção também tem seu próprio botão em **Avançado**.

## Instalação

1. Baixe o arquivo `.deb` da página [Releases](https://github.com/Yousef-Dev921/Hisn/releases) e abra-o no Sileo ou no Zebra, ou execute `dpkg -i` como root.
2. No seu app de jailbreak, toque uma vez em **Reiniciar 'Userspace'**, para que os serviços do sistema também recebam as correções.
3. Abra **Ajustes → Hisn** e responda às perguntas, ou pule-as.

As páginas seguem o idioma do telefone (16 idiomas). Depois de uma mudança, o Hisn oferece fechar os apps pausados em segundo plano, para que comecem com os novos ajustes quando você os abrir. Os apps em uso nunca são afetados. Em um app pausado, porém, o texto que você não salvou ou enviou pode ser perdido.

Se um site ou app se comportar mal, escolha primeiro um nível mais baixo. `hisnctl disable` desativa o Hisn em todos os apps que você abrir depois disso. Se o próprio Hisn travar três vezes ao iniciar, ele se desativa e os Ajustes avisam você.

## O que ele não consegue fazer

- Corrigir falhas no kernel, em drivers ou na maioria dos serviços do sistema. Isso inclui as falhas que [os próprios Dopamine e TrollStore usam](../DESIGN.md#flaws-that-the-jailbreak-and-trollstore-use-themselves).
- Deter um invasor que já controla o telefone.
- Proteger páginas web nos poucos apps antigos que ainda usam o UIWebView da Apple, decodificadores de imagem que um app traz consigo, ou qualquer coisa enquanto o telefone está no modo de segurança ou, depois de reiniciar, até você ativar o jailbreak de novo.
- Atuar dentro do BlastDoor, o processo isolado em que o iOS lê as mensagens do iMessage.
- Provar que um telefone está limpo. A verificação de segurança procura apenas vestígios publicados de spywares conhecidos.

Um exemplo dos limites: no iOS 16.2 ao 16.5.1, o kit espião Coruna entrava pela CVE-2023-43000. O Hisn dificulta isso a partir do nível 3, mas não fecha.

Nenhum exploit real foi usado nos testes: “fechada” significa que o recurso com o código defeituoso não existia mais ou que dados nocivos foram recusados, e “corrigida”, que o código corrigido estava no lugar. “Sem correção” não quer dizer vulnerabilidade comprovada, porque a Apple não informa quando uma falha surgiu. [O que foi testado, e como](../TESTING.md)

<details><summary><b>Linha de comando</b></summary>

```
hisnctl status            ajustes e partes instaladas
hisnctl level 1|2|3|4     escolher um nível
hisnctl verify            o Hisn está mesmo ativo nos apps abertos?
hisnctl restart           fechar apps pausados que ainda usam ajustes antigos
hisnctl report            o que funciona nesta versão do iOS, como texto para enviar
hisnctl audit             CVEs conhecidos que sua versão do iOS não corrige
hisnctl scan              procurar vestígios de ataques conhecidos (não muda nada)
hisnctl check FILE        verificar uma imagem WebP, TIFF ou DNG ou uma fonte antes de abrir
hisnctl harden --check    permissões de arquivo arriscadas e ajustes de SSH
hisnctl disable | enable  desativar ou ativar tudo
```

`status`, `audit` e `check` funcionam sem root; os outros comandos precisam dele (`sudo`). Com `--json`, a maioria gera saída legível por máquina.

</details>

## Compilar e participar

Você precisa de um Mac com Xcode, do [Theos](https://theos.dev) em `~/theos`, de `brew install ldid xz` e de `iPhoneOS16.5.sdk`, disponível em [theos/sdks](https://github.com/theos/sdks), em `~/theos/sdks`. Depois execute `make package FINALPACKAGE=1`. O `make test` só precisa do Xcode e executa todos os testes que um Mac consegue fazer.

[Como contribuir](../../CONTRIBUTING.md) · [Adicionar uma correção](../ADDING_A_FIX.md) · [Relatar um problema de segurança](../../SECURITY.md) · [Como o Hisn funciona e por quê](../DESIGN.md) · [O banco de dados de CVEs](../../db/README.md) · [Mudanças](../../CHANGELOG.md)

Licença MIT, também para o decodificador brotli do Google em `fixes/brotli`. Dados: avisos de segurança da Apple, commits do WebKit, a lista de falhas exploradas da CISA e os relatórios do Google sobre Coruna e DarkSword.

<p align="center">Desenvolvedor: <a href="https://x.com/yousef_dev921">@yousef_dev921</a></p>
<p align="center"><sub>Feito com ❤️ na Arábia Saudita</sub></p>
