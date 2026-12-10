# Épico 19: Robustez do Núcleo Reativo

## Metadados

| Atributo | Valor |
| :--- | :--- |
| **Identificador** | `EPIC19` |
| **Dependências Diretas** | `EPIC15` |
| **Prioridade** | Alta (corretude do núcleo consumido por todos os pacotes) |
| **Fonte** | D-13..D-17, D-07 · auditoria de gaps (P1-1..P1-5, P2 reactive set) |
| **Status Atual** | `Pendente` |

---

## 1. Objetivo & Escopo

Tornar o núcleo reativo determinístico sob falha, sob mudança de closure e sob GC de computeds, e formalizar a semântica de propagação (nova regra na SPEC). Ordem interna: fixes pequenos sem quebra de API → redesenho push-pull (quebra observável, minor bump).

- **Incluso**: `kortex_state` (reactive + widgets + scope), SPEC (nova invariante/ RN-08), CHANGELOG.
- **Não incluso**: `kortex_core` patterns (EPIC17), widgets de `kortex_widgets` (EPIC21).

## 2. Matriz de Casos de Uso

| ID | Título | Dependências | Fonte | Status |
| :--- | :--- | :--- | :--- | :---: |
| **UC-19.01** | Falha explícita: ciclo em `KortexComputed` → `StateError` (`_isComputing`); `dispose()` do controller em `try/finally`; `@mustCallSuper` na SPEC+código | `EPIC15` | D-14, P1-4, P2-11 | `Pendente` |
| **UC-19.02** | Isolamento de observers: erro num observer não impede os demais (flush e `_dispatchNow`); contrato do efeito auto-escritor com limite de iteração | `UC-19.01` | D-15, D-16 | `Pendente` |
| **UC-19.03** | `KortexEffect` resiliente: `_unsubscribeAll()` em `finally` no `dispose`; corpo que lança remove subscriptions parciais | `UC-19.01` | D-07 | `Pendente` |
| **UC-19.04** | Redesenho push-pull: notificação marca dependências sujas (sem recomputo imediato), efeitos deduplicados em fila única (com ou sem batch), computed sem observadores se desinscreve da fonte (lazy) | `UC-19.02`, `UC-19.03` | D-13, D-17, P1-1 | `Pendente` |
| **UC-19.05** | `didUpdateWidget`: `KortexListener.watch` e `KortexSelector.selector/equals` re-coletam deps quando a closure muda | `EPIC15` | P1-2, P2-8 | `Pendente` |
| **UC-19.06** | Disposal seguro sob escopo: ponte resource→widget não lança `StateError` pós-troca de providers; doc do contrato `readKortex`/`Key` | `UC-19.04` | P1-3 | `Pendente` |
| **UC-19.07** | API surface: `readonly` retorna view real (não `this`); `KortexList` setRange/fillRange/shuffle/sort com batch + igualdade estrutural; `KortexCommand` publica `Loading` e `KortexExecution` tipado; `KortexWidget.controller` lança `StateError` em release | `UC-19.04` | P2-6, P2-7, P2-9, P2-12 | `Pendente` |
| **UC-19.08** | Escopo granular: `watchKortex` depende só do escopo que materializa `T` (version por Type); providers comparados por config de closures antes de descartar; `toStream` fecha com erro se sinal descartado | `UC-19.06` | P2-13, P2-14, P2-16 | `Pendente` |

## 3. DoD do Épico

- [ ] Teste diamante: efeito executa **1×** com valores finais consistentes (`4/6`), fora de batch.
- [ ] `Computed` abandonado não fica inscrito na fonte (teste de 1000 recomputes = 0 após GC reativo).
- [ ] Ciclo lança `StateError` descritivo; erro em um observer não silencia os outros.
- [ ] Mudança de closure re-coleta dependências (widget não fica "morto").
- [ ] Troca de providers no escopo não crasha árvore montada.
- [ ] Semântica formalizada na SPEC (RN-08); mudança observável registrada no CHANGELOG (minor).
