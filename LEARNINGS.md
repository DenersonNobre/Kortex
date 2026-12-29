# Aprendizados — kortex

> Transversais promovidos para os canônicos do Oráculo (regra de ouro):
> `topics/flutter.md` (Puro sem 7z, Flutter 3.50 × zero-deps, limite do barrel com ponto),
> `topics/git-multiagent.md` (`assume-unchanged` esconde deleção),
> `topics/devops-docker.md` (`container.network` inexistente mata jobs em 2s).
> Detalhe de implementação desta sessão: entradas datadas abaixo.

## 2026-12-25 — `IKortexModule`: invariância de `KortexProvider<T>` e fechamento via `extension type` + `extension`

- **Problema:** `KortexProvider<T>` é invariante em `T` em Dart; `List<KortexProvider<IKortexUseCases>>` rejeita `KortexProvider<ClientsListUseCases>`. Por outro lado, abrir os getters para `List<KortexProvider<dynamic>>` permitia que o dev registrasse `KortexProvider<QualquerCoisa>` sem passar por `bindRepo`/`bindUseCase`/`bindController`, e um getter `providers` na classe base podia ser sobrescrito.
- **Solução:**
  1. `extension type const KortexRepoProvider._(KortexProvider<dynamic> raw) {}` (e análogos `KortexUseCaseProvider`, `KortexControllerProvider`) com construtor privado `._`, tornando `bindRepo`/`bindUseCase`/`bindController` a única forma de instanciar cada camada (custo zero em runtime).
  2. `extension KortexModuleProviders on IKortexModule` fora da classe para `providers` (em Dart, `extension` não pode ser sobrescrita por subclasses).
- **Prova:** `packages/kortex_state/` (154/154) e `poc/` (105/105) verdes com `puro -e 3.47.6`.

## 2026-12-11 — `kortex_cli`: contenção lexical não bloqueia junctions

- **Sintoma reproduzido:** `kortex module clients` retornava sucesso e criava arquivos no diretório externo quando `lib/modules` era uma junction para fora da raiz do projeto.
- **Causa:** o path guard normalizava segmentos, mas não inspecionava links reais; o writer concatenava a raiz e gravava pelo caminho do filesystem.
- **Mitigação:** rejeitar componentes existentes classificados como link no guard e repetir a verificação no writer antes e depois de criar diretórios.
- **Prova:** teste de junction falhou antes do fix porque o comando retornou `0` (esperado `64`) e passou depois, preservando sentinel externo. Caminhos normais continuam cobertos pela suíte.
- **Limite:** a validação não elimina TOCTOU se outro processo local alterar diretórios no intervalo entre checagem e escrita.

## 2026-12-10 — Conflito estrutural: analysis_server_plugin exige `lib/main.dart`, pub valida nome ≠ pacote

- **Sintoma:** dry-run do CI falhou (exit 65) no `kortex_lint`: "The name of lib/main.dart, 'main', should match the name of the package, 'kortex_lint'".
- **Causa:** o protocolo do `analysis_server_plugin` EXIGE o arquivo em `lib/main.dart` (doc oficial do SDK: "One source file is required, at lib/main.dart" — o Analysis Server gera código importando-o). O validador do pub compara o nome da biblioteca com o nome do pacote. Conflito sem rename possível dos dois lados; `library kortex_lint;` como tentativa de contorno é rejeitado pelo Dart (`library_directive_not_first` + `unnecessary_library_name` — nomes de biblioteca são desencorajados em 2026).
- **Fix:** exceção documentada e ESTREITA no passo de dry-run do CI: tolera APENAS exit 65 do `kortex_lint`; qualquer outro erro do pacote falha o gate normalmente.
- **Lição:** gate não é dogma — quando uma convenção oficial de ferramenta (SDK) conflita com um validador (pub), documente o conflito no gate em vez de afrouxar tudo ou torturar o código.

## 2026-12-10 — Gate de dry-run pegou débito em flagrante: CHANGELOG atrás do pub.dev

- **Sintoma:** CI vermelho no push dos lints — passo novo `Publish dry-run` exit 65: "CHANGELOG.md doesn't mention current version (0.1.2); latest published is 0.1.3".
- **Causa:** kortex_lib 0.1.3 publicado no pub.dev sem o repo acompanhar (diff local pendente = débito D-04).
- **Fix:** fechar D-04 (UC-20.02 antecipado) — description/doc-comment/README alinhados aos 7 re-exports, CHANGELOG consolidado com datas da API do pub.dev, teste de regressão de exports (Red-Before-Green). Dry-run local: exit 0, 0 warnings.
- **Lição:** o dry-run no CI é o primeiro detector automático de divergência repo↔pub.dev — vale exatamente por pegar o débito que só apareceria na próxima publicação manual.

## 2026-12-10 — Leak tracker acusou, mas o vazado era do TESTE: leia o código antes de confiar no briefing

- **Sintoma:** gate novo do `kortex_widgets` acusou 13 objetos (`TextEditingController`, `Image`/`ImageInfo`/`ImageStreamCompleterHandle`/`_CachedImage`).
- **Diagnóstico real:** ambos os widgets (`AsyncImage`, `PillField`) são **Stateless e corretos** — o controller era criado pelo próprio teste sem `dispose` (fix: `addTearDown(controller.dispose)`), e os objetos de imagem são retenção do `ImageCache` global por design (fix: `pumpWidget(const SizedBox())` + `imageCache.clear()` + `clearLiveImages()` no fim do teste).
- **Lição:** o briefing do orquestrador ("widget não dispõe controller interno") estava errado; o subagente que leu o código corrigiu o alvo do fix. Cadeia de evidência vence briefing — sempre.

## 2026-12-10 — Teste que invoca ferramenta externa: separador de PATH e cache de máquina

- **Sintoma (achado do /review):** teste que procura `flutter` no PATH usava `split(';')` — no Linux (CI ubuntu) nunca encontraria: o teste-âncora seria pulado 100% do tempo silenciosamente.
- **Fix:** separador por plataforma (`Platform.isWindows ? ';' : ':'`); fallback de PUB_CACHE hardcoded da máquina dev removido — retry offline só com `PUB_CACHE` do ambiente, senão skip com motivo claro.
- **Lição:** testes que invocam binários externos precisam tratar plataforma E ambiente explicitamente — um skip silencioso no CI esconde o próprio DoD.

## 2026-12-10 — PATH do shell resolve Puro errado: `flutter` no PATH ≠ toolchain do projeto

- **Sintoma:** `flutter analyze` de subagente reportou 62 deprecações `material_ui` inexistentes no CI (3.47.6 passou limpo).
- **Causa:** o PATH do shell resolvia o Puro env `v3-50-0` enquanto o `.puro.json` fixa `v3-47-6`. Sob 3.50, `material.dart` emite deprecações; sob 3.47.6, não.
- **Fix (para qualquer agente/subagente):** prefixar o PATH com o env do projeto antes de qualquer comando: `$env:Path = 'A:\Ferramentas\Puro\envs\v3-47-6\flutter\bin;' + $env:Path`. Efeito colateral a vigiar: `pub get` sob o SDK errado edita `pubspec.lock` (bump de `meta`/`vector_math`) — reverte-se com `git checkout -- <lock>` e refaz `pub get` no toolchain certo.

