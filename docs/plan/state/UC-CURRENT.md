# UC-CURRENT — Estado da Fatia Corrente

- **Estado `EPIC18`**: `UC-18.01`..`UC-18.05` concluídos localmente em 2026-12-11 (`57daf3c`, `41b2bd2`, `cc62170`, `b0762fb`, `a75f5f6`); **sem push**.
- **Estado `EPIC19`**: seis UCs da ordem do PO concluídos como evidência parcial; matriz canônica `UC-19.01`..`UC-19.07` concluídas localmente; **sem push**.
- **Commits da ordem do PO (IDs reaproveitados; evidência parcial)**:
  - `UC-19.01` `9d80b55` — regressão de observers durante dispose.
  - `UC-19.02` `3102150` — fan-out com dependência idempotente.
  - `UC-19.03` `4ba3e67` — erro explícito ao ler scope descartado.
  - `UC-19.04` `8fa0402` — unsubscribe do Effect garantido por `finally`.
  - `UC-19.05` `3644636` — propagação de erro em Computed + RN-08.
  - `UC-19.06` `923808f` — reconciliação reentrante do Selector.
- **Gate `kortex_state` após UC-19.04**: Puro `v3-47-6`; `flutter analyze` sem issues; `flutter test` 133/133; `dart format --output=none lib test` — 46 arquivos, 0 alterados.
- **Evidência UC-19.04**: RED reproduziu detach (1/1000 remoções esperadas, 0 observadas), 3 execuções no diamante/dedupe e autoescrita terminando em 1; GREEN cobre push-pull, fila FIFO, diamantes fora/em batch, desinscrição lazy, 1000 computeds e autoescrita até 3. Follow-up: RED criou 1 timer quando o Effect era descartado ainda na fila; guard em `_schedule()` e teste com `ZoneSpecification` verificam 0 timers, suíte focada 34/34 verde. `KortexComputed.equals` retém a substituição do cache, mas não suprime invalidação (decisão documentada na SPEC). Sem push.
- **Evidência UC-19.06 canônico**: RED em `kortex_page_test.dart` mostra `IKortexPage` e `KortexWidget` mantendo `first` após substituir controller/resource sob a árvore montada; GREEN após a resolução usar `watchKortex`, com ambas exibindo `second` e sem `StateError`. O contrato de `readKortex`/`watchKortex`/`Key` está documentado na API. Gates Puro `v3-47-6`: analyze sem issues, suíte 138/138 e format sem alterações.
- **Bloqueio de fechamento**: UC canônico `UC-19.08` e itens restantes do DoD pendentes. O mapa por UC e critério está em `epic-19-nucleo-reativo-robusto.md`.
- **Evidência UC-19.07 canônico**: RED em cinco arquivos focados reproduziu 9 falhas para readonly sem view/cast de volta, APIs de lista ausentes, `Loading`/`KortexExecution` ausentes e getter do widget limitado a assert. GREEN: 41/41 focados; views readonly distintas e não-castáveis; mutações de intervalo/ordem com batch e igualdade estrutural; comando com Loading/Data/Error e fan-out sem mudar `Future<TResult?>`; `StateError` explícito pré-build. Decisão: `KortexExecution<TResult>` é alias de `IKortexAsyncState<TResult>` e `execution` expõe seu sinal tipado, mantendo `state` compatível. Gate Puro `v3-47-6`: analyze sem issues, 140/140 testes, format 46 arquivos/0 alterações. POC e `LEARNINGS.md` concorrente preservados. Sem push.
- **Evidência UC-19.05**: RED reproduziu `KortexListener` inativo após trocar `watch` (0 chamadas; esperada `[11]`); GREEN adiciona re-coleta em `didUpdateWidget`. Testes também cobrem troca de `selector` e `equals` (já suportadas pelo `KortexSelector`). Gates Puro `v3-47-6`: analyze sem issues, suíte 136/136 e format com 46 arquivos / 0 alterações. Sem push.
- **Bloqueio de fechamento**: UC canônico `UC-19.08` e itens restantes do DoD pendentes. O mapa por UC e critério está em `epic-19-nucleo-reativo-robusto.md`.
- **Ao retomar**: ler `CHECKPOINT.md` → este arquivo → mapa da epic; iniciar `UC-19.08` com claim próprio.
- **Push**: proibido sem pedido explícito do PO; a ordem atual exige push único só após fechamento com gate verde.
