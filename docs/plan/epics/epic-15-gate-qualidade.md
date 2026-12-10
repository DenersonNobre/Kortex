# Épico 15: Gate de Qualidade do Workspace

## Metadados

| Atributo | Valor |
| :--- | :--- |
| **Identificador** | `EPIC15` |
| **Dependências Diretas** | Nenhuma |
| **Prioridade** | Crítica (bloqueia todos os épicos seguintes) |
| **Fonte** | D-01, D-03, D-05 · auditoria de gaps (P0-1, lint/leak gap) |
| **Status Atual** | `Pendente` |

---

## 1. Objetivo & Escopo

Expandir o gate de qualidade para **os 15 membros do workspace**, de forma que toda correção posterior (EPIC16..EPIC21) seja verificada por CI, lints e leak tracking — hoje 10 pacotes não têm nenhum gate.

- **Incluso**: CI matrix completa (GitHub + Gitea em paridade), `analysis_options.yaml` nos 8 pacotes sem lint, `flutter_test_config.dart` com leak tracker nos pacotes sem cobertura, gate de `publish --dry-run` por pacote publicável, correção do CHECKPOINT.
- **Não incluso**: qualquer refatoração de código de produção além do mínimo para zerar warnings revelados pelos lints.

## 2. Matriz de Casos de Uso

| ID | Título | Dependências | Fonte | Status |
| :--- | :--- | :--- | :--- | :---: |
| **UC-15.01** | CI matrix dos 15 membros (paridade GitHub/Gitea; `dart` puro vs `flutter`) | Nenhuma | D-01, P0-1 | `Concluído (prova de reprovação pendente do próximo push)` |
| **UC-15.02** | `analysis_options.yaml` nos 8 pacotes sem lint + zerar warnings revelados | `UC-15.01` | Gap lint | `Pendente` |
| **UC-15.03** | `flutter_test_config.dart` com leak tracker (widgets, supabase, firebase, persist, br) | `UC-15.01` | AGENTS §4 | `Pendente` |
| **UC-15.04** | Gate `dart pub publish --dry-run` por pacote publicável (job de release) | `UC-15.02` | D-05 | `Pendente` |
| **UC-15.05** | CHECKPOINT.md atualizado com estado real e ≤60 linhas | Nenhuma | D-03 | `Pendente` |

## 3. DoD do Épico

- [ ] Falha intencional em qualquer um dos 15 pacotes reprova o CI (comprovada por teste negativo).
- [ ] GitHub e Gitea com cobertura equivalente.
- [ ] Todos os pacotes com `analyze` limpo sob `flutter_lints`/`lints`.
- [ ] Suítes de todos os pacotes rodando com leak tracking ativo.
- [ ] Dry-run automatizado para cada pacote publicável, com exclusão explícita de privados.