## 2026-12-10 — `pub get --offline` em CI fresco é antipadrão

- **Sintoma:** scaffold gerado resolvia e compilava na máquina dev, mas falhava no CI com "could not find package kortex_widgets in cache".
- **Causa:** `--offline` usa APENAS o cache local do runner — runner novo nunca baixou os pacotes hospedados (todos publicados, confirmado via API do pub.dev antes de trocar a estratégia).
- **Fix:** `pub get` online no teste (rede é garantida no CI); lógica de retry de PUB_CACHE morta junto.
- **Lição:** `--offline` só faz sentido onde o cache é conhecido e estável (máquina dev). Em CI, confira a publicação real na API do pub.dev antes de escolher offline — e confirme que o CHECKPOINT "N pacotes publicados" está atualizado (estava defasado: listava 6, a API mostrava mais).

## 2026-12-10 — Gate estreito é gate cego: format check local deve rodar no MESMO escopo do CI

- **Sintoma:** CI passava (6 alvos) enquanto o push com o CI novo reprovou em `kortex_br` e 10 pacotes nunca gateados (59 arquivos fora do padrão).
- **Causa:** o format check local cobria os 14 paths do CI **antigo**; o loop novo cobre os 15 pacotes + poc + example.
- **Fix:** rodar o mesmo loop do CI localmente antes de push (`dart format --output=none` por pacote). Verificação ≠ do gate = verificação morta.

## 2026-12-10 — Runner Gitea com glibc antigo mata `native_assets` (sqlite3)

- **Sintoma:** `kortex_sqlite` reprovava só no Gitea: `GLIBC_2.33 not found` em `libsqlite3.so` (10/11 testes).
- **Causa:** label do runner mapeava `ubuntu-latest` → `docker://node:20-bullseye` (glibc 2.31); o GitHub `ubuntu-latest` tem 2.35+ e passava.
- **Fix:** `.env` da stack gitlan (`ACT_RUNNER_LABELS`) + `/data/.runner` → `node:22-bookworm` (glibc 2.36) + restart do runner. Apps com `native_assets` compilam/linkam contra o glibc do container — o runner determina o piso do CI.

## 2026-12-10 — Gitea 1.22 não tem API REST de Actions: status/log vivem no SQLite

- **Fato:** endpoints `/actions/runs|tasks` retornam 404 no 1.22.6 (adicionados em versões posteriores); MCP/CLI de Actions falham todos.
- **Fonte autoritativa:** `docker exec <gitea> sqlite3 /data/gitea/gitea.db` — `action_run.status` (1=success, 2=failure, 6=running) e `action_task.log_filename` → log em `/data/gitea/actions_log/<owner>/<repo>/<xx>/<task>.log` (o `.log` só é materializado ao fim; durante execução, `action_task.log_size/updated` crescem — use-os como sinal de vida).
- **Rerun:** sem API/UI sem login → commit vazio re-dispara o workflow.

## 2026-12-10 — Herald: catálogo de rotas em formato antigo faz `send` falhar fechado

- **Sintoma:** `herald_send` → `ROTAS_INDISPONIVEIS`; `herald_read_inbox` → `IDENTIDADE_INVALIDA`.
- **Causas (duas):** `HERALD_MCP_ROUTES` apontava para `routes.json` (formato antigo `{"<canal>": {...}}`); o send espera `{routes: {"@alias": {channel: {platform, instance_id}, target}}}` — o formato novo vive em `send-routes.json`. E a identidade auto-gerada com `session_id` fake (`opc02@mainkort`) não é canônica.
- **Fix:** apontar a config para `send-routes.json` e fazer checkin com a sessão real → identidade canônica `opc<ord>@<hash-da-sessão>` (`herald-mcp.exe id --runtime opc` revela o formato). Lease de slot expira sozinho (~1h) — checkout não é possível de outra sessão.

## 2026-12-10 — Runner Gitea self-hosted não cacheia Flutter por job de matrix

- **Contexto:** UC-15.01 (CI matrix dos 15 pacotes) avaliou `strategy.matrix` vs passos sequenciais.
- **Decisão:** sequencial — em matrix, cada job repetiria a instalação do SDK Flutter no runner self-hosted do Gitea (sem cache entre jobs), custo alto por push; sequencial instala 1× e mantém paridade GH/Gitea trivial (steps byte-idênticos, só o setup do SDK difere).
- **Trade-off:** perde paralelismo de jobs; ganha simplicidade e custo. Revisitar se o gate ficar lento (>15 min).

## 2026-11-23 — `dart format` no CI antes do `pub get` falha ao resolver `analysis_options.yaml`

- **Sintoma:** o workflow do GitHub Actions (`45099719485`) falhou no step `Format check` com `Failed to resolve package URI "package:flutter_lints/flutter.yaml"`.
- **Causa:** `dart format` lê `analysis_options.yaml` de cada pacote, mas rodava **antes** de `flutter pub get` gerar `.dart_tool/package_config.json`.
- **Fix:** mover `flutter pub get` na raiz do workspace para **antes** do `dart format --output=none --set-exit-if-changed`.

## 2026-11-23 — `example/` fora do workspace não pode misturar `path:` e `hosted` para o mesmo pacote

- **Sintoma:** `flutter pub get` em `packages/kortex_persist/example/` falhou com `version solving failed` (`kortex_persist from path is forbidden`).
- **Causa:** `kortex_persist` dependia de `kortex: ^0.2.2` (hosted), enquanto `example/` declarava `kortex: path: ../../kortex_state`.
- **Fix:** manter `kortex: ^0.2.2` (hosted) no `example/pubspec.yaml` quando o exemplo está fora do `workspace:` raiz.

## 2026-11-20 — `LeakTesting` do `flutter_test` NÃO enxerga controller que não é `ChangeNotifier`

- **Sintoma:** a suíte da POC rodava 103 testes verdes e nenhum deles verificava vazamento. O pacote tinha gate (`test/flutter_test_config.dart` + prova negativa), a POC não.
- **Causa (a parte que engana):** ligar `LeakTesting.enable()` **não** cobre o risco real deste projeto. `IKortexController` implementa `IKortexDisposable`, **não** estende `ChangeNotifier` — e o leak tracker do Flutter só conhece objetos que despacham `dispatchObjectCreated/Disposed` (framework). Controller nosso esquecido é invisível para ele; o gate ficaria verde com a capacidade morta.
- **Fix (duas camadas):** (1) `LeakTesting.enable()` na config para objetos do framework; (2) gate de ciclo de vida próprio — `track(controller)` + `tearDown` chamando `assertAllDisposed` sobre `isDisposed`, que é estado real do controller (não inventário).
- **Prova negativa dos dois lados:** teste sintético (controller vivo reprova / descartado aprova) **e** mutação em teste real (`controller.dispose()` removido) reprovando o próprio teste que vazou. Sem a mutação, o gate seria só declaração.
- **Corolário:** em qualquer biblioteca que ofereça ciclo de vida próprio (`dispose`), "ativar leak tracking" não é suficiente — a classe precisa expor estado de descarte (`isDisposed`) para o gate conseguir julgar. Se não expõe, o primeiro passo é expor.

