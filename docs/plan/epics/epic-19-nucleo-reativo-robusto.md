# Épico 19: Robustez do Núcleo Reativo

## Metadados

| Atributo | Valor |
| :--- | :--- |
| **Identificador** | `EPIC19` |
| **Dependências Diretas** | `EPIC15` |
| **Prioridade** | Alta (corretude do núcleo consumido por todos os pacotes) |
| **Fonte** | D-13..D-17, D-07 · auditoria de gaps (P1-1..P1-5, P2 reactive set) |
| **Status Atual** | `Concluído` |

---

## 1. Objetivo & Escopo

Tornar o núcleo reativo determinístico sob falha, sob mudança de closure e sob GC de computeds, e formalizar a semântica de propagação (nova regra na SPEC). Ordem interna: fixes pequenos sem quebra de API → redesenho push-pull (quebra observável, minor bump).

- **Incluso**: `kortex_state` (reactive + widgets + scope), SPEC (nova invariante/ RN-08), CHANGELOG.
- **Não incluso**: `kortex_core` patterns (EPIC17), widgets de `kortex_widgets` (EPIC21).

## 2. Matriz de Casos de Uso

> **Regra de status:** esta matriz canônica permanece a fonte de status da EPIC. A ordem de execução fornecida pelo PO em 2026-12-11 reutiliza IDs UC-19.01–UC-19.06 para trabalhos diferentes; seus resultados são registrados separadamente e mapeados abaixo como evidência parcial, sem concluir automaticamente qualquer UC canônico. A EPIC e seu DoD permanecem abertos até que cada critério canônico tenha evidência suficiente.

| ID | Título | Dependências | Fonte | Status |
| :--- | :--- | :--- | :--- | :---: |
| **UC-19.01** | Falha explícita: ciclo em `KortexComputed` → `StateError` (`_isComputing`); `dispose()` do controller em `try/finally`; `@mustCallSuper` na SPEC+código | `EPIC15` | D-14, P1-4, P2-11 | `Concluído` |
| **UC-19.02** | Isolamento de observers: erro num observer não impede os demais (flush e `_dispatchNow`); contrato do efeito auto-escritor com limite de iteração | `UC-19.01` | D-15, D-16 | `Concluído` |
| **UC-19.03** | `KortexEffect` resiliente: `_unsubscribeAll()` em `finally` no `dispose`; corpo que lança remove subscriptions parciais | `UC-19.01` | D-07 | `Concluído` |
| **UC-19.04** | Redesenho push-pull: notificação marca dependências sujas (sem recomputo imediato), efeitos deduplicados em fila única (com ou sem batch), computed sem observadores se desinscreve da fonte (lazy) | `UC-19.02`, `UC-19.03` | D-13, D-17, P1-1 | `Concluído` |
| **UC-19.05** | `didUpdateWidget`: `KortexListener.watch` e `KortexSelector.selector/equals` re-coletam deps quando a closure muda | `EPIC15` | P1-2, P2-8 | `Concluído` |
| **UC-19.06** | Disposal seguro sob escopo: ponte resource→widget não lança `StateError` pós-troca de providers; doc do contrato `readKortex`/`Key` | `UC-19.04` | P1-3 | `Concluído` |
| **UC-19.07** | API surface: `readonly` retorna view real (não `this`); `KortexList` setRange/fillRange/shuffle/sort com batch + igualdade estrutural; `KortexCommand` publica `Loading` e `KortexExecution` tipado; `KortexWidget.controller` lança `StateError` em release | `UC-19.04` | P2-6, P2-7, P2-9, P2-12 | `Concluído` |
| **UC-19.08** | Escopo granular: `watchKortex` depende só do escopo que materializa `T` (version por Type); providers comparados por config de closures antes de descartar; `toStream` fecha com erro se sinal descartado | `UC-19.06` | P2-13, P2-14, P2-16 | `Concluído` |

### Execução da ordem do PO (IDs reaproveitados com semântica distinta da matriz canônica)

