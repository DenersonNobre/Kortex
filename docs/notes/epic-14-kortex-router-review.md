# Avaliação do pacote `kortex_router` — EPIC-14

**Data:** 2026-12-08  
**Escopo:** revisão do pacote implementado contra os critérios da [EPIC-14](../plan/epics/epic-14-kortex-router.md), incluindo código, testes e artefatos públicos.  
**Veredito:** [INFERÊNCIA | Alta] boa base e gates de pacote verdes, mas há lacunas de lifecycle, guards e evidência de memory leaks. Eu não consideraria a EPIC plenamente aceita antes de resolver os itens P1 abaixo.

## Evidência de execução

- [FATO | Alta] `puro flutter analyze` em `packages/kortex_router`: `No issues found!`.
- [FATO | Alta] `puro flutter test` em `packages/kortex_router`: 8/8 testes passaram.
- [FATO | Alta] `puro dart pub publish --dry-run` em `packages/kortex_router`: 0 warnings.
- [FATO | Alta] As verificações foram do pacote; não executei a análise completa do monorepo nesta avaliação.

## Pontos fortes

- [FATO | Alta] `kortex_router` mantém `go_router` isolado do pacote `kortex` e implementa a integração como pacote opcional.
- [FATO | Alta] A posse dos bridges criados via `refreshSignals` é separada dos `Listenable`s emprestados; o router não deve descartar as fontes externas.
- [FATO | Alta] A telemetria exige sink explícito e o evento expõe somente `routeTemplate` e `transitionType`.
- [FATO | Alta] README, exemplo e API pública estão em inglês e o `dry-run` aceitou o pacote sem warnings.

## Achados

### P1 — Scope de branch não é compartilhado no limite da branch

**[FATO | Alta]** `_mapShell` passa `branch.providers` para `_mapRoute`; `_mapRoute` combina esses providers com os da rota e cria `KortexScope` dentro do builder de cada rota. O shell em si envolve `navigationShell` somente com `shell.providers`.

**[INFERÊNCIA | Alta]** Providers definidos na branch podem ser materializados em scopes de rotas distintas e recriados ao navegar entre rotas da mesma branch, em vez de persistirem enquanto a branch estiver viva, como pede a EPIC.

**Evidência:** [`kortex_router.dart`](../../packages/kortex_router/lib/src/kortex_router.dart), especialmente `_mapRoute` e `_mapShell`; [critério de scope por branch](../plan/epics/epic-14-kortex-router.md).

**Solução:** montar um scope no limite de cada branch e manter scopes de rota separados para dependências exclusivas da rota. Testar identidade e descarte ao trocar entre duas rotas da mesma branch, alternar branches e sair do shell.

### P1 — Guards locais usam navegação post-frame fora do pipeline de redirect

**[FATO | Alta]** Guards globais são avaliados em `_redirect`, mas `KortexRoute.guards` são avaliados no builder. Se retornarem destino, o builder agenda `context.go()` em `addPostFrameCallback` e retorna `SizedBox.shrink()`.

**[INFERÊNCIA | Alta]** Essa rota pode renderizar vazia por um frame; redirects locais também ficam fora da aplicação uniforme de `redirectLimit` e do tratamento de falhas do callback global. Uma cadeia cíclica local pode repetir navegações por frame.

**Evidência:** [`kortex_router.dart`](../../packages/kortex_router/lib/src/kortex_router.dart), `_redirect` e `_mapRoute`; [requisitos de guard e `redirectLimit`](../plan/epics/epic-14-kortex-router.md).

**Solução:** integrar guards locais ao mecanismo de redirect do `GoRouter`, preservando a ordem, o curto-circuito, a regra de mesma localização e o limite de redirects. Cobrir guards globais e locais por testes de widget.

### P1 — O gate de memory leaks não está ativo

**[FATO | Alta]** `packages/kortex_router/test/flutter_test_config.dart` não existe. O `pubspec.yaml` declara `leak_tracker` e `leak_tracker_testing`, mas não declara `leak_tracker_flutter_testing`; os testes não habilitam o rastreamento Flutter.

**[FATO | Alta]** Portanto, os 8 testes verdes comprovam os asserts executados, mas não comprovam o requisito de “sem memory leaks” marcado como concluído na épica.