## 2026-11-20 — Agregado de apoio que é o próprio usuário não deve virar entidade

- **Sintoma de projeto:** a POC modelava `Technician` como agregado (cadastro + dropdown no formulário). O dono do produto apontou que, num app de campo, **o técnico é quem está usando o app** — o cadastro era um modelo de despacho/back-office que ninguém pediu.
- **Causa:** confundir "papel no negócio" com "agregado persistido". O técnico é **identidade de sessão**, não um registro a ser escolhido; escolher a si mesmo no formulário não faz sentido.
- **Fix:** módulo `session` com `SessionUser` (nome + especialidade) e porta `ISessionProvider`; `Visit.technicianName` guarda o nome como **snapshot** (histórico não muda se o usuário mudar de nome); o agregado `Technician` foi removido. Em produção a identidade vem do servidor — o cliente nunca é fonte de autorização de papel.
- **Prevenção:** antes de criar agregado para uma pessoa do domínio, perguntar "ela escolhe o próprio nome numa lista?". Se a resposta é não, é sessão, não entidade.

## 2026-11-20 — Fronteira de bounded context se mede por onde o dado mora, não pela tela que o mostra

- **Sintoma:** `Client` morava em `modules/visits/domain/` e o cadastro estava na fachada de **visitas** — a tela de Clientes consumia a fachada de outro contexto só porque foi a primeira a existir.
- **Causa:** o agregado nasceu como dependência de `Visit` e nunca foi promovido quando ganhou tela e commands próprios.
- **Fix:** `modules/clients/{domain,data,commands,features}` com `ClientUseCases`; `visits` depende só da **porta** (`ClientRepository`) para validar e resolver nome no join; `VisitsController` perdeu `createClient` (virou código morto da tela antiga).
- **Prevenção:** quando um conceito ganha tela, commands e ciclo de vida próprios, ele deixa de ser detalhe de outro contexto — mover no mesmo commit, não "depois". Código morto de tela antiga (`createClient` no controller de visitas) é o sintoma de que a fronteira ficou para trás.

## 2026-11-20 — Providers inline em `StatelessWidget` recriam o escopo a cada build

- **Sintoma:** ao cadastrar um cliente e voltar para a lista, o item **sumia**; e trocar de aba zerava as listas. Comprovado por print: o controller consultado tinha `[Empresa Nova]`, mas a tela mostrava 0 tiles.
- **Causa:** o escopo por area (`ClientsScope`) era `StatelessWidget` e construia `KortexScope(providers: [KortexProvider(...)])` **dentro do `build`** — lista nova a cada rebuild, e o `KortexScope` compara providers por **identidade**: lista diferente ⇒ descarta tudo e recria o controller. O controller que a tela lia nao era o mesmo que recebeu o dado.
- **Fix:** escopo por area virou `StatefulWidget` com a lista de providers criada **uma vez** em `didChangeDependencies` (`_providers ??= [...]`).
- **Prevencao:** em `KortexScope`, providers devem ser `const`/estaveis; se dependerem de `context`, crie-os uma vez num `State`. Teste de regressao cobre navegacao entre areas preservando o estado.

## 2026-11-20 — Seed de dados pertence ao store, nao a tela

- **Sintoma:** o cliente de demonstracao nao aparecia na area de Clientes (lista vazia) porque o seed rodava no controller de Visitas e a lista de Clientes ja havia carregado antes.
- **Causa:** ordem assincrona entre duas areas — sem vinculo reativo entre elas, o dado criado depois nao aparecia.
- **Fix:** `InMemoryClientStore/InMemoryTechnicianStore(seedDemo: true)` semeiam no construtor (o "open" do banco), de forma sincrona — nenhuma tela depende da ordem de carga da outra.
- **Prevencao:** dado inicial e responsabilidade da camada de dados/migration, nunca de um controller de tela.

## 2026-11-20 — Filtro "pula" ao selecionar: duas causas medidas (chip e Column)

- **Sintoma (relatado na UI):** ao clicar numa opção do filtro, ela "centraliza e volta para a esquerda".
- **Causa 1 — `ChoiceChip` cresce ao selecionar:** ele exibe `checkmark` por padrao; medido, o chip ia de **160,9 px para 180,9 px** e o layout refluia. Fix: `showCheckmark: false` (largura estavel).
- **Causa 2 — linha centralizada durante o `Loading`:** o `Column` usa `crossAxisAlignment.center` por padrao e, com o corpo em spinner, nada forcava a largura — a linha de filtros **encolhia e centralizava** (x=50,2) e voltava para a esquerda (x=0) quando os dados chegavam. Fix: `crossAxisAlignment: CrossAxisAlignment.stretch` no `Column`.
- **Prova e prevencao:** teste de regressao mede `tester.getRect(chip)` em varios frames da troca de filtro e exige retangulo identico — o bug e' de layout, entao a assercao e' geometrica, nunca "olhar a tela".

## 2026-11-20 — `Navigator.pop` assíncrono: a rota só some no frame seguinte

- **Sintoma:** o dialog de nova visita não fechava no teste mesmo com `pop()` comprovadamente chamado (`print` mostrou `canPop=true` e a chamada executada) — e o dado tinha sido salvo.
- **Causa:** o `pop()` acontecia **depois** do último frame (a ação é `async` e resolve em microtask); a remoção da rota só se materializa no frame seguinte, e o teste assertava logo após um `pump` único.
- **Fix:** fechar com `await tester.pumpAndSettle()` (ou um `pump` extra) após a ação assíncrona — nunca `expect` imediatamente após o `pump` que consumiu o `await`.

## 2026-11-20 — Latência simulada encadeada: medir antes de fixar o `pump`

- **Sintoma:** teste de widget falhava com a lista ainda em `KortexAsyncLoading` após `pump(400ms)`, embora cada store tivesse 200ms.
- **Causa:** a carga encadeia **dois** acessos sequenciais (`listClients` então `listTechnicians`) = ~400ms, e o `pump` de 400ms caiu exatamente na borda (microtask após o último frame).
- **Prevenção:** com latência simulada, medir a cadeia (n × latência) e usar folga (`pump(2s)` ou `pumpAndSettle`); o teste unitário correspondente usa `Duration.zero` para não pagar o custo.

## 2026-11-20 — `flutter test` ignora vazamentos por padrão: `LeakTesting.enable()` e o contrato do config

- **Sintoma:** um `ValueNotifier` deliberadamente não descartado **passou** no `flutter test` — o gate de leak não reprovava nada. Ligando o tracking, apareceram 3 vazamentos: 1 real do pacote (`_KortexScopeState` + `StatefulElement` vivos quando `create` lança `StateError` em `initState`), 1 do teste (`ChangeNotifier` sem dispose) e 1 do probe.
- **Causa (medida no SDK):** `leak_tracker_flutter_testing` sobe com `LeakTracking.phase = const PhaseSettings.ignored()` — **vazamentos são ignorados por padrão**; o reporter padrão (`expect(leaks, isLeakFree)`) só reprova com o tracking ligado.
- **Contrato do `flutter_test_config.dart` (erro próprio, medido):** o `flutter_tools` chama `test_config.testExecutable(<main do teste>)` — a assinatura correta é `Future<void> testExecutable(FutureOr<void> Function())` **assíncrona e awaiting** o main. Sem o `await`, o runner encerra antes dos testes se registrarem ("No tests were found"); com assinatura síncrona, o runner nem compila (`Method not found: 'testExecutable'`).
- **Fix do pacote:** criação eager do `KortexScope` saiu do `initState` para o primeiro `build` — assim o element monta e o framework descarta o `State` normalmente (o `StateError` continua reportado e capturado por `takeException`).
- **Prevenção:** `test/flutter_test_config.dart` versionado liga o gate para toda a suíte, e `kortex_leak_gate_test.dart` é a prova negativa (cria objeto rastreado e não descartado, afirma que o tracker acha e que `isLeakFree` reprovaria).

