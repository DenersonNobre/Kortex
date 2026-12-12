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
| **UC-15.06** | Exemplo do `kortex_router` compatível com a versão Kortex do workspace | `UC-15.01` | Falha de resolução em `flutter pub get` na raiz | `Concluído` |

## 3. UC-15.06 — Compatibilidade do exemplo `kortex_router`

### História de Usuário

Como mantenedor do workspace, quero que o exemplo do `kortex_router` dependa da versão de `kortex` disponível no workspace, para que a resolução de dependências na raiz inclua todos os exemplos sem conflito de versões.

### Escopo

- `packages/kortex_router/example/pubspec.yaml`
- Lockfile do exemplo: `packages/kortex_router/example/pubspec.lock`
- `LEARNINGS.md` (registro do aprendizado técnico do projeto)
- `docs/plan/epics/epic-15-gate-qualidade.md` (este épico e estado do UC)

### Critérios de Aceite (Gherkin)

```gherkin
Dado que o workspace contém o pacote kortex na versão compatível com o kortex_router
E que o exemplo do kortex_router declara essa mesma faixa de compatibilidade
Quando o mantenedor executa `flutter pub get` na raiz do workspace
Então a resolução de dependências termina com sucesso
E todos os exemplos do workspace são resolvidos sem conflito de versões
E o lockfile do exemplo registra a dependência compatível com a versão do workspace
```

### Tasks

- [x] Ajustar a restrição de `kortex` no `packages/kortex_router/example/pubspec.yaml` para ser compatível com a versão do workspace.
- [x] Atualizar `packages/kortex_router/example/pubspec.lock` de acordo com a resolução.
- [x] Registrar o aprendizado técnico em `LEARNINGS.md` e atualizar este épico.
- [x] Verificar `flutter pub get` executado na raiz e confirmar que todos os exemplos são resolvidos.
- [x] Executar a suíte do `kortex_router` com 18 testes.

### Critérios de Aceite

- [x] A restrição declarada pelo exemplo aceita a versão de `kortex` exigida pelo pacote `kortex_router` no workspace.
- [x] `flutter pub get` na raiz conclui com sucesso e resolve todos os exemplos (Flutter 3.47.6, exit code 0).
- [x] O lockfile do exemplo reflete a resolução compatível.
- [x] A suíte do `kortex_router` passa (18 testes).

## 4. DoD do Épico

- [x] Falha intencional em qualquer um dos 15 pacotes reprova o CI (comprovada por teste negativo — runs `48639073766`/`48673301776`).
- [x] GitHub e Gitea com cobertura equivalente (steps byte-idênticos; verificação estrutural + runs verdes `48677395930`/`#683`).
- [x] Todos os pacotes com `analyze` limpo sob `flutter_lints`/`lints`.
- [x] Suítes de todos os pacotes rodando com leak tracking ativo (gate revelou 2 vazamentos reais no 1º uso, corrigidos em UC-15.03).
- [x] Dry-run automatizado para cada pacote publicável, com exclusão explícita de privados (pegou o débito D-04 em flagrante; exceção documentada para `kortex_lint`).