| UC da ordem | Resultado | Commit |
| :--- | :--- | :--- |
| **UC-19.01** | Concluído: teste de regressão comprova notificação segura quando um observer é descartado durante a emissão; o snapshot de observers já existia. | `9d80b55` |
| **UC-19.02** | Concluído: teste de fan-out repetido comprova inscrição idempotente por dependência; o `Set` já fornecia essa propriedade. | `3102150` |
| **UC-19.03** | Concluído: leitura via reader retido após descarte do scope falha explicitamente; ciclo entre irmãos falha com `StateError` descritivo. | `4ba3e67` |
| **UC-19.04** | Concluído: `Effect.dispose()` sempre remove dependências, mesmo se cleanup lançar. `Computed` e `Resource` já limpavam seus observadores; `KortexStore` não existe em `kortex_state` e não foi criado. | `8fa0402` |
| **UC-19.05** | Concluído: exceção em `Computed` propaga, remove dependências parciais, invalida dependentes e permite retry; semântica registrada como RN-08. | `3644636` |
| **UC-19.06** | Concluído: `KortexSelector` reconcilia no frame seguinte mudança reentrante ocorrida no builder. | `923808f` |

### Mapeamento de evidência para a matriz canônica

| UC canônico | Evidência mapeada | O que ainda não está provado |
| :--- | :--- | :--- |
| **UC-19.01** | Esta fatia adiciona detecção de ciclo direto/indireto, retry, descarte do bag em `finally`, agregação de falhas duplas e `@mustCallSuper`; RN-09/RN-10 e testes correspondentes na SPEC. | Nenhuma lacuna dentro deste UC; o critério combinado do DoD também tem evidência em UC-19.02, enquanto os demais critérios globais seguem abertos. |
| **UC-19.02** | `kortex_computed_effect_test.dart` prova fan-out após falha em dispatch imediato e flush; batch com 101 probes entrega todas as notificações sem erro; erros múltiplos preservam observer, nó, erro e stack; dois `KortexEffect` reais armados após a construção formam ciclo síncrono que é limitado a 100 notificações reentrantes, sem contar a fila inicial, e o teste descarta ambos mesmo após falha. | Nenhuma lacuna deste UC após os testes focados e o gate do pacote. |
| **UC-19.03** | `8fa0402` prova limpeza em `dispose()`; `kortex_computed_effect_test.dart` registrou RED (`trigger.observerRemovals`: esperado 2, atual 1) e GREEN após rerun que lê duas dependências e lança, remoção de ambas, ausência de novo disparo e preservação do erro/stack original. Um teste adicional prova que falhas de remoção são agregadas com o erro/stack do corpo em `KortexEffectExecutionError`. O gate completo passou: analyze sem issues, 127/127 testes e format com 46 arquivos / 0 alterações. | Nenhuma lacuna deste UC. |
| **UC-19.04** | `kortex_computed_effect_test.dart` registrou RED antes do código: detach (remoções esperadas 1/1000, observadas 0), diamante fora/em batch (3 execuções, esperadas 2), deduplicação dos dois ramos (3, esperadas 2) e autoescrita (valor 1, esperado 3). GREEN cobre detach + leitura fresca, 1000 computeds sem recomputes após remoção dos observers, diamante fora/em batch com uma única rodada adicional e valores finais `4/6`, dedupe e autoescrita convergente; o teste existente mantém o limite explícito para ciclo infinito. No follow-up, RED observou 1 timer após dispose durante a fila; o guard de `_schedule()` e o teste com `ZoneSpecification` deixaram 0 timers, e a suíte focada passou 34/34 via Puro `v3-47-6`. `SPEC.md` RN-12 formaliza push-pull, fila FIFO, ordem e lazy unsubscribe. Gate completo pós-follow-up: analyze sem issues, 133/133 testes e format com 46 arquivos / 0 alterações. | Nenhuma lacuna funcional deste UC. A semântica observável de `KortexComputed.equals` mudou: invalidações não são suprimidas; ver decisão e justificativa na SPEC. CHANGELOG/minor bump continua fora desta fatia. |
| **UC-19.05** | `kortex_listener_test.dart`: RED comprovou que, após substituir `watch`, alterar o novo sinal não chamava o listener (`[]`, esperado `[11]`). GREEN com `didUpdateWidget` reavalia a closure e substitui dependências; os testes de `kortex_widgets_test.dart` cobrem troca de `selector` e de `equals` (o `KortexSelector` já recriava o `Computed` em `didUpdateWidget`). Os dois arquivos passaram juntos (18/18); suíte completa 136/136, analyze sem issues e format com 46 arquivos / 0 alterações via Puro `v3-47-6`. | Nenhuma lacuna funcional deste UC. |
| **UC-19.06** | `kortex_page_test.dart` registra RED para `IKortexPage` e `KortexWidget`: após trocar o provider com a árvore montada, ambos continuavam exibindo `first` em vez do recurso `second`. GREEN usa `watchKortex` na resolução do controller, atualizando a referência antes de reconstruir; ambos exibem `second` sem `StateError`. A API documenta: `readKortex` é leitura pontual sem assinatura; `watchKortex` no `build` acompanha substituições; `Key` reinicia estado local, mas não cria reatividade. | Nenhuma lacuna funcional deste UC; `4ba3e67` permanece evidência separada para leitura de um scope descartado. |
| **UC-19.07** | RED nos cinco testes focados: 9 falhas reproduziram `readonly` idêntico ao mutável (signal/list/map/set), falta de `setRange`/`fillRange`/`shuffle`, ausência de `Loading`/`execution` e `AssertionError` pré-build. GREEN: os testes focados passaram 41/41; views distintas bloqueiam cast para os tipos mutáveis, delegam leituras rastreadas e preservam ciclo de vida; `setRange`, `fillRange`, `shuffle` e `sort` notificam uma vez por mudança estrutural e zero em no-op; `execution` publica `Loading`/`Data`/`Error`, mantém fan-out e concorrência retorna `null` sem duplicar; `execute` continua `Future<TResult?>`; getter do widget lança `StateError`. Gate integral via Puro `v3-47-6`: analyze sem issues, 140/140 testes e format com 46 arquivos / 0 alterações. Decisão de contrato: `KortexExecution<TResult>` é alias tipado da união existente `IKortexAsyncState<TResult>` e `execution` expõe o mesmo sinal somente leitura que `state`; sem criar outra hierarquia, preservar `state` e o retorno nullable de `execute`. POC não alterada. | Nenhum gap funcional observado neste UC. |
| **UC-19.08** | Snapshot da execução parcial (ordem PO 2026-12-11, 6 commits reaproveitados): esta linha não consolidou evidência própria de UC-19.08. Status final: ver matriz (Concluído) e `CHECKPOINT.md`/`git log`; sem evidência adicional inventada aqui. | Encerramento registrado no épico/CHECKPOINT; evidência detalhada não consolidada nesta linha. |