## 2026-11-20 — `is` com early-return NÃO promove união selada genérica

- **Sintoma:** `if (x is Fail<T>) return ...; x.value` não compilou (`The getter 'value' isn't defined for type 'Result<T>'`) — provado em isolamento com `sealed` mínima + em `Category.draft`/`Task.draft`.
- **Causa (verificada, não suposição):** a negação do `is` não subtrai o ramo testado quando há parâmetro de tipo envolvido, mesmo com a hierarquia selada completa no mesmo arquivo.
- **Fix/padrão da casa:** `as Ok<T>` explícito após o guard; alternativa idiomática é `switch` com pattern (`case Ok(value: final v)`), que destrutura com segurança. Candidato a `topics/flutter.md` quando houver fluxo de claim.

## 2026-11-20 — Campo novo em entidade exige grep em todos os pontos de (re)construção

- **Sintoma:** `categoryId` sumiu na persistência: 2 testes falharam (`deleteCategory` liberou categoria em uso; `listByCategory` voltou vazio) — causa única no `_insert` do adapter, que reconstruía `Task` sem o campo novo.
- **Causa:** o campo foi adicionado à entidade e ao construtor, mas o adapter tem seu próprio ponto de construção (`Task(...)` explícito) que o compilador não acusou (todos os campos têm default).
- **Prevenção:** ao adicionar campo com default, grepar `Task(` no repo inteiro — construtor nomeado com defaults nunca quebra sozinho, e o teste que cobre o join (`listByCategory` com nome resolvido) é o que denuncia.

## 2026-11-19 — Barrel com ponto (`.reactive.dart`) não embarca no pub.dev

- **Sintoma:** `dart pub publish --dry-run` listou `kortex_*.dart` mas omitiu `.reactive.dart` do arquivo a publicar — o barrel funcionava local/git/CI e sumiria para consumidores do pacote.
- **Causa:** o empacotador do pub ignora dotfiles ao montar o archive; nada no `flutter analyze` ou `flutter test` acusa (15/15 verdes com o ponto).
- **Prevenção:** todo barrel novo passa por `dart pub publish --dry-run | Select-String <arquivo>` antes da release (prova incluída na `UC-04.04`); barrels publicados nunca usam prefixo `.`.

## 2026-11-19 — `KortexComputed` observado recomputa na hora; sem observador, só dirty
- **Sintoma:** `KortexComputed` avisava a jusante ao invalidar e só recomputava na leitura — derivado igual gerava notificação fantasma (teste `só notifica quando o derivado muda` falhou com 1 aviso onde esperava 0).
- **Causa:** notificação ansiosa antes da comparação por `equals`; a SPEC pede invalidação em cascata, mas o `equals` do construtor só faz sentido se gatear o aviso.
- **Fix:** sem observadores, só `_isDirty = true` (lazy); com observadores, `_recompute()` imediato e aviso só se o derivado mudou (`_storeIfChanged`). `KortexSelector` continua como filtro de rebuild na UI.


## 2026-11-19 — Ponte `toStream` estourou a pilha por assinar via tracker

- **Sintoma:** `toStream` com `runWithObserver` na anexação entrou em recursão infinita (`Stack Overflow`): `recordRead` chama `onRead` já na coleta, e a ponte lia+emitia de novo a cada aviso.
- **Causa:** `onRead` serve a dois momentos (coleta vs. notificação); `Computed`/`Effect` distinguem com `_isCollecting`, mas ponte folha não precisa de coleta.
- **Fix:** `_SignalStream._attach` assina direto via `node.addObserver(bridge)` — sem moldura de tracker; `onRead` passa a disparar só em mudança real, e o `cancel` remove o observador.

## 2026-11-20 — CI dupla provada: verde 2× e vermelha no teste sabotado

- **Sintoma:** `flutter analyze` local verde, CI vermelha — e runner Gitea matando jobs em 2s (`network gateway_net not found`).
- **Causa (3×):** (1) rede do runner apontava para `gateway_net` inexistente (fix: `gitlan_net` + restart, com flag de assar na imagem); (2) Flutter 3.50.0 deprecia `material.dart` e `analyze` sai != 0 até para `info` — migração quebraria o RNF-01, então pin 3.47.6; (3) prova negativa 2 falhou no *format* (arquivo não formatado), não no *test*.
- **Prova final:** GitHub — main verde 2× (`44670837671`, `44671303872`), prova 3 vermelha no step Test (`80 passed, 1 failed`, run `44671612004`); Gitea — pipeline completa no runner corrigido, `No issues found!`, vermelha no sabotado (run 66). Prova 2 (`44670894144`) valeu pelo gate de formato.
- **Prevenção:** pin de toolchain documentado nos workflows; prova negativa futura deve passar no format local antes do push.

## 2026-11-20 — CI pinada na 3.47.6: 3.50.0 deprecia `material.dart`

- **Sintoma:** CI verde local (env padrão 3.47.6) e vermelha no GitHub com 7 infos `deprecated_member_use` pedindo `package:material_ui` — que não existe no SDK (só como pacote externo).
- **Causa:** `flutter analyze` sai com exit != 0 para qualquer nível, inclusive `info`; migrar quebraria o RNF-01 (zero dependências externas).
- **Fix:** workflows pinados na 3.47.6 (última sem a depreciação; mesma de todos os verdes locais). Revisitar quando o RNF-01 permitir ou o `material_ui` vier no SDK.

## 2026-11-20 — Testes async de widget: aguardar o `Future`, não o `pump`

- **Sintoma:** 3 testes quebraram sem defeito na lib: `complete()` + 1 `pump()` não garantia a continuação do `Future`; `showSnackBar` insere overlay que só constrói no frame seguinte; `TextEditingController.value` tipa `TextEditingValue`, não `String`.
- **Causa:** `pump()` não ordena microtasks do `Future` do recurso; overlay precisa de frame extra; tipo do `ValueListenable` é o do `value`, não o do texto.
- **Fix:** aguardar o `Future` do `refresh()` antes do `pump` (determinístico); `pump` duplo pós-`showSnackBar`; separar teste `ValueNotifier<String>` (fluxo) de `TextEditingController` (posse pós-dispose).

## 2026-11-20 — `KortexSelector` compõe `Computed` + `Watch` em vez de observar direto

- **Sintoma:** seletor precisava de coleta de deps, comparação por `equals`, agenda fora de fase e ciclo de vida — tudo já testado em `KortexComputed`/`KortexWatch`.
- **Causa:** reimplementar duplicaria a máquina de invalidação (e os seus bugs).
- **Fix:** `_KortexSelectorState` guarda só o `KortexComputed` (com o `equals` do widget) e o `build` retorna um `KortexWatch` interno que lê o derivado; `didUpdateWidget` recria o derivado e o rebuild do pai reassina o `Watch` interno.

