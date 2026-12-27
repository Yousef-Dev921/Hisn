<p align="center"><img src="../images/icon.png" width="104" alt=""></p>
<h1 align="center">Hisn · حصن</h1>
<p align="center"><b>Patches e mitigações para vulnerabilidades conhecidas do iOS em jailbreaks rootless.</b><br>iPhone e iPad · iOS 15.0 a 18.7.1 e 26.0 a 26.0.1</p>
<p align="center"><a href="../../README.md">English</a> · <a href="README.ar.md">العربية</a> · <a href="README.zh-Hans.md">简体中文</a> · <a href="README.zh-Hant.md">繁體中文</a> · <a href="README.es.md">Español</a> · <a href="README.fr.md">Français</a> · <a href="README.de.md">Deutsch</a> · <a href="README.it.md">Italiano</a> · <b>Português</b> · <a href="README.ru.md">Русский</a> · <a href="README.tr.md">Türkçe</a> · <a href="README.hi.md">हिन्दी</a> · <a href="README.id.md">Indonesia</a> · <a href="README.vi.md">Tiếng Việt</a> · <a href="README.ja.md">日本語</a> · <a href="README.ko.md">한국어</a></p>

<p align="center">
<picture><source media="(prefers-color-scheme: dark)" srcset="../images/home-dark.png"><img src="../images/home.png" width="200" alt="Hisn em Ajustes"></picture>
<picture><source media="(prefers-color-scheme: dark)" srcset="../images/setup-dark.png"><img src="../images/setup.png" width="200" alt="Configuração Rápida"></picture>
<picture><source media="(prefers-color-scheme: dark)" srcset="../images/levels-dark.png"><img src="../images/levels.png" width="200" alt="Nível de Proteção"></picture>
<picture><source media="(prefers-color-scheme: dark)" srcset="../images/report-dark.png"><img src="../images/report.png" width="200" alt="Relatório de Vulnerabilidades"></picture>
</p>

Dispositivos com jailbreak costumam ficar em uma versão antiga do iOS, na qual continuam abertas vulnerabilidades que a Apple corrigiu depois. O Hisn cobre <!--covered-->354<!----> dessas CVEs no conjunto das versões compatíveis: <!--stopped-->159<!----> estão bloqueadas ou com patch, e as demais estão mitigadas. <!--xcovered-->34<!----> das <!--covered-->354<!----> foram exploradas ativamente. O Hisn protege as partes do iOS que lidam com dados não confiáveis: WebKit, decodificação de imagens, iMessage, TLS, AirDrop e backups.

> O Hisn não substitui as atualizações do iOS. As vulnerabilidades do kernel e a maioria dos bugs em serviços do sistema não podem ser corrigidas a partir de um jailbreak.

## Recursos

- Quatro níveis de proteção, desde um sem mudança perceptível até o Modo de Isolamento da Apple para páginas web. Cada proteção também tem seu próprio botão.
- Reforço do WebKit: compiladores JIT otimizadores desativados em todos os níveis, JIT totalmente desativado a partir do nível 3, e WebGL, Web Audio, WebRTC, XSLT e outros recursos desativados conforme o nível.
- Patches na memória para vulnerabilidades em bibliotecas da Apple, como certificados TLS (CVE-2026-114015), Brotli (CVE-2026-111497), renderização de fontes (CVE-2026-86950) e iMessage (CVE-2025-43200).
- O Safari, o Mail e os apps de mensagens abrem apenas formatos de imagem comuns, e arquivos WebP, TIFF e DNG são verificados antes que o iOS os decodifique.
- Um relatório com o status de cada CVE conhecida para a sua versão do iOS, a partir de um banco de dados de <!--total-->2205<!----> CVEs (a maioria de 2021 a 2026).
- Uma varredura que procura vestígios publicados dos kits de exploits Coruna e DarkSword, senhas padrão, ajustes de SSH e permissões de arquivo.
- Nenhum daemon em segundo plano e nenhuma alteração em arquivos do sistema ou do jailbreak. O nível 1 tem a mesma pontuação no Speedometer 3.0 que um dispositivo sem o Hisn.
- Ajustes em 16 idiomas e `hisnctl` para a linha de comando.

