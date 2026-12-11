# Épico 15: Gate de Qualidade do Workspace

## Metadados

| Atributo | Valor |
| :--- | :--- |
| **Identificador** | `EPIC15` |
| **Dependências Diretas** | Nenhuma |
| **Prioridade** | Crítica (bloqueia todos os épicos seguintes) |
| **Fonte** | D-01, D-03, D-05 · auditoria de gaps (P0-1, lint/leak gap) |
| **Status Atual** | `Concluído` |

---

## 1. Objetivo & Escopo

Expandir o gate de qualidade para **os 15 membros do workspace**, de forma que toda correção posterior (EPIC16..EPIC21) seja verificada por CI, lints e leak tracking — hoje 10 pacotes não têm nenhum gate.

- **Incluso**: CI matrix completa (GitHub + Gitea em paridade), `analysis_options.yaml` nos 8 pacotes sem lint, `flutter_test_config.dart` com leak tracker nos pacotes sem cobertura, gate de `publish --dry-run` por pacote publicável, correção do CHECKPOINT.
- **Não incluso**: qualquer refatoração de código de produção além do mínimo para zerar warnings revelados pelos lints.

## 2. Matriz de Casos de Uso

| ID | Título | Dependências | Fonte | Status |
| :--- | :--- | :--- | :--- | :---: |
| **UC-15.01** | CI matrix dos 15 membros (paridade GitHub/Gitea; `dart` puro vs `flutter`) | Nenhuma | D-01, P0-1 | `Concluído` |
| **UC-15.02** | `analysis_options.yaml` nos 8 pacotes sem lint + zerar warnings revelados | `UC-15.01` | Gap lint | `Concluído` |
| **UC-15.03** | `flutter_test_config.dart` com leak tracker (widgets, supabase, firebase, persist, br) | `UC-15.01` | AGENTS §4 | `Concluído` |
| **UC-15.04** | Gate `dart pub publish --dry-run` por pacote publicável (job de release) | `UC-15.02` | D-05 | `Concluído` (por opc04, `a6918ed`) |
| **UC-15.05** | CHECKPOINT.md atualizado com estado real e ≤60 linhas | Nenhuma | D-03 | `Concluído` |

## 3. DoD do Épico

- [x] Falha intencional em qualquer um dos 15 pacotes reprova o CI (comprovada por teste negativo — runs `48639073766`/`48673301776`).
- [x] GitHub e Gitea com cobertura equivalente (steps byte-idênticos; verificação estrutural + runs verdes `48677395930`/`#683`).
- [x] Todos os pacotes com `analyze` limpo sob `flutter_lints`/`lints`.
- [x] Suítes de todos os pacotes rodando com leak tracking ativo (gate revelou 2 vazamentos reais no 1º uso, corrigidos em UC-15.03).
- [x] Dry-run automatizado para cada pacote publicável, com exclusão explícita de privados (pegou o débito D-04 em flagrante; exceção documentada para `kortex_lint`).