## 2026-11-19 — `capture` precisa de token de tipo explícito

- **Sintoma:** `KortexScope.capture` montava providers `KortexProvider<dynamic>.value` cujo `type` resolvia `dynamic` — leitura no dialog lançava `StateError` de provider ausente mesmo com a instância coletada.
- **Causa:** o mapa do escopo é chaveado pelo `type` do provider; genérico apagado (`dynamic`) nunca casa com `T` na resolução, e o `as KortexProvider<T>` ainda quebraria o cast.
- **Fix:** `_CapturedProvider` privado carrega o `Type` coletado junto do valor; `_materialize` sem cast de provider (só `as T` no valor, com cheque real em runtime).

## 2026-11-19 — Um provider por `Type`: duplicata colide, não ordena

- **Sintoma:** teste de LIFO com dois providers do mesmo `Type` descartou só um (`['b']` em vez de `['b','a']`) — o mapa `_effective`/`_instances` usa `Type` como chave e o segundo registro sobrescreveu o primeiro.
- **Causa:** escopo resolve por tipo; dois providers do mesmo tipo na mesma lista é erro de configuração, não fila.
- **Fix:** teste usa tipos distintos (`TaggedDisposable<ServiceA>` vs `<ServiceB>`); semântica documentada — um `Type`, um provider por escopo (o `overrides` da `UC-03.02` substitui, nunca duplica).

> Aprendizados específicos DESTE repositório (arquitetura, decisões, gotchas do projeto). (arquitetura, decisões, gotchas do projeto).
> Os transversais (qualquer projeto da mesma stack) sobem para `agents/rules/topics/<stack>.md`
> ou `agents/rules/global_learnings.md`; procedimento reutilizável vira Skill.
> Antes de deixar algo só aqui, teste: **"valeria se eu clonasse outro projeto de tecnologia
> idêntica?"** — sim → promove; não → fica. Nunca nomear projeto/cliente/tabela de outro
> contexto nos canônicos; aqui o contexto local é permitido e desejado.

## 2026-11-19 — Decisões de desenho pré-código na SPEC do Kortex

- **Sintoma:** Na revisão da `SPEC.md`, `KortexListener` com apenas `listener(context)` não conseguia descobrir sinais com `fireImmediately: false` sem disparar o efeito colateral no `initState`; além disso, `Listenable.toKortexSignal` colidia com `ValueListenable<T>.toKortexSignal()` por subtipagem em Dart.
- **Causa:** Misturar leitura reativa pura com efeito colateral na mesma closure impede descoberta segura de dependências na montagem; e extensões com o mesmo nome em `Listenable` e `ValueListenable<T>` geram ambiguidade estática no Dart.
- **Prevenção:** Manter `watch` separado de `listener` em `KortexListener<T>` (`docs/architecture/SPEC.md`) e usar nomes distintos (`ValueListenable<T>.toKortexSignal()` vs `Listenable.toKortexSignalWith<T>(read)`).

## Regras (não apagar ao instanciar)

1. Uma seção `## AAAA-MM-DD — <título>` por aprendizado, na mesma unidade de trabalho do fix.
2. Entrada sem sintoma medido é hipótese — marque como tal até ter evidência.
3. Ao remover código com entradas aqui, **generalizar o contexto** em vez de deletar
   (ex.: nome de app específico → "app Delphi com res em fresh clone").
4. Promoção: reutilizado em 2+ lugares → global; virou workflow → propor Skill.

## 2026-11-24 — POC: `AppResult`, `seedPreview` e `dart format`

- **Não duplicar patterns da `kortex_lib` no `core/` da POC**: nunca manter dois `Result` equivalentes nem enfraquecer a assinatura genérica `IResult<TSuccess, TFailure>` da biblioteca. Usar `typedef AppResult<T> = IResult<T, AppFailure>;` + `extension` em `poc/lib/core/result.dart`.
- **Separar `seedPreview` de `seedDemo`**: manter `seedDemo` mínimo para testes determinísticos (`List.single`, listas vazias) e usar `seedPreview: true` apenas em `poc/lib/main.dart` para visualização prévia rica.
- **`dart format` obrigatório antes do commit**: o CI executa `dart format --output=none --set-exit-if-changed`; rodar `dart format poc/lib poc/test` junto com `flutter analyze` e `flutter test` antes de commitar.

## 2026-11-26 — Auditoria dos pacotes: descarte, persistência e APIs nullable

> Parecer de auditoria + lacunas de evolução. Itens marcados como **[risco/bug]** exigem reprodução/teste antes de fix; itens **[evolução]** são capacidade/DX e devem entrar por épico/UC com DoR/DoD.

### Achados originais (endossados)

- **[risco/bug] Descarte composto precisa terminar todos os cleanups mesmo se um falhar**: `KortexDisposeBag.dispose()` marca o bag como descartado antes de percorrer callbacks; se um callback lança, os posteriores não executam e uma segunda chamada não retoma o trabalho. Testar falhas de callbacks e preservar o erro sem abandonar os demais recursos.
- **[risco/bug] Persistência assíncrona precisa ordenar operações e expor falhas**: `KortexPersistedSignal` dispara `write` sem aguardar; hidratação, mutação e `clear()` podem concorrer, e a API atual não oferece confirmação da escrita. Cobrir essas intercalações com armazenamento controlado por `Completer`.
- **[risco/bug] Parâmetro `T?` não distingue “omitido” de “valor null”**: `KortexField.reset(nextValue)` usa `nextValue ?? _initialValue`, portanto um campo nullable não pode ser explicitamente resetado para `null`; usar um contrato que represente presença separadamente (sentinela/sealed option).
- **[risco/segurança] `SecretCipher` não deve ser apresentado como proteção de segredos em produção sem cifra autenticada e derivação de chave apropriada**: a implementação atual usa AES-CFB64 e deriva a chave diretamente do segredo com SHA-256 seguido de MD5, sem salt nem autenticação. Mínimo: rotular limite; ideal: AEAD + KDF com salt/custo adequado + nonce/IV correto.
- **[esteira] A verificação de formatação deve usar o SDK do CI**: com Flutter 3.47.6/Dart 3.13.5, o gate atual identifica `kortex_app.dart` e `kortex_app_test.dart` como não formatados.
- **[contrato] Fronteira estrita de API pública (`@internal` + barrels enxutos)**: garantir que detalhes de `src/` não vazem nos exports públicos, mantendo `SemVer` previsível para consumidores. Aplicar em todos os pacotes, com atenção especial ao `kortex_lib`.
- **[evolução] Diagnóstico em `kDebugMode`**: hooks opcionais (sem custo em release) para inspecionar rebuilds de `KortexWatch`, resolução de `KortexScope` e falhas silenciosas em `KortexResource`/`KortexCommand`.
- **[evolução] Guia curto de "quando NÃO usar"**: documentar no `README` de cada pacote onde termina sua responsabilidade (ex.: `ValueNotifier` local de animação não precisa virar `KortexSignal`; regra de domínio não deve ir para `KortexForm`).

