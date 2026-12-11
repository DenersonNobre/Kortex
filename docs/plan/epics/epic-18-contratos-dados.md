# Épico 18: Contratos de Dados — DIP nas Bordas

## Metadados

| Atributo | Valor |
| :--- | :--- |
| **Identificador** | `EPIC18` |
| **Dependências Diretas** | `EPIC15`, `EPIC17` (algoritmos corrigidos primeiro) |
| **Prioridade** | Alta (bloqueia publicação dos pacotes `0.1.x` de adapter no pub.dev) |
| **Fonte** | Auditoria de gaps (P0-2, P0-3, P1-5 sync, P1-8, P1-9, P2-2, G1/G2/G3/G4) |
| **Status Atual** | `Concluído` |

---

## 1. Objetivo & Escopo

Estender para **Auth, Sync e falhas** o DIP que a porta `ICrudDataSource` já entrega para CRUD: falha tipada (`IFailure` + `FailureCode`) em todos os caminhos, `ResultGuard` central com `(error, stackTrace)`, portas `IAuthPort`/`ISyncCursorStore` no core e contratos de escrita unificados. **Pré-requisito para publicar** os pacotes de adapter — API com falha como `String` crua congela dívida em SemVer.

- **Incluso**: `kortex_core` (portas + guard), `kortex_rest`, `kortex_sqlite`, `kortex_supabase`, `kortex_firebase` (migração de tipos), deprecação dos adapters legacy.
- **Não incluso**: mudança de algoritmo de sync (feito em EPIC17), novos backends.

## 2. Matriz de Casos de Uso

| ID | Título | Dependências | Fonte | Status |
| :--- | :--- | :--- | :--- | :---: |
| **UC-18.01** | `ResultGuard` no core: captura `(error, stackTrace)`, `UnexpectedFailure` como fallback, mappers por backend (`23505`→Conflict, `permission-denied`→Unauthorized, `SQLITE_CONSTRAINT`→Conflict) | `EPIC17` | P0-3 | `Concluído` |
| **UC-18.02** | `IAuthPort` no core; adapters Supabase/Firebase migram para `IResult<_, IFailure>` (Unauthorized/Validation/Network) | `UC-18.01` | P0-2a, G1 | `Concluído` |
| **UC-18.03** | `ISyncCursorStore` + algoritmo genérico de sync parametrizado por `fetchUpdatedSince`/`upsert`; elimina cópia Supabase/Firebase; soft-delete unificado | `UC-18.01`, `UC-17.01` | P0-2b, P1-8, G2 | `Concluído` |
| **UC-18.04** | Contrato de escrita unificado (`WriteResult`); bootstrap `IResult<bool, IFailure>` em ambos; exceções cruas do `onRows`/`saveCursor` viram `Result` | `UC-18.01` | P1-9, P2-2, E6, E8 | `Concluído` |
| **UC-18.05** | Deprecar adapters legacy (`SupabasePostgrestAdapter`, `FirestoreAdapter`) apontando para a porta CRUD | `UC-18.02`, `UC-18.03` | G4, P2-5b | `Concluído` |

## 3. DoD do Épico

- [x] Nenhum caminho público de adapter devolve `IResult<_, String>`.
- [x] Todos os adapters emitem `FailureCode` semântico equivalente (troca de backend não muda semântica de erro).
- [x] Nenhum `guard` descarta `StackTrace`; causa original preservada.
- [x] Consumidor agnóstico interpreta `update`/`delete` sem `switch` por backend.
- [ ] Changelog registra quebra em versão minor (`0.x`).
