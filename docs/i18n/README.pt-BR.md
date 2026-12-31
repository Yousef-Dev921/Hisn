<p align="center"><img src="../images/icon.png" width="104" alt=""></p>
<h1 align="center">Hisn · حصن</h1>
<p align="center"><b>Um tweak de segurança para jailbreaks rootless:<br>patches e mitigações para vulnerabilidades conhecidas do iOS.</b><br>iPhone e iPad · iOS 15.0 a 18.7.1 e 26.0 a 26.0.1</p>
<p align="center"><a href="#instalação"><b>Instalar</b></a> · <a href="#recursos">Recursos</a> · <a href="#níveis-de-proteção">Níveis de proteção</a> · <a href="#limitações">Limitações</a> · <a href="../COVERAGE.md">Lista de CVEs</a> · <a href="#documentação">Documentação</a></p>
<p align="center"><sub><a href="../../README.md">English</a> · <a href="README.ar.md">العربية</a> · <a href="README.zh-Hans.md">简体中文</a> · <a href="README.zh-Hant.md">繁體中文</a> · <a href="README.es.md">Español</a> · <a href="README.fr.md">Français</a> · <a href="README.de.md">Deutsch</a> · <a href="README.it.md">Italiano</a> · <b>Português (Brasil)</b> · <a href="README.ru.md">Русский</a> · <a href="README.tr.md">Türkçe</a> · <a href="README.hi.md">हिन्दी</a> · <a href="README.id.md">Bahasa Indonesia</a> · <a href="README.vi.md">Tiếng Việt</a> · <a href="README.ja.md">日本語</a> · <a href="README.ko.md">한국어</a></sub></p>

Dispositivos com jailbreak costumam ficar em uma versão antiga do iOS, na qual continuam abertas vulnerabilidades que a Apple corrigiu depois. O Hisn protege as partes do iOS que lidam com dados não confiáveis: WebKit, decodificação de imagens, iMessage, TLS, AirDrop e backups.

Veja quantas CVEs o Hisn cobre no conjunto das versões do iOS compatíveis e dos níveis de proteção:

<div align="center">

| CVEs cobertas | Bloqueadas ou com patch | Cobertas e exploradas ativamente |
|:---:|:---:|:---:|
| **<!--covered-->188<!---->** | **<!--stopped-->149<!---->** | **<!--xcovered-->28<!---->** |

</div>

As CVEs cobertas que não estão bloqueadas nem têm patch estão mitigadas.

Quando o Hisn apenas desativa um recurso ou um compilador e nada mostra que isso afete uma CVE, trata-se de reforço geral: ela não é contada como coberta.

> [!IMPORTANT]
> O Hisn não substitui as atualizações do iOS. As vulnerabilidades do kernel e a maioria dos bugs em serviços do sistema não podem ser corrigidas a partir de um tweak.

## Recursos

Quatro níveis de proteção, desde um sem mudança perceptível no uso normal até o Modo de Isolamento da Apple para páginas web. Cada proteção também tem seu próprio botão.

| Área | O que o Hisn faz |
|---|---|
| **Reforço do WebKit** | Compiladores JIT otimizadores desativados em todos os níveis, JIT totalmente desativado a partir do nível 3, e WebGL, Web Audio, WebRTC, XSLT e outros recursos desativados conforme o nível |
| **Patches** | Patches na memória para vulnerabilidades em bibliotecas da Apple, como certificados TLS (CVE-2026-114015), Brotli (CVE-2026-111497), renderização de fontes (CVE-2026-86950) e iMessage (CVE-2025-43200). Desses, só o de TLS conta como «com patch»; os outros contam como mitigação, e o do iMessage se baseia em uma análise externa da correção da Apple. |
| **Imagens** | Em páginas web, no Mail, no Mensagens, no WhatsApp, no Telegram e no Signal, os arquivos WebP, TIFF e DNG são verificados antes que o iOS os decodifique. Até o iOS 17.1, só formatos de imagem comuns abrem ali |
| **Relatório de vulnerabilidades** | Um relatório com o status de cada CVE que a sua versão do iOS não corrige, a partir de um banco de dados de <!--total-->2205<!----> CVEs dos avisos de segurança da Apple, a maioria de 2021 em diante |
| **Varredura de segurança** | Uma varredura que procura vestígios publicados do kit de exploits Coruna e da cadeia de exploits DarkSword, senhas padrão, ajustes de SSH e permissões de arquivo |