### Lacunas acrescentadas (parecer sênior)

- **[evolução][kortex] Observabilidade concreta**: labels debug em primitivas, rastreio opt-in de grafo/ciclo de vida, caminho para `dart:developer`/DevTools, e helpers de teste (matchers de `IKortexAsyncState`, controle de tempo para debounce/throttle). Sem especificação, “diagnóstico em kDebugMode” fica amplo demais.
- **[evolução][kortex] Ergonomia async segura**: `runIfActive`/guard em controller, `KortexCommand.canExecute`, cancelamento/“último vence” com semântica explícita, `KortexEffect.once` e `throttle` onde fizerem sentido.
- **[evolução][kortex_persist] Contrato de durabilidade**: além de ordenar/expor falhas, definir `debounceWrite`/`flush()`, política em erro (`fallback initial` vs rethrow/estado de erro), confirmação de escrita e versionamento/migração de payload (`version`, `migrate`).
- **[evolução][kortex_forms] Além do reset nullable**: validação async com cancelamento/estado `validating`, composição (`FormGroup`/arrays/campos aninhados), `submit`/`touchAll`/`reset` com semântica clara de `dirty/touched`, e bindings Flutter opcionais mantendo o núcleo testável sem `BuildContext`.
- **[evolução][kortex_lint] Quick fixes e regras de alto sinal**: quick fix para `autoDispose`/criação em `build`; regras para side effect em `Computed`, leitura reativa fora de tracking, descarte manual ausente, `autoDispose` em tipo não-disposable; códigos estáveis e mensagens com “por quê + exemplo”.
- **[evolução][kortex_lib] Governança de peso/deps**: política explícita de dependências e critério de split quando um eixo ganhar vida própria (`rest`, `sqlite`, `widgets`, `brlib`). Manter `Result`/erros/utilitários “sharp”, sem duplicar primitivas do `kortex` nem criar state management paralelo.
- **[processo] Prova negativa por achado**: cada item `[risco/bug]` deve entrar com sintoma reproduzido, teste vermelho, fix mínimo, teste verde. Para `DisposeBag`, cobrir callback que lança preservando erro e executando demais callbacks; para `KortexPersistedSignal`, cobrir corrida com `Completer`.

## 2026-11-26 — Mover código entre pacotes sem os testes perde cobertura em silêncio

- **Sintoma:** após extrair os widgets da `kortex_lib` para o `kortex_widgets`, o pacote novo tinha 1 arquivo de teste; os ~12 arquivos de teste dos widgets genéricos ficaram para trás na remoção, e a suíte "verde" (1/1) escondia a regressão.
- **Causa:** o commit de move levou só `lib/`; remoção na origem e port no destino em commits separados, sem checagem de contagem.
- **Fix:** port dedicado (13 arquivos, +69 testes, todos verdes de primeira — o que também validou a fidelidade da migração do código).
- **Prevenção:** commit que remove da origem deve conter o port no destino; contagem de testes do pacote novo ≥ origem, nunca menor sem justificativa (regra registrada nas propostas `kortex_widgets_p2.md` e `kortex_lib_split.md` §4).

## 2026-11-26 — Constraint de SDK divergente entre pacotes do workspace

- **Sintoma:** `kortex_widgets` com `flutter: ">=3.24.0"` enquanto os demais exigem `">=3.47.6"` — promete compatibilidade nunca exercida na matrix do CI (pin 3.47.6).
- **Causa:** escafado por template/valor padrão, sem revisão no review do pacote novo.
- **Fix:** uniformizado para `">=3.47.6"`.
- **Prevenção:** conferir `environment` no review de pacote novo; divergência de piso sem matrix que a prove é dívida, não flexibilidade.

## 2026-11-26 — Todo teste de widget prevê leak, com prova negativa (padrão UC-12.00)

- **Sintoma:** cobertura de descarte era "declarada" (teste monta widget, nunca verifica o pós-unmount) — o mesmo defeito do hook que só chamava o próprio hook (EPIC10, UC-10.06).
- **Decisão do PO:** todo teste que monta widget/controller prevê memory leak.
- **Padrão aplicado (evidência, `presenter_view_test.dart`, commit `aa04043`):** gate global no arquivo (`tearDown` descarta presenters rastreados e falha se restar vivo); assert de `isDisposed`/remoção por teste; **prova negativa executada** (troca `.value` → `create:` fez o teste falhar `+0 -1`; restaurado, verde). 7 testes, `flutter test` 75/75 no pacote no momento do commit.
- **Prevenção:** promovido a critério de Gate 3 nas propostas (`kortex_widgets_p2.md` e `kortex_lib_split.md` §4): teste de widget/controller sem assert de descarte + prova negativa reprova, salvo justificativa. Vale dali em diante; EPICs 10/11 não reabertas.

## 2026-11-26 — EPIC11 & `kortex_lint`: extração `kortex_br`/`kortex_widgets`, `example/` e AST não resolvido

- **Port 1:1 de testes na extração de módulos**: ao mover `widgets/` e `brlib/` de `kortex_lib` para `kortex_widgets` (`src/widgets/` + `src/br/` com 1 widget por arquivo) e `kortex_br` (`sdk: dart`, zero deps), portar os testes 1:1 no mesmo ciclo (`test/widgets/`).
- **`example/` com `pubspec.yaml` próprio exige dependências publicadas**: enquanto `kortex_br` não estiver publicado no `pub.dev`, `kortex_widgets/example/` deve manter apenas `lib/main.dart` no workspace sem `pubspec.yaml` próprio.
- **`parseString` (AST não resolvido) em `kortex_lint`**: chamadas como `KortexComputed(() { ... })` sem resolução de tipos são parseadas como `MethodInvocation` em vez de `InstanceCreationExpression`; regras AST devem visitar ambos.

## 2026-11-26 — EPIC13: `LeakTesting`, `sqflite_common_ffi` e fechamento de épico

- **Todo pacote novo nasce com `test/flutter_test_config.dart`**: habilitar `LeakTesting.enable()` desde o primeiro commit em pacotes Flutter do monorepo.
- **Pacote `sqflite` precisa de `sqflite_common_ffi` em `dev_dependencies`**: sem `sqflite_common_ffi`, `flutter test` em desktop/Windows falha com `Couldn't resolve native function 'sqlite3_initialize'`.
- **Fechamento de épico exige paridade completa**: antes de commitar o fechamento, conferir `docs/plan/README.md`, a matriz do épico, todas as seções individuais `- **Status**:` de UC e `CHECKPOINT.md`.

## 2026-11-27 — EPIC12: spikes de decisão como fatia DOC + cascata vermelha do CI