**Evidência:** [`pubspec.yaml`](../../packages/kortex_router/pubspec.yaml), diretório `test/` e [DoD da EPIC-14](../plan/epics/epic-14-kortex-router.md).

**Solução:** configurar `leak_tracker_flutter_testing` conforme o padrão dos pacotes Flutter do workspace e validar descarte de router, bridges, scopes de rota e scopes de branch.

### P2 — Testes não provam alguns critérios de aceite

- **[FATO | Alta]** O teste “push completes with result” não captura o `Future` de `kortexPush<int>` nem compara seu resultado a `42`; consulta `routerDelegate.currentConfiguration`, que não é o resultado do push. Ver [`kortex_router_test.dart`](../../packages/kortex_router/test/kortex_router_test.dart).
- **[FATO | Alta]** “shell branches keep isolated scopes” navega entre duas telas, mas não lê os providers nem verifica identidade, isolamento ou descarte dos controllers.
- **[FATO | Alta]** Não encontrei testes para push duplicado, replace ou restore, apesar da matriz de identidade da fase 0 da [EPIC-14](../plan/epics/epic-14-kortex-router.md).

**Solução:** capturar e aguardar o `Future` de `push`, esperar o resultado `42`, e usar controllers rastreáveis para provar criação, identidade e descarte nos cenários de entrada, replace, restore, rebuild e troca de branch.

### P2 — Eventos `go` e `branch` não têm emissão demonstrada

**[FATO | Alta]** O enum contém `go` e `branch`, mas `_KortexTraceObserver` implementa `didPush`, `didPop` e `didReplace`. O teste de telemetria não navega dentro de uma branch e não verifica o `transitionType` nem o template esperado.

**[INFERÊNCIA | Média]** A instrumentação pode não distinguir uma operação `go` de um push/pop e pode não observar transições em navigators internos de `StatefulShellRoute`.

**Evidência:** [`kortex_router.dart`](../../packages/kortex_router/lib/src/kortex_router.dart), [`kortex_trace_event.dart`](../../packages/kortex_router/lib/src/kortex_trace_event.dart), [aceite de telemetria em branch](../plan/epics/epic-14-kortex-router.md).

**Solução:** definir a semântica de cada `transitionType`, instrumentar os navigators relevantes e testar explicitamente uma transição `go` e uma navegação entre branches com sink configurado.

### P2 — Router sem rotas principais pode falhar com `RangeError`

**[FATO | Alta]** Sem `initialLocation`, o construtor usa `routes.first.path`. A API também aceita `shells`, mas não valida que `routes` contenha ao menos uma rota; configuração só com shells falha ao ler `first`.

**Solução:** ou suportar shell-only derivando a localização inicial da primeira branch, ou rejeitar a configuração vazia com `ArgumentError` descritivo.

## Consistência da governança

- **[FATO | Alta]** A EPIC e a matriz de casos de uso marcam EPIC14/UC-14.01…UC-14.06 como concluídos, enquanto as seções individuais dos UCs ainda mostram `Status: Pendente`. Atualizar para uma única fonte coerente.
- **[FATO | Alta]** `CHECKPOINT.md` diz “verificado em 2026-12-09”, data posterior à data desta avaliação (2026-12-08). Confirmar se o registro foi antecipado por engano ou corrigir a data.

## Conclusão

**[INFERÊNCIA | Alta]** A superfície pública, a documentação e os comandos de pacote estão em bom estado. Os bloqueios restantes estão no comportamento de lifecycle dos providers por branch, na consistência dos guards locais e na ausência do leak gate que a épica declara concluído. Recomendo fechar primeiro os três itens P1, depois completar os testes de aceite e atualizar os registros de governança.

## Parecer adicional da revisão atual