## Versões compatíveis

| iOS | Processadores |
|---|---|
| 15.0 a 17.3.1 | todos |
| 17.4 a 18.7.1 | até o A13 |
| 26.0 a 26.0.1 | A12 e A13 |

Essas são as versões compatíveis com o Dopamine 3. O Hisn foi testado em um iPhone 14 com iOS 16.5. O suporte às outras versões se baseia no código-fonte do WebKit e nos SDKs publicados pela Apple; o [VERSIONS.md](../VERSIONS.md) lista o que funciona em cada uma delas.

## Instalação

1. Baixe o `.deb` da [página de Releases](https://github.com/Yousef-Dev921/Hisn/releases) e instale-o com o Sileo ou o Zebra, ou execute `dpkg -i` como root.
2. Toque em **Reiniciar 'Userspace'** no seu app de jailbreak, para que os serviços do sistema em execução também recebam os patches.
3. Abra **Ajustes → Hisn** e escolha um nível, ou deixe a **Configuração Rápida** escolher os ajustes com até 10 perguntas.

Depois de uma mudança, os apps abertos precisam ser reabertos. O Hisn pode fechar para você os apps suspensos em segundo plano.

Se um site ou app parar de funcionar, escolha um nível mais baixo ou desative uma única proteção em **Avançado**. `hisnctl disable` desativa o Hisn; nos apps já abertos ele continua ativo até que sejam reabertos. Se os apps travarem três vezes enquanto o Hisn é carregado, ele se desativa.

## Níveis de proteção

| | 1 Equilibrado | 2 Reforçado | 3 Forte | 4 Máximo |
|---|---|---|---|---|
| Mudança perceptível | Nenhuma em sites normais | Sem recursos web pouco usados, nada fica mais lento | Apps web cerca de 30% mais lentos | Sites com visual mais simples |
| CVEs bloqueadas | <!--16.5:1:blocked-->42<!----> | <!--16.5:2:blocked-->67<!----> | <!--16.5:3:blocked-->79<!----> | <!--16.5:4:blocked-->83<!----> |
| CVEs com patch | <!--16.5:1:repaired-->6<!----> | <!--16.5:2:repaired-->5<!----> | <!--16.5:3:repaired-->5<!----> | <!--16.5:4:repaired-->5<!----> |
| CVEs mitigadas | <!--16.5:1:reduced-->9<!----> | <!--16.5:2:reduced-->62<!----> | <!--16.5:3:reduced-->100<!----> | <!--16.5:4:reduced-->144<!----> |
| Com exploração ativa: bloqueadas + com patch + mitigadas | <!--16.5:1:xblocked-->8<!----> + <!--16.5:1:xrepaired-->4<!----> + <!--16.5:1:xreduced-->4<!----> | <!--16.5:2:xblocked-->8<!----> + <!--16.5:2:xrepaired-->4<!----> + <!--16.5:2:xreduced-->6<!----> | <!--16.5:3:xblocked-->9<!----> + <!--16.5:3:xrepaired-->4<!----> + <!--16.5:3:xreduced-->8<!----> | <!--16.5:4:xblocked-->10<!----> + <!--16.5:4:xrepaired-->4<!----> + <!--16.5:4:xreduced-->8<!----> |
| Recursos web que funcionam, de 24 testados | 24 | 22 | 21 | 16 |
| Speedometer 3.0 (15.4 sem o Hisn)¹ | 15.4 | mesmo JIT do nível 1 | 10.5 | 8.8 |

As contagens são para o iOS 16.5, que não tem a correção da Apple para <!--16.5:open-->1639<!----> CVEs conhecidas, <!--16.5:xopen-->37<!----> delas exploradas ativamente.

- Bloqueada: não é possível alcançar o código vulnerável, ou os dados malformados são rejeitados antes de chegar a ele.
- Com patch: o Hisn corrige o bug na memória, nos apps, nas páginas web e na maioria dos serviços do sistema. Serviços que não carregam tweaks continuam vulneráveis. CVE-2024-23214 tem patch no nível 1 e é bloqueada a partir do nível 2.
- Mitigada: o bug é mais difícil de explorar, mas a exploração ainda pode ser possível. Nos níveis 3 e 4, <!--16.5:3:general-->37<!----> dessas CVEs são cobertas apenas por um reforço geral (sem JIT, sem memória RWX).

Desativar componentes também protege contra bugs neles que ainda não são públicos. O [COVERAGE.md](../COVERAGE.md) lista cada CVE com seu status em cada nível e as evidências que o sustentam.

CVEs exploradas ativamente que o Hisn bloqueia ou corrige com patch em versões compatíveis (o **Relatório de Vulnerabilidades**, em Ajustes, mostra as que afetam a sua):

| Status | CVE |
|---|---|
| Bloqueada a partir do nível 1 | <!--used:1:blocked-->CVE-2022-42856, CVE-2023-23529, CVE-2023-32439, CVE-2023-37450, CVE-2023-41993, CVE-2023-42917, CVE-2024-23222, CVE-2024-44308, CVE-2025-43529, CVE-2026-125350<!----> |
| Bloqueada a partir do nível 3 | <!--used:3:blocked-->CVE-2022-48503, CVE-2023-32435, CVE-2023-43010<!----> |
| Bloqueada no nível 4 | <!--used:4:blocked-->CVE-2022-2294, CVE-2023-5217<!----> |
| Com patch em todos os níveis | <!--used:1:repaired-->CVE-2022-22620, CVE-2023-32373, CVE-2025-24200, CVE-2025-43200, CVE-2026-86950, CVE-2026-111497<!----> |

<details><summary>O que muda em cada nível</summary>

| Nível | Proteção | Desvantagens |
|---|---|---|
| 1 Equilibrado | Todos os patches. Compiladores JIT otimizadores desativados. Apenas formatos de imagem comuns (até o iOS 17.1), com verificação de WebP, TIFF e DNG. Sem acesso ao IOKit para páginas web. Sem XSLT | Cálculos pesados em páginas web ficam de 2 a 10 vezes mais lentos. Sem arquivos PDF como imagens em páginas web, sem prévias automáticas de cartões da Carteira no iMessage |
| 2 Reforçado | WebGL, WebGPU, Web Audio e recursos web pouco usados desativados. Sem prévias de modelos 3D. Sem restauração de backups pelo computador. O AirDrop pergunta antes de cada arquivo | Alguns jogos 3D, mapas, ferramentas de áudio e envios de pastas em sites não funcionam, e algumas chamadas no navegador não têm criptografia de ponta a ponta. A restauração precisa ser permitida antes; fazer backup continua funcionando |
| 3 Forte | JIT e WebAssembly desativados | Cálculos pesados ficam de 4 a 50 vezes mais lentos, e alguns poucos apps web não funcionam |
| 4 Máximo | Modo de Isolamento da Apple para páginas web (iOS 16 e posteriores). WebRTC desativado. Sem Siri, Visualização Hoje ou Busca com o dispositivo bloqueado | Sem chamadas no navegador, sem fontes web, sem armazenamento offline, alguns envios de arquivos não funcionam. Alguns sites modernos aparecem incompletos. Alguns cálculos ficam até 100 vezes mais lentos |

</details>

¹ Sem os subtestes que usam componentes web, que não funcionam no Modo de Isolamento.

## Limitações

- Vulnerabilidades no kernel, em drivers e na maioria dos serviços do sistema não são corrigidas. Isso inclui as [usadas pelo Dopamine e pelo TrollStore](../DESIGN.md#vulnerabilities-used-by-dopamine-and-trollstore).
- Um invasor que já tem acesso root ou ao kernel pode desativar o Hisn.
- Não há proteção no modo de segurança nem, depois de uma reinicialização, até você fazer o jailbreak novamente.
- O BlastDoor, o processo em sandbox que analisa as mensagens do iMessage, não carrega tweaks, então o Hisn não é executado nele.
- As verificações de imagens não são executadas nas extensões dos apps, como as extensões de notificação e de compartilhamento do WhatsApp, Telegram e Signal.
- Apps que ainda usam UIWebView ou trazem seus próprios decodificadores de imagem não são cobertos nessas partes.
- A CVE-2023-43000, usada pelo Coruna no iOS 16.2 a 16.5.1, é apenas mitigada, a partir do nível 3.
- A varredura procura apenas vestígios publicados. Um resultado limpo não prova que um dispositivo nunca foi comprometido.

O Hisn foi testado com arquivos comuns e malformados, não com exploits reais. Uma CVE conta como não corrigida se a sua versão do iOS não tem a correção da Apple; a Apple não publica quando um bug foi introduzido. Veja o [TESTING.md](../TESTING.md).

## Relatórios de compatibilidade

O Hisn usa funções privadas do iOS que mudam entre versões, então relatórios de outros dispositivos são bem-vindos, principalmente de iPads, de dispositivos com A8 a A11 e do iOS 15.0 a 15.3, 17, 18 e 26 ([os mais procurados](../VERSIONS.md#most-wanted-reports)).

1. Abra um site no Safari e abra o app Mensagens. Depois vá para **Ajustes → Hisn → Ajudar a Melhorar o Hisn**.
2. Confira o texto. Ele contém o modelo do dispositivo, a versão do iOS e os ajustes do Hisn, mas nenhum app, conta ou arquivo. Nada é enviado automaticamente.
3. Toque em **Continuar no GitHub**. Se você não tem conta no GitHub, toque em **Copiar ou Compartilhar** e envie o texto para [@yousef_dev921](https://x.com/yousef_dev921) no X.

[Corrigir ou adicionar uma CVE](https://github.com/Yousef-Dev921/Hisn/issues/new?template=claim.yml) · [Relatar um problema](https://github.com/Yousef-Dev921/Hisn/issues/new?template=problem.yml)

## Linha de comando

```
hisnctl status            ajustes e partes instaladas
hisnctl level 1|2|3|4     definir o nível de proteção
hisnctl verify            verificar se o Hisn está ativo nos apps em execução
hisnctl restart           fechar apps suspensos que ainda usam ajustes antigos
hisnctl report            relatório de compatibilidade deste dispositivo
hisnctl audit             CVEs conhecidas que esta versão do iOS não corrige
hisnctl scan              procurar vestígios de kits de exploits conhecidos (somente leitura)
hisnctl check FILE        verificar uma imagem WebP, TIFF ou DNG ou uma fonte
hisnctl harden --check    encontrar permissões de arquivo e ajustes de SSH inseguros
hisnctl disable | enable  desativar ou ativar o Hisn
```

`status`, `audit` e `check` funcionam sem root; os outros comandos precisam de `sudo`. A maioria dos comandos aceita `--json`.

## Compilação

Você precisa de um Mac com Xcode, do [Theos](https://theos.dev) em `~/theos`, do `iPhoneOS16.5.sdk` de [theos/sdks](https://github.com/theos/sdks) em `~/theos/sdks` e de `brew install ldid xz`.

```
make package FINALPACKAGE=1
make test
```

[Como contribuir](../../CONTRIBUTING.md) · [Adicionar um patch](../ADDING_A_FIX.md) · [Design](../DESIGN.md) · [Banco de dados de CVEs](../../db/README.md) · [Política de segurança](../../SECURITY.md) · [Registro de alterações](../../CHANGELOG.md)

## Créditos

Os dados das CVEs vêm dos avisos de segurança da Apple, dos commits do WebKit, da lista KEV da CISA e dos relatórios do Google Threat Intelligence. O decodificador Brotli em `fixes/brotli` é do Google. O Hisn e o decodificador são distribuídos sob a licença MIT.

<p align="center">Desenvolvedor: <a href="https://x.com/yousef_dev921">@yousef_dev921</a></p>
<p align="center"><sub>Feito com ❤️ na Arábia Saudita</sub></p>