- **Spike de decisão vira fatia `DOC-*`, não UC**: quando a questão é "usar lib X ou implementar" (UC-12.16 `pinput`), a frente reserva claim `DOC-12.16-PINPUT` em `docs/notes/<spike>.md`, trabalha em worktree isolada no cache do sistema e entrega veredito com tabela de critérios (versão consultada + fontes, sem número inventado). Merge-back pelo orquestrador: `git checkout <sha> -- <path>` + commit no `main` (T1: diff vazio) + `worktree remove` sem `--force` + `prune`. Se o veredito for "usar lib", a UC vira doc-only e sai da fila sem TDD.
- **Split de pacote deixa consumidor para trás — conferir `poc/` após mover símbolo**: EPIC11/13 moveu `PhoneBrValidator` para `kortex_br` e o CI quebrou na `poc` (`undefined_identifier`, step `POC (analyze + test)`), não no pacote. Prevenção: após qualquer split/remoção, `grep` pelo símbolo em `poc/` + `flutter analyze` no `poc` antes de declarar verde.
- **CI vermelho em cascata se resolve na ordem do log**: nesta sessão o mesmo `verify` falhou em 3 pontos diferentes em sequência (`Format check` → 2 arquivos whitespace → `POC analyze` → import faltante). Cada fix mínimo, commitado e pushado isoladamente, com acompanhamento do run até o veredito antes do próximo passo.
- **Gate 3 paralelo como oráculo read-only**: revisão de UC finalizada (`3a10013`, `927c5db`) roda sem claim/escrita/commit — prompt com diff + SPEC + proposta, veredito APROVADO/REPROVADO + confiança. Não consome fatia e deixa a UC empurrável já auditada; as duas revisões desta sessão voltaram APROVADO/Alta.

## 2026-11-27 — `DateTimeRange` assert e `LOG_FILE` via `toolArgs`

- **`DateTimeRange` em debug**: o construtor de `DateTimeRange` no Flutter dispara `assert(!start.isAfter(end))`; testes de range inválido (`end < start`) devem usar fake `implements DateTimeRange`.
- **Log de sessão via F5 (`launch.json`)**: `dart.flutterRunLogFile` no `settings.json` não é reconhecido em todas as versões da extensão Dart; usar `"toolArgs": ["--dart-define=LOG_FILE=..."]` no `launch.json` + `FileLogSink` no `main.dart`.

## 2026-12-08 — Integração de incubados, `kortex_l10n` e `dry-run` limpo

- **`kortex_core` exige Dart puro (sem `flutter/foundation.dart`)**: `ErrorBoundary` depende de `flutter/foundation.dart` / camada de widgets, portanto foi movido para `kortex_widgets` para preservar a pureza Dart do `kortex_core`.
- **`packages/kortex_lint/example` precisa de `pubspec.yaml` próprio**: sem `pubspec.yaml` dedicado no diretório `example/`, o analyzer acusa `depend_on_referenced_packages` ao importar o pacote no exemplo.
- **`kortex_l10n` isolado como pacote próprio**: localização separada em pacote dedicado no workspace para evitar acoplamento com `kortex_core` ou `kortex_widgets`.

## 2026-12-08 — UC-14.01 (Fase 0): matriz `go_router` + identidade de `KortexScope` por entrada

