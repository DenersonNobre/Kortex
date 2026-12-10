# CHECKPOINT — kortex (monorepo)

> Ponteiro, nunca espelho (protocolo: `agents/rules/workflow_rules.md` §Continuidade).
> Backlog/DAG: `docs/plan/README.md` · fatia corrente: `docs/plan/state/UC-CURRENT.md` ·
> PRD: `docs/product/PRD.md` · SPEC: `docs/architecture/SPEC.md` · DESIGN: `docs/architecture/DESIGN.md` ·
> diário: `LEARNINGS.md`.
> **Budget: ≤60 linhas** — acima disso é espelho disfarçado de ponteiro; recorte.

## Contexto

Monorepo Dart Pub Workspace (`pubspec.yaml` raiz) com 15 pacotes + `poc/`: `kortex` (`packages/kortex_state/`), `kortex_lib`, `kortex_lint`, `kortex_persist`, `kortex_forms`, `kortex_br`, `kortex_widgets`, `kortex_core`, `kortex_rest`, `kortex_sqlite`, `kortex_supabase`, `kortex_firebase`, `kortex_cli`, `kortex_l10n` e `kortex_router`. Versões vivem nos manifests `packages/*/pubspec.yaml` — fonte viva, não replicar aqui.

## Estado real (verificado em 2026-12-10)

- `kortex` (`0.2.6`) e `kortex_router` (`0.1.0`) publicados no `pub.dev`; demais versões, nos manifests.
- `EPIC14` concluído (`UC-14.01`…`UC-14.06`).
- Diff local pendente em `kortex_lib` (`0.1.3`): exports de `kortex_router`/`kortex_widgets` aguardando docs (débito D-04).
- Plano de mitigação `EPIC15`..`EPIC21` pendente: `docs/plan/README.md`.

## Próximo passo acionável

1. Iniciar `EPIC15` (`UC-15.01` CI matrix) — ver `docs/plan/epics/epic-15-gate-qualidade.md`.

## Travas vivas

- Nenhum bloqueio.

## Regras (não apagar ao instanciar)

1. Aponta para a fonte viva, nunca duplica status/métricas/backlog (cópia envelhece no próximo commit).
2. Sem histórico — histórico é `git log`. Atualizado no commit que fecha a unidade de trabalho.
3. Ordem de leitura ao retomar: `CHECKPOINT.md` → `docs/plan/state/UC-CURRENT.md` → código.
4. Ciclo pontual usa `checkpoint.md` minúsculo (scratch, eliminado ao fechar); continuidade usa este arquivo.