- Nenhum daemon sempre em execução, e nenhum arquivo de sistema do iOS é alterado.
- O dono e as permissões dos arquivos do jailbreak só mudam se você executar `sudo hisnctl harden --fix` (`--undo` os restaura).
- Algumas proteções mudam ajustes do próprio iOS, e remover o Hisn os restaura.
- O nível 1 tem a mesma pontuação no Speedometer 3.0 que um dispositivo sem o Hisn.
- Ajustes em 16 idiomas e `hisnctl` para a linha de comando.

## Versões compatíveis

| iOS | Processadores |
|---|---|
| 15.0 a 17.3.1 | todos |
| 17.4 a 18.7.1 | até o A13 |
| 26.0 a 26.0.1 | A12 e A13 |

Essas são as versões compatíveis com o Dopamine 3. O Hisn foi testado em um iPhone 14 com iOS 16.5 e Dopamine 3.0.13; outros jailbreaks, como o palera1n (rootless) e o RootHide, não foram testados. O suporte às outras versões se baseia no código-fonte do WebKit e nos SDKs publicados pela Apple; veja [o que se espera que funcione em cada versão](../VERSIONS.md).

## Instalação

O Hisn precisa de um jailbreak rootless com ElleKit e PreferenceLoader.

1. Baixe o `.deb` da [versão mais recente](https://github.com/Yousef-Dev921/Hisn/releases/latest) e instale-o com o Sileo ou o Zebra, ou execute `dpkg -i` como root.
2. Toque em **Reiniciar 'Userspace'** no seu app de jailbreak, para que os serviços do sistema em execução também recebam os patches.
3. Abra **Ajustes → Hisn** e escolha um nível, ou deixe a **Configuração Rápida** escolher os ajustes com até 10 perguntas.

Depois de uma mudança, os apps abertos precisam ser reabertos. O Hisn pode fechar para você os apps suspensos em segundo plano.

### Solução de problemas

- Se um site ou app parar de funcionar, escolha um nível mais baixo ou desative uma única proteção em **Avançado**.
- `sudo hisnctl disable` desativa o Hisn; nos apps já abertos ele continua ativo até que sejam reabertos.
- O Hisn se desativa sozinho se a inicialização dele causar três travamentos em 24 horas.
- Travamentos de apps da App Store e de apps instalados por sideload (exceto WhatsApp, Telegram e Signal) não contam, para que um app não possa desligar a proteção; se um desses apps parar de abrir, desative a **Proteção** em **Ajustes → Hisn** ou execute `sudo hisnctl disable`.

### Desinstalação

Remova o Hisn no Sileo ou no Zebra e depois reinicie o userspace. A remoção também restaura os ajustes do iOS que o Hisn tinha alterado. Se você executou `hisnctl harden --fix` e quer de volta as permissões de arquivo anteriores, execute `sudo hisnctl harden --undo` antes de remover o Hisn.

> [!WARNING]
> Remova o Hisn antes de remover o jailbreak. Caso contrário, o nível 4 deixa ativado o Modo de Isolamento para páginas web e desativadas a Siri, a Visualização Hoje e a Busca na Tela Bloqueada, e a partir do nível 2 o AirDrop continua perguntando antes de cada arquivo.

## Níveis de proteção

| | 1 Equilibrado | 2 Reforçado | 3 Forte | 4 Máximo |
|---|---|---|---|---|
| Mudança perceptível | Nenhuma em sites normais | 3D e ferramentas de áudio em sites desativados, AirDrop sempre pergunta, sem restauração pelo computador | Apps web cerca de 30% mais lentos | Sites com visual mais simples |
| CVEs bloqueadas | <!--16.5:1:blocked-->42<!----> | <!--16.5:2:blocked-->64<!----> | <!--16.5:3:blocked-->76<!----> | <!--16.5:4:blocked-->80<!----> |
| CVEs com patch | <!--16.5:1:repaired-->1<!----> | <!--16.5:2:repaired-->1<!----> | <!--16.5:3:repaired-->1<!----> | <!--16.5:4:repaired-->1<!----> |
| CVEs mitigadas | <!--16.5:1:reduced-->14<!----> | <!--16.5:2:reduced-->20<!----> | <!--16.5:3:reduced-->21<!----> | <!--16.5:4:reduced-->34<!----> |
| Com exploração ativa: bloqueadas + com patch + mitigadas | <!--16.5:1:xblocked-->8<!----> + <!--16.5:1:xrepaired-->0<!----> + <!--16.5:1:xreduced-->8<!----> | <!--16.5:2:xblocked-->8<!----> + <!--16.5:2:xrepaired-->0<!----> + <!--16.5:2:xreduced-->9<!----> | <!--16.5:3:xblocked-->8<!----> + <!--16.5:3:xrepaired-->0<!----> + <!--16.5:3:xreduced-->10<!----> | <!--16.5:4:xblocked-->9<!----> + <!--16.5:4:xrepaired-->0<!----> + <!--16.5:4:xreduced-->11<!----> |
| CVEs só com reforço geral (não contadas) | <!--16.5:1:general-->0<!----> | <!--16.5:2:general-->37<!----> | <!--16.5:3:general-->73<!----> | <!--16.5:4:general-->90<!----> |
| Recursos web que funcionam, de 24 testados | 24 | 22 | 21 | 16 |
| Speedometer 3.0 (15.4 sem o Hisn)¹ | 15.4 | mesmo JIT do nível 1 | 10.5 | 8.8 |

As contagens são para o iOS 16.5, que não tem a correção da Apple para <!--16.5:open-->1642<!----> CVEs conhecidas, <!--16.5:xopen-->38<!----> delas exploradas ativamente.

¹ Sem os subtestes que usam componentes web, que não funcionam no Modo de Isolamento.

<details><summary><b>O que muda em cada nível</b></summary>

| Nível | Proteção | Desvantagens |
|---|---|---|
| 1 Equilibrado | Todos os patches. Compiladores JIT otimizadores desativados. Apenas formatos de imagem comuns (até o iOS 17.1), com verificação de WebP, TIFF e DNG. Sem acesso ao IOKit para páginas web (iOS 16 e posteriores). Sem XSLT | Cálculos pesados em páginas web ficam de 2 a 10 vezes mais lentos. Sem arquivos PDF como imagens em páginas web (iOS 16 e posteriores), sem prévias automáticas de tíquetes da Carteira, mostradores e pedidos no iMessage. Algumas páginas XML antigas perdem a formatação (XSLT) |
| 2 Reforçado | WebGL, WebGPU, Web Audio e recursos web pouco usados desativados. Sem prévias de modelos 3D (USDZ, Reality). Sem restauração de backups pelo computador. O AirDrop pergunta antes de cada arquivo | Alguns jogos 3D, mapas, ferramentas de áudio e envios de pastas em sites não funcionam, e algumas chamadas no navegador não têm criptografia de ponta a ponta. A restauração precisa ser permitida antes; fazer backup continua funcionando |
| 3 Forte | JIT e WebAssembly desativados | Cálculos pesados ficam de 4 a 50 vezes mais lentos, e alguns poucos apps web não funcionam |
| 4 Máximo | Modo de Isolamento da Apple para páginas web (iOS 16 e posteriores). WebRTC desativado. Sem Siri, Visualização Hoje ou Busca com o dispositivo bloqueado | Sem chamadas no navegador, a maioria das fontes web não carrega, sem armazenamento offline, alguns envios de arquivos não funcionam. Fórmulas matemáticas aparecem como texto simples, e formatos de vídeo e imagem menos comuns não carregam. Alguns sites modernos aparecem incompletos. Alguns cálculos ficam até 100 vezes mais lentos |

</details>

### O que significam os status

| Status | Significado |
|---|---|
| Bloqueada | Não é possível alcançar o código vulnerável pelo caminho de ataque que o Hisn cobre, ou os dados malformados são rejeitados antes de chegar a ele |
| Com patch | O Hisn corrige o bug na memória, nos apps, nas páginas web e na maioria dos serviços do sistema. Serviços que não carregam tweaks continuam vulneráveis |
| Mitigada | Mais difícil de atacar, mas não corrigida. O Hisn fecha um caminho até o bug, ou remove algo de que um ataque a ele precisa, e algo que se sabe sobre esta CVE mostra que isso importa. Um ataque ainda pode funcionar |
| Reforço geral | O Hisn desativou um recurso ou um compilador, mas nada mostra que isso faça diferença para este bug. A CVE não é contada como mitigada nem coberta: considere-a em aberto |

Desativar componentes também pode proteger contra bugs neles que ainda não são públicos. A [lista de CVEs](../COVERAGE.md) traz cada CVE que o Hisn cobre ou consegue detectar, com seu status em cada nível e as evidências que o sustentam, além das exploradas ativamente que ele não cobre no iOS 16.5. `hisnctl audit --all` lista cada CVE que a sua versão do iOS não corrige. O [NOT_COVERED.md](../NOT_COVERED.md) lista as CVEs que o Hisn não cobre em nenhuma versão do iOS; as que ele cobre só em algumas versões não estão nele.

<details><summary><b>Partes do iOS com mais CVEs cobertas, no conjunto das versões compatíveis</b></summary>

*A Apple geralmente cita apenas "WebKit"; os recursos citados aqui são uma dedução do Hisn a partir das correções, não uma afirmação da Apple.*

<!--parts-->

| Componente | Proteção (Nível) | CVE |
|---|---|---|
| **Compiladores JIT Otimizadores**<br>Transformam o código de sites usado com frequência em código de máquina muito rápido. | JIT do JavaScript: Somente Baseline (1) | Bloqueada: 57, Mitigada: 2 |
| **WebAssembly**<br>Executa código compilado em sites com alta velocidade, por exemplo em jogos. | JIT do JavaScript: Desativado (3) | Bloqueada: 32 |
| **WebGL**<br>Desenha gráficos 3D em sites, por exemplo em jogos e mapas. | Desativado: Gráficos 3D (2)<br>Espaço de Cores do WebGL (1)<br>Modo de Isolamento para a Web (4) | Bloqueada: 11, Mitigada: 3 |
| **Siri**<br>Ouve pedidos por voz, responde a perguntas e controla apps. | Sem Siri nem Visualização Hoje Quando Bloqueado (4) | Mitigada: 13 |
| **Web Audio**<br>Cria e modifica sons em sites, por exemplo em jogos e ferramentas de música. | Desativado: Processamento de Áudio (2) | Bloqueada: 9 |
| **XSLT**<br>Formata páginas XML, por exemplo em sites antigos e em alguns feeds RSS. | Desativado: Páginas XML Estilizadas (1) | Bloqueada: 7, Mitigada: 1 |
| **WebGPU**<br>Permite que os sites usem o chip gráfico para gráficos 3D e cálculos. | Desativado: Gráficos 3D (2) | Bloqueada: 7 |
| **WebRTC**<br>Torna possíveis as chamadas de voz e vídeo no navegador. | Desativado: Chamadas no Navegador (4)<br>Desativado: Recursos Web Pouco Usados (2) | Bloqueada: 5, Mitigada: 1 |

<!--/parts-->

</details>

<details><summary><b>CVEs exploradas ativamente que o Hisn bloqueia ou corrige com patch</b></summary>

Nas versões compatíveis. O **Relatório de Vulnerabilidades**, em Ajustes, mostra as que afetam a sua.

| Status | CVE |
|---|---|
| Bloqueada a partir do nível 1 | <!--used:1:blocked-->CVE-2022-42856, CVE-2023-23529, CVE-2023-32439, CVE-2023-37450, CVE-2023-41993, CVE-2023-42917, CVE-2024-23222, CVE-2024-44308, CVE-2025-43529, CVE-2026-125350<!----> |
| Bloqueada a partir do nível 3 | <!--used:3:blocked-->CVE-2022-48503, CVE-2023-32435<!----> |
| Bloqueada no nível 4 | <!--used:4:blocked-->CVE-2022-2294, CVE-2023-5217<!----> |
| Com patch em todos os níveis | <!--used:1:repaired-->CVE-2022-22620, CVE-2023-32373<!----> |

</details>

## Limitações

- Vulnerabilidades no kernel, em drivers e na maioria dos serviços do sistema não são corrigidas. Isso inclui as [usadas pelo Dopamine e pelo TrollStore](../DESIGN.md#vulnerabilities-used-by-dopamine-and-trollstore).
- Um invasor que já executa código fora da sandbox dos apps, ou que tem acesso root ou ao kernel, pode desativar o Hisn.
- Não há proteção no modo de segurança nem, depois de uma reinicialização, até você fazer o jailbreak novamente.
- O BlastDoor, o processo em sandbox que analisa as mensagens do iMessage, não carrega tweaks, então o Hisn não é executado nele.
- O processo de GPU do WebKit, que provavelmente desenha o texto das páginas web, não carrega tweaks. O patch de fontes (CVE-2026-86950) não o alcança.
- A partir do iOS 17, uma fonte dentro de uma imagem SVG pode carregar mesmo no nível 4.
- As verificações de imagens não são executadas nas extensões dos apps, como as extensões de notificação e de compartilhamento do WhatsApp, Telegram e Signal.
- Apps que ainda usam UIWebView ou trazem seus próprios decodificadores de imagem não são cobertos nessas partes.
- AirDrop: o Hisn corrige com patch o bug de certificados (CVE-2026-114015), mas não um segundo método para remetentes desconhecidos que em dezembro de 2026 não tinha correção da Apple, e não pode ajudar se as suas chaves do AirDrop já tiverem sido roubadas. Quando não usar o AirDrop, deixe-o em Recepção Inativa ([detalhes](../DESIGN.md#airdrop)).
- CVE-2023-43000, usada pelo Coruna no iOS 16.2 a 16.5.1, não é coberta: a partir do nível 3 há apenas reforço geral, que não é contado.
- A varredura procura apenas vestígios publicados. Um resultado limpo não prova que um dispositivo nunca foi comprometido.

O Hisn foi testado com arquivos comuns e malformados, não com exploits reais. Uma CVE conta como não corrigida se a sua versão do iOS não tem a correção da Apple; a Apple não publica quando um bug foi introduzido. Veja [como o Hisn foi testado](../TESTING.md).

## Relatórios de compatibilidade

O Hisn usa funções privadas do iOS que mudam entre versões, então relatórios de outros dispositivos são bem-vindos, principalmente de iPads, de dispositivos com A8 a A11 e do iOS 15.0 a 15.3, 17, 18 e 26 ([os mais procurados](../VERSIONS.md#most-wanted-reports)).

1. Abra um site no Safari e abra o app Mensagens. Depois vá para **Ajustes → Hisn → Ajudar a Melhorar o Hisn**.
2. Confira o texto. Ele contém o modelo e o processador do dispositivo, as versões do iOS e do jailbreak, os ajustes do Hisn, o que funciona no seu dispositivo e quantas imagens e outros dados o Hisn recusou, mas nenhuma conta, nenhum arquivo e nenhum nome de app. Nada é enviado automaticamente.
3. Toque em **Continuar no GitHub**. Se você não tem conta no GitHub, toque em **Copiar ou Compartilhar** e envie o texto para [@yousef_dev921](https://x.com/yousef_dev921) no X.

Formulários: [Relatório de compatibilidade](https://github.com/Yousef-Dev921/Hisn/issues/new?template=version.yml) · [Corrigir ou adicionar uma CVE](https://github.com/Yousef-Dev921/Hisn/issues/new?template=claim.yml) · [Relatar um problema](https://github.com/Yousef-Dev921/Hisn/issues/new?template=problem.yml)

## Linha de comando

| Comando | O que faz |
|---|---|
| `hisnctl status` | Ajustes e partes instaladas |
| `hisnctl level 1\|2\|3\|4` | Definir o nível de proteção |
| `hisnctl verify` | Verificar se o Hisn está ativo nos apps em execução |
| `hisnctl restart` | Fechar apps suspensos que ainda usam ajustes antigos |
| `hisnctl report` | Relatório de compatibilidade deste dispositivo |
| `hisnctl audit` | CVEs conhecidas que esta versão do iOS não corrige |
| `hisnctl scan` | Procurar vestígios de cadeias de exploits conhecidas (somente leitura) |
| `hisnctl check FILE` | Verificar uma imagem WebP, TIFF ou DNG ou uma fonte |
| `hisnctl harden --check` | Encontrar permissões de arquivo inseguras, senhas padrão, ajustes de SSH arriscados e servidores de depuração |
| `hisnctl harden --fix` | Mudar o dono e as permissões dos arquivos do jailbreak |
| `hisnctl harden --undo` | Restaurar o dono e as permissões anteriores |
| `hisnctl disable \| enable` | Desativar ou ativar o Hisn |

`status`, `audit` e `check` funcionam sem root; os outros comandos precisam de `sudo`. A maioria dos comandos aceita `--json`.

## Compilação

Você precisa de um Mac com Xcode, do [Theos](https://theos.dev) em `~/theos`, do `iPhoneOS16.5.sdk` de [theos/sdks](https://github.com/theos/sdks) em `~/theos/sdks` e de `brew install ldid xz`.

```sh
make package FINALPACKAGE=1
make test
```

## Documentação

| Página | Conteúdo |
|---|---|
| [Lista de CVEs](../COVERAGE.md) | Cada CVE que o Hisn cobre ou consegue detectar, com seu status em cada nível e as evidências |
| [Versões compatíveis](../VERSIONS.md) | O que se espera que funcione em cada versão do iOS e quais relatórios são procurados |
| [Design](../DESIGN.md) | Como o Hisn funciona |
| [Testes](../TESTING.md) | O que foi testado, como, e o que não foi |
| [Banco de dados de CVEs](../../db/README.md) | De onde vêm os dados e as regras de cada status |
| [Adicionar um patch](../ADDING_A_FIX.md) | Como adicionar um patch ou uma proteção |
| [Como contribuir](../../CONTRIBUTING.md) | Como ajudar, compilar e testar |
| [Política de segurança](../../SECURITY.md) | Como relatar em particular uma vulnerabilidade do Hisn |
| [Registro de alterações](../../CHANGELOG.md) | O que mudou em cada versão |
| [Licença](../../LICENSE) | MIT |

## Créditos

Os dados das CVEs vêm dos avisos de segurança da Apple, dos commits do WebKit, da lista KEV da CISA e de relatórios do Google Threat Intelligence e da Kaspersky. Vários patches se baseiam em pesquisas públicas da [Calif](https://calif.io/research/airdrop) (AirDrop e renderização de fontes), dos autores do BoringSSLCertFix e do cve-2026-114015-fix (certificados TLS), da Quarkslab (CVE-2025-24200) e de jaybird1291 (CVE-2025-43200); a verificação do registro de desligamento segue o método iShutdown da Kaspersky. O decodificador Brotli em `fixes/brotli` é do Google. O Hisn e o decodificador são distribuídos sob a [licença MIT](../../LICENSE).

<p align="center">Desenvolvedor: <a href="https://x.com/yousef_dev921">@yousef_dev921</a></p>
<p align="center"><sub>Feito com ❤️ na Arábia Saudita</sub></p>