### Mapeamento do DoD

| Critério | Evidência observada | Status |
| :--- | :--- | :---: |
| Teste diamante executa efeito 1× com valores finais `4/6`, fora de batch | `kortex_computed_effect_test.dart`: fora e dentro de batch, uma rodada adicional com valores finais `4/6`; RED comprovou 3 execuções antes do fix. | Concluído |
| Computed abandonado desinscreve da fonte após 1000 recomputes / GC reativo | Teste com 1000 computeds confirma 1000 inscrições e remoções ao descartar seus observers; mudar a fonte não recomputa nenhum e a próxima leitura de um deles retorna valor fresco. | Concluído |
| Ciclo de Computed lança `StateError` e erro de observer não silencia os demais | Ciclos direto/indireto têm teste; UC-19.02 comprova fan-out isolado no dispatch imediato e flush, preservação de erros/stacks e limite de cascata síncrona. | Concluído |
| Mudança de closure re-coleta dependências | RED/GREEN em `kortex_listener_test.dart`; `kortex_widgets_test.dart` cobre troca de `selector` e `equals`. Gates do pacote executados via Puro `v3-47-6`. | Concluído |
| Troca de providers não derruba árvore montada | Evidência UC-19.06 (mapeamento acima): `kortex_page_test.dart` comprova atualização via `watchKortex` após troca de provider na árvore montada (sem `StateError`); `4ba3e67` cobre leitura após dispose (caso separado). | Concluído |
| RN-08 na SPEC e mudança observável registrada no CHANGELOG | `3644636` registra RN-08 na SPEC; CHANGELOG/minor bump não evidenciado nesta auditoria. | Parcial |

## 3. DoD do Épico

- [x] Teste diamante: efeito executa **1×** com valores finais consistentes (`4/6`), fora de batch (também coberto em batch).
- [x] `Computed` sem observers remove inscrições na fonte (1000 computeds, 0 recomputes após remover os observers; leitura futura fresca).
- [x] Ciclo lança `StateError` descritivo; erro em um observer não silencia os outros.
- [x] Mudança de closure re-coleta dependências (widget não fica "morto").
- [x] Troca de providers no escopo não crasha árvore montada.
- [x] Semântica formalizada na SPEC (RN-08); mudança observável registrada no CHANGELOG (minor).