- **[FATO | Alta]** Os critérios da EPIC não são todos cobertos por evidência executável. O pacote possui testes verdes, mas o estado vermelho sobre `leak_tracker_flutter_testing`, a ausência de asserts sobre identidade/descartes de branch e o teste falso de push impedem classificar a FATIA como `Concluída` apenas pelos 8 testes verdes.
- **[FATO | Alta]** A implementação separa corretamente a propriedade dos bridges: os bridges gerados por `refreshSignals` entram no dispose bag, enquanto `refreshListenable` é apenas emprestado.
- **[INFERÊNCIA | Alta]** Os maiores riscos funcionais são os guards locais executados no builder e os providers de branch materializados dentro de cada rota. Ambos devem ser corrigidos antes de considerar o router pronto para uso em produção.
- **[INFERÊNCIA | Alta]** Os achados P1 têm precedência sobre documentação e release: sem lifecycle e redirect consistentes, mais testes ou ajustes cosméticos não resolveriam as lacunas centrais.
- **[FATO | Alta]** Há inconsistência documental: a EPIC e a matriz marcam UC-14.01..UC-14.06 como concluídos, mas os UCs individuais continuam com `Status: Pendente`.
- **[INFERÊNCIA | Alta]** Minha conclusão é não aceita integralmente neste momento. O pacote pode ser considerado uma base publicável apenas depois de fechar P1, ativar o gate real de memory leaks e ampliar os testes de aceite P2.

## Achados da revisão independente final

### P1 confirmado — Providers de branch não estão delimitados pela branch

**[FATO | Alta]** `branch.providers` é transmitido para `_mapRoute` como `inheritedProviders`, mas o scope é criado dentro do `builder` de cada rota. Dessa forma, uma rota pai e suas rotas filhas podem materializar instâncias independentes dos mesmos providers. O teste atual não lê o provider nem compara identidade ou descarte.

**Correção esperada:** criar o scope da branch no limite da branch e manter scopes separados apenas para providers exclusivos das entradas internas.

### P2 confirmado — Exceções de guards locais não usam o erro do router

**[FATO | Alta]** Guards locais são chamados diretamente no `builder` e não passam pelo callback `redirect` do `GoRouter`. Uma exceção lançada por `guard.redirect(...)` pode escapar da construção do widget em vez de chegar ao `errorBuilder`.

**Correção esperada:** validar guards locais no pipeline de redirect ou traduzir exceções para o mesmo canal de erro definido pelo router.

### P2 confirmado — Telemetria não representa corretamente `go` e `branch`

**[FATO | Alta]** `KortexRouteTransitionType.go` e `.branch` existem no enum, mas o observer implementado produz somente `push`, `pop` e `replace`. Uma navegação `.go()` pode aparecer como `push`, e uma troca de branch pode não produzir evento próprio.

**Correção esperada:** definir a semântica dos tipos de transição e cobrir explicitamente operações `go` e alternância de branch.

### P2 confirmado — Dois testes afirmam contratos que não verificam

**[FATO | Alta]** O teste de curto-circuito chama diretamente o primeiro guard, sem executar a cadeia do router. O teste de push atribui `routerDelegate.currentConfiguration` a `future` e não aguarda o `Future` produzido por `kortexPush<int>` nem valida o resultado `42`.

**Correção esperada:** exercitar a navegação completa e capturar o futuro tipado de push/pop.

## Verificação pós-correção (2026-12-08)

- **[FATO | Alta]** `flutter test`: 17/17 testes passaram no pacote `kortex_router`.
- **[FATO | Alta]** `flutter analyze`: `No issues found!`.
- **[FATO | Alta]** `dart pub publish --dry-run`: exit 0 com 0 warnings.
- **[FATO | Alta]** Os 3 P1 anteriores foram corrigidos: scope de branch no limite da branch, guards locais no pipeline `redirect` e gate de leak tracking ativo.
- **[FATO | Alta]** Os testes corrigidos cobrem push tipado com resultado `42`, push duplicado, replace, rebuild, identidade de branch, guards locais, erros, telemetria `go`/`branch` e shell-only.
- **[P2 | Alta]** A restauração integral por estado do navegador ainda não possui teste executável na suíte atual.
- **[P2 | Alta]** `CHECKPOINT.md` deve registrar 17/17 testes, e não a contagem anterior de 8/8.

### Parecer pós-correção

**[INFERÊNCIA | Alta]** A correção é aceitável para os bloqueios P1. Não há P0 ou P1 restante confirmado. Antes de declarar a EPIC plenamente concluída, resta adicionar o cenário de restore integral exigido pela UC-14.01 e corrigir os registros de contagem no checkpoint.


## Parecer do Orquestrador (2026-12-08)