- **Matriz validada em runtime (10/10 verdes, `flutter test` no piso `Flutter 3.47.6 / Dart 3.13.5`)**: `go_router: ^18.2.0` (resolvido `18.2.0` + `material_ui 1.13.0` + `cupertino_ui 1.1.8` via `pubspec.lock` do PoC; `16.x`/`17.x` também satisfazem o piso por `pub.dev/api`, mas só o `18.x` foi exercitado). PoC descartável em `C:\Users\Denerson\AppData\Local\Temp\opencode\kortex-router-spike\` (fora do repo; `packages/kortex_router/` não tocado).
- **`pageKey` é hipótese técnica confirmada e NÃO contrato público**: fonte `go_router-18.2.0` — `push`/`pushReplacement` geram `ValueKey` aleatória por entrada (`parser.dart: _getUniqueValueKey`); `replace` **reusa** a key antiga; `go` declarativo usa `ValueKey(path-template)`; shell usa `_ShellRoutePageKey`. Medido: duplicados têm keys distintas, rebuilds reusam a mesma key. Geração aleatória + reuso no `replace` impedem qualquer cache público por key.
- **Unidade de scope = entrada/branch via ciclo de vida do elemento**: `KortexScope` descendente do builder é por-entrada por construção (cada `Page` tem sua subárvore). Push duplicado → 2 instâncias isoladas; `pop` descarta só o topo; `pushReplacement`/`go` descartam a antiga; deep-link (`initialLocation`) cria exatamente 1; `push<T>` completa com o valor do `pop` e descarta o scope.
- **Anti-pattern provado — providers inline no builder**: o delegate re-executa builders a cada rebuild (ex.: tick de `refreshListenable`) com as mesmas keys; lista inline nova em `didUpdateWidget` (comparação por identidade) = dispose + recreate a cada tick (medido: `created 2`, `disposed [1]`). MVP (`KortexRoute`) deve segurar providers estáveis por entrada (holder `StatefulWidget`, padrão do fix `ClientsScope`).
- **Builders re-executam, elementos preservam**: re-execução com mesma key não recria nada quando providers são estáveis (rebuild do pai + tick: `created [1]`, `disposed []`). Conclusão: corpo do builder deve ser puro (só montar widgets); instanciação fica em `State.initState`/`KortexProvider.create`.
- **`StatefulShellRoute.indexedStack`: branches isolados e preservados** — A/B criados 1 vez cada, alternâncias sem recreate e sem dispose.
- **Guard tri-state + `toListenable()` como `refreshListenable`**: `loading` nunca desvia para `/login`; mudança de sinal re-avalia redirect de forma idempotente; mesma localização retorna `null` sem loop. Ownership (C-01/C-02): `router.dispose()` NÃO descarta o bridge emprestado (provado: `addListener` pós-dispose não lança `StateError`); dispose do dono é idempotente.
- **Higiene de teste de router (padrão p/ UC-14.04)**: a árvore persiste entre testes do mesmo arquivo — cada teste deve terminar com unmount (`pumpWidget(SizedBox)`) + `router.dispose()`; `expect` que falha antes da limpeza vaza o `dispose` no teste seguinte (fantasma `disposed [2]` medido e explicado).
- **Limite do spike**: kill+restore integral não exercitado (só deep-link por match); o codec (`match.dart: RouteMatchListCodec`) preserva `pageKey`s, o que é compatível com scope por entrada — fiação de `restorationScopeId` fica para UC-14.04.
- **Divergências de contexto (nada committado, nada alterado por este spike)**: `docs/product/PROPOSTA_KORTEX_ROUTER.md` EXISTE (usada como fonte C-01..C-07); `packages/kortex_router/` já escafoldado em paralelo (lido só o `pubspec.yaml`: já fixa `go_router: ^18.2.0`, alinhado ao achado); `packages/kortex_lint/example/pubspec.lock` modificado pré-existente; toolchain local leu `3.50.0` numa sessão e `3.47.6` noutra — validação final atômica no piso `3.47.6`/`3.13.5`.

## 2026-12-09 — EPIC14 implementado (kortex_router 0.1.0)

- **Escopo**: KortexRouter/KortexRoute/KortexShellRoute/IKortexGuard/KortexRouteContext/extensions + telemetria opt-in allowlist; pageKey interno (nunca contrato público).
- **Evidência**: lutter analyze packages/kortex_router limpo; lutter test 8/8 verdes; dart pub publish --dry-run 0 warnings; kortex segue zero deps externas.
- **Gotchas aplicados**: providers estáveis por entrada (sem lista inline no builder); unmount (pumpWidget(SizedBox)) + dispose() em todo widget-test; xample/ usa kortex hosted (nunca path: misturado com hosted).

## 2026-12-09 — Revisão EPIC14 aplicada (P1+P2 do parecer em docs/notes/epic-14-kortex-router-review.md)

- **Branch scope no limite real**: ShellRoute aninhada por StatefulShellBranch com KortexScope(branch.providers); página do shell persiste entre rotas da branch (identidade provada) e é descartada ao sair do shell. Rotas voltaram a levar só providers próprios.
- **Guards locais no pipeline**: GoRoute.redirect (global roda primeiro no top-level, depois pai->filho; edirectLimit/loop/erros nativos do go_router, falhas viram GoException -> rrorBuilder). Removido ddPostFrameCallback+SizedBox.shrink do builder.
- **Leak gate real**: 	est/flutter_test_config.dart com leak_tracker_flutter_testing (padrão kortex_rest) + 	est/support/disposable_lifecycle.dart com 	rack()/	earDown para probes IKortexDisposable (padrão kortex_state); 17/17 verdes com o gate ligado.
- **Telemetria com semântica provada**: observer coalesce por microtask (batch com remoção = 1 evento go); pushReplacement do go_router é substituição declarativa e aparece como go, não didReplace — eplace documentado só para Navigator imperativo. Branch switch não gera evento de navigator: _BranchReporter no shell builder emite ranch.
- **Higiene mantida**: 	rack() em todo probe/router/signal + dispose no corpo do teste e ddTearDown de backup; xample/ usa kortex hosted.
- **Ponteiro transversal**: núcleos agnósticos desta sessão (semântica de observer declarativo do go_router, ordem do pipeline de redirect, xample/ fora do workspace) promovidos a ~/.agents/rules/topics/flutter.md; aqui fica só o registro das decisões do Kortex.

## 2026-12-11 — EPIC19: observers, falhas em Computed e reentrância no Selector

- Snapshot da coleção de observers antes da emissão impede modificação concorrente quando um observer é removido durante o dispatch; o teste de regressão também preserva o fan-out.
- `Set` torna a inscrição por dependência idempotente; teste de leituras repetidas verifica que o fan-out não duplica.
- Reader retido não deve materializar dependências depois do descarte do `KortexScope`; ciclos entre providers irmãos devem continuar falhando com `StateError` descritivo.
- Cleanup do `KortexEffect` deve remover subscriptions em `finally`, mesmo se o callback de cleanup lançar.
- Falha em `KortexComputed` não pode deixar cache ou dependências parciais válidas: propagar a exceção, invalidar dependentes e permitir retry.
- Se o builder do `KortexSelector` altera uma dependência lida no próprio build, reconciliar a seleção depois do frame evita manter UI obsoleta. `KortexStore` não existe em `kortex_state`; não inventar um tipo para satisfazer uma referência ausente.

## 2026-12-11 — EPIC17 (Integridade de Dados, 17.01-17.04)

- **Offset pagination corrige truncamento, mas não drift**: etchUpdatedSince paginado por ange() + avanço pelo tamanho real da página elimina perda por cap do servidor (D-10). Mas paginação por offset NÃO é snapshot: mutação/remoção durante o pull desloca linhas e pode pular registro (fica antes do cursor salvo). Mitigação imediata = upsert idempotente + resync completo; garantia real = keyset pagination por (updated_at,id) (UC-17.05).
- **Firestore SDK — isEqualTo: null é no-op**: a condição nem é adicionada; filtro de nulo exige isNull: true. FieldPath.documentId para filtrar por id de documento.
- **package:http timeout não cancela request**: interrompe só a espera do chamador; não há abort handle. Documentar como "interrompe a espera" e mapear para TimeoutFailure (não "aborted").
- **Falha tipada não se rewrapa**: no datasource, Failure(String) do adapter deve virar IFailure preservando mensagem/causa (não 	hrow Exception → rewrap genérico). guard preserva IFailure e converte exceção bruta em UnexpectedFailure com erro+stack; FirebaseException → InfrastructureFailure com causa.


### 2026-12-11 — EPIC18: Contratos & Semântica de Domínio (`ResultGuard`, `IAuthPort`, `ISyncCursorStore`, `WriteResult`)
- **Decisão de contrato (`ResultGuard` + `FailureCause`)**: `ResultGuard.run`/`runSync` no `kortex_core` centraliza captura de `(error, stackTrace)` sem depender de pacotes externos. Mappers de borda (`SupabaseFailureMapper`, `FirebaseFailureMapper`) encapsulam `(error, stackTrace)` em `FailureCause` dentro de `details`, permitindo acesso via `failure.originalError` e `failure.stackTrace`.
- **Breaking controlado (`String` → `IFailure`)**: Todos os adapters e syncs de `kortex_supabase` e `kortex_firebase` migraram de `IResult<_, String>` para `IResult<_, IFailure>`. `SupabaseBootstrap.initialize` e `FirebaseBootstrap.initialize` passaram a retornar `Future<IResult<bool, IFailure>>`.
- **Mapeamento semântico de códigos**:
  - PostgREST/PG: `23505`/`23503`/`40001`/`40P01` → `ConflictFailure`; `23502`/`23514`/`22P02`/`PGRST100` → `ValidationFailure`; `42501`/`PGRST301` → `UnauthorizedFailure`; `PGRST116` → `NotFoundFailure`; `57014` → `TimeoutFailure`; demais → `InfrastructureFailure`.
  - Firestore/FirebaseAuth: `permission-denied`/`unauthenticated`/`wrong-password`/`invalid-credential` → `UnauthorizedFailure`; `not-found` → `NotFoundFailure`; `already-exists`/`aborted`/`failed-precondition`/`email-already-in-use` → `ConflictFailure`; `invalid-argument`/`out-of-range`/`weak-password`/`invalid-email` → `ValidationFailure`; `deadline-exceeded` → `TimeoutFailure`; demais → `InfrastructureFailure`.
- **Follow-up**: Mapper `SQLITE_CONSTRAINT` em `kortex_sqlite` e ajustes de `kortex_rest` ficaram fora do escopo desta rodada (PO autorizou focar em `core`, `supabase` e `firebase`).

### 2026-12-12 — UC-15.06: resolução do exemplo do kortex_router
- **Sintoma**: `flutter pub get` na raiz falhava porque `kortex_router/example` pedia `kortex ^0.2.6`, enquanto `packages/kortex_router/pubspec.yaml` depende de `kortex ^0.3.0`.
- **Causa**: constraints diretas incompatíveis para a mesma dependência durante a resolução do workspace.
- **Correção**: alinhar a constraint do exemplo para `^0.3.0` e regenerar seu lockfile com o Flutter SDK Puro `v3-47-6` fixado no monorepo.
- **Evidência**: com Flutter Puro `v3-47-6`, `flutter pub get` no exemplo resolveu `kortex 0.3.0` e `kortex_router 0.1.1`; `flutter pub get` na raiz terminou com `Got dependencies!` e resolveu o exemplo no workspace.
# Aprendizado do CLI interativo

- Quando um comando CLI passa a solicitar entrada, injete um leitor no entrypoint para manter testes determinísticos e preservar o caminho de argumentos explícitos sem prompts.
