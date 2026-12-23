# Épico 17: Integridade de Dados — Correções Imediatas

## Metadados

| Atributo | Valor |
| :--- | :--- |
| **Identificador** | `EPIC17` |
| **Dependências Diretas** | `EPIC15` |
| **Prioridade** | Crítica (risco de perda de dados silenciosa e cache consistente) |
| **Fonte** | D-10, D-06, D-08 · auditoria de gaps (P0-4, P1-6, P1-7, P2-4, P2-5, doc divergente do build) |
| **Status Atual** | `Concluído` |

---

## 1. Objetivo & Escopo

Corrigir bugs concretos de corretude nos adapters **antes** do redesenho de contratos (EPIC18), evitando que o redesenho herde algoritmos defeituosos: cursor de sync que avança sobre resultado truncado, cache anulável por carga tardia, rewrap de Failure no Firestore e path REST sem encode.

- **Incluso**: `kortex_supabase` (sync/adapter), `kortex_core` (patterns), `kortex_firebase` (firestore datasource), `kortex_rest` (datasource/client, `FailureCode`).
- **Não incluso**: extração de portas `IAuthPort`/`ISyncPort` (EPIC18), mappers semânticos globais (EPIC18).

## 2. Matriz de Casos de Uso

| ID | Título | Dependências | Fonte | Status |
| :--- | :--- | :--- | :--- | :---: |
| **UC-17.01** | Pull Supabase: paginação até o fim, ordenação `(updated_at, id)`, cursor só após todos os lotes persistidos | `EPIC15` | D-10 | `Concluído` |
| **UC-17.02** | `AsyncCache`: geração monotônica — `invalidate()` anula carga em andamento; política single-flight documentada | `EPIC15` | D-06 | `Concluído` |
| **UC-17.03** | Firestore: repassar `IResult` sem `Failure→throw→rewrap`; `ArgumentError`→`ValidationFailure`; `readAll` com `where`/`limit`/`startAfter` nativos | `EPIC15` | P0-4, P1-6, E4 | `Concluído` |
| **UC-17.04** | REST: `Uri.encodeComponent(resource)` (ou allowlist), `FailureCode.timeout`/circuito aberto, body malformado ≠ `Success(null)`, docstring do `ClientStack` = `build()` | `EPIC15` | P1-7, P2-4, P2-5, P2-3 | `Concluído` |
| **UC-17.05** | Keyset pagination no sync do Supabase: eliminar o *offset drift* (linha alterada/excluída durante o pull desloca o offset e uma linha pode ser pulada, ficando antes do cursor salvo) | `UC-17.01` | Risco descoberto na validação do UC-17.01 | `Concluído` |
| **UC-17.06** | Paginação por cursor no Firestore + extensão do `Paginate` no core (skip/take + cursor para `startAfter`) | `UC-17.03` | Limite do SDK (sem `offset`) + contrato atual do `Paginate` | `Concluído` |

### Riscos known e semântica adiada (registrados, não corrigidos neste épico)

- `FirebaseIncrementalSync`/`FirestoreAdapter` expõem falha como `String`: falha **tipada** por adapter exige breaking change — escopo do EPIC18.
- `Paginate` negativo é ignorado (comportamento preservado); `update` com id inexistente **cria** o documento (`set merge:true`) — decisão de semântica pendente do PO.


## 3. DoD do Épico

- [x] Teste com >1 página prova que nenhuma linha é omitida; falha em qualquer lote mantém cursor anterior. (UC-17.01, `d4edb23`)
- [x] Teste de corrida: carga antiga concluída após `invalidate()` não repõe o valor; próximo acesso recarrega. (UC-17.02, `32d1f5b`)
- [x] Nenhum caminho do Firestore degrada `Failure` para exceção e de volta; stack original preservado. (UC-17.03, `34966af`)
- [x] Resource com `/` ou `..` é rejeitado/encodado; timeout e circuito aberto distinguíveis no `FailureCode`. (UC-17.04, `15877f6`)
- [x] Pull usa keyset pagination por `(updated_at, id)` (sem offset); teste RED reproduz offset drift (deleção entre páginas + empate de `updated_at`) e GREEN confirma nenhuma linha pulada. (UC-17.05, `puro flutter test`/`analyze` verdes no v3-47-6)
- [x] `Paginate` suporta cursor opaco agnóstico (core, sem acoplamento a backend); Firestore `readAll` usa `startAfter` quando cursor presente (RED/GREEN). Demais adapters mantêm skip/take e ignoram cursor (compatível). (UC-17.06)