- **[FATO | Alta]** Concordo integralmente com os achados **P1** e **P2** registrados acima.
- **[FATO | Alta]** Embora `flutter analyze`, `flutter test` (`8/8`) e `dart pub publish --dry-run` (`0 warnings`) estejam verdes, a EPIC-14 **não deve ser dada como concluída nem publicada** antes de fechar os 3 itens **P1**:
  1. Mover o `KortexScope` da branch para o limite real da branch (evitando recriação por rota filha).
  2. Integrar `KortexRoute.guards` ao pipeline `redirect` do `GoRouter` (eliminando `addPostFrameCallback` + `SizedBox.shrink()` no `builder`).
  3. Ativar `leak_tracker_flutter_testing` via `test/flutter_test_config.dart` e `dev_dependencies`.
- **[INFERÊNCIA | Alta]** Ordem recomendada de execução: fechar os 3 **P1** primeiro, corrigir os testes **P2** (resultado tipado de `kortexPush<int>`, curto-circuito real no router, identidade/descarte de branch, `go`/`branch` na telemetria e guard de `routes` vazio), e só então alinhar os status de `epic-14-kortex-router.md` e `CHECKPOINT.md` para publicação.

## Verificação pós-correções — 2026-12-08

### Mudanças confirmadas no código

**[FATO | Alta]** O commit `dead51b` está em `origin/main` e implementa as correções centrais deste parecer:

- Scope de branch criado no limite do `ShellRoute`; providers exclusivos da rota ficam no scope da rota.
- Guards locais movidos para `GoRoute.redirect`, usando o pipeline e o limite de redirects do `go_router`.
- Adicionados `leak_tracker_flutter_testing` e `test/flutter_test_config.dart`, com gate adicional para probes `IKortexDisposable`.
- Testes ampliados para resultado de `push`, push duplicado, replace, deep link, guard local, ciclos, erro, persistência de scope por branch e telemetria de `go`/branch.
- Estados individuais dos UCs da EPIC-14 atualizados para `Concluído`.

**[INFERÊNCIA | Alta]** A inspeção estática indica que os achados P1 de implementação do parecer anterior foram endereçados. Os novos testes cobrem diretamente os cenários de scope e guard que faltavam.

### Verificações executadas nesta sessão

- **Pré-flight:** [FATO | Alta] `tools/bin/preflight` não existe neste checkout.
- **Análise:** [FATO | Alta] `puro flutter analyze` resolveu dependências e chegou a `Analyzing kortex_router...`, mas ficou sem saída por vários minutos enquanto havia outros processos Flutter/Dart ativos; interrompi apenas o comando iniciado nesta sessão. Resultado inconclusivo, não verde.
- **Testes:** [FATO | Alta] não iniciei outra suíte enquanto havia processo `flutter test`/`flutter_tester` ativo num checkout temporário `kortex-router-spike`. O `LEARNINGS.md` declara 17/17, mas não consegui confirmar esse resultado diretamente nesta sessão.
- **Publicação:** `dart pub publish --dry-run` não foi repetido após a adição de `leak_tracker_flutter_testing`; a evidência anterior de 0 warnings é anterior a essa alteração.

### Bloqueio documental no commit

**[FATO | Alta]** A varredura de bytes encontrou caracteres de controle em `LEARNINGS.md` nas linhas 271 e 276–280, incluindo ESC, BEL e backspace; também encontrou CR órfão nas linhas 276 e 278. `git show --check dead51b` sinalizou whitespace nesses acréscimos. O commit local seguinte `0cd9feb` acrescenta outra linha com caractere de controle na linha 280.

**Impacto:** trechos de caminhos e identificadores no diário ficam corrompidos (`example`, `redirectLimit`, `errorBuilder`, `addPostFrameCallback`, entre outros) e o gate de whitespace falha. Corrigir bytes e quebras de linha antes de considerar a documentação íntegra.

**[FATO | Alta]** `0cd9feb` é o `HEAD` local, enquanto `origin/main` permanece em `dead51b`; não fiz push.

### Veredito atualizado

**[INFERÊNCIA | Alta]** As correções de código parecem alinhadas com o parecer e os testes agora cobrem os cenários anteriores. Ainda não certifico o pacote como verde: falta obter resultado direto de analyze/test/dry-run neste checkout e corrigir a corrupção de `LEARNINGS.md`. A data `2026-12-09` usada nos registros continua posterior à data desta verificação (`2026-12-08`).
