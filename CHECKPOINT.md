# CHECKPOINT — kortex (monorepo)

> Ponteiro, nunca espelho (protocolo: `agents/rules/workflow_rules.md` §Continuidade).
> Backlog/DAG: `docs/plan/README.md` · fatia corrente: `docs/plan/state/UC-CURRENT.md` ·
> PRD: `docs/product/PRD.md` · SPEC: `docs/architecture/SPEC.md` · DESIGN: `docs/architecture/DESIGN.md` ·
> diário: `LEARNINGS.md`.
> **Budget: ≤60 linhas** — acima disso é espelho disfarçado de ponteiro; recorte.

## Contexto

Monorepo Dart Pub Workspace (`pubspec.yaml` raiz) com 6 pacotes publicados no `pub.dev`: `kortex` (`0.2.6`), `kortex_lint` (`0.1.2`), `kortex_persist` (`0.1.0`), `kortex_lib` (`0.1.0`), `kortex_forms` (`0.1.0`) e `kortex_router` (`0.1.0`), além de `kortex_state`, `kortex_core`, `kortex_widgets`, `kortex_br`, `kortex_rest`, `kortex_sqlite`, `kortex_l10n` e `poc/`.

## Estado real (verificado em 2026-12-08)

- `kortex` (`0.2.6`) com zero deps externas; `kortex_router` (`0.1.0`) sobre `go_router ^18.2.0` com 17/17 testes verdes, `analyze` limpo e `dry-run` 0 warnings.
- `EPIC14` concluído (`UC-14.01`…`UC-14.06` verdes).

## Próximo passo acionável

1. Publicar pacotes prontos no `pub.dev` quando desejado (`kortex_router` incluso).

## Travas vivas

- Nenhuma trava bloqueante.

## Regras (não apagar ao instanciar)

1. Aponta para a fonte viva, nunca duplica status/métricas/backlog (cópia envelhece no próximo commit).
2. Sem histórico — histórico é `git log`. Atualizado no commit que fecha a unidade de trabalho.
3. Ordem de leitura ao retomar: `CHECKPOINT.md` → `docs/plan/state/UC-CURRENT.md` → código.
4. Ciclo pontual usa `checkpoint.md` minúsculo (scratch, eliminado ao fechar); continuidade usa este arquivo.
