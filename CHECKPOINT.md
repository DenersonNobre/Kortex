# CHECKPOINT — kortex (monorepo)

> Ponteiro, nunca espelho (protocolo: `agents/rules/workflow_rules.md` §Continuidade).
> Backlog/DAG: `docs/plan/README.md` · fatia corrente: `docs/plan/state/UC-CURRENT.md` ·
> PRD: `docs/product/PRD.md` · SPEC: `docs/architecture/SPEC.md` · DESIGN: `docs/architecture/DESIGN.md` ·
> diário: `LEARNINGS.md`.
> **Budget: ≤60 linhas** — acima disso é espelho disfarçado de ponteiro; recorte.

## Contexto

Monorepo Dart Pub Workspace (`pubspec.yaml` raiz) com 15 pacotes + `poc/`. Versões vivem nos
manifests `packages/*/pubspec.yaml` — fonte viva, não replicar aqui.

## Estado real (verificado em 2026-12-23)

- `EPIC18`..`EPIC21` concluídos e sincronizados em `origin` (GitHub) e `gitea` (HEAD `899b47b`).
- Todos os débitos `D-01`..`D-17` de `docs/notes/auditoria-debitos-mitigacao-2026-12-10.md` encerrados.

## Próximo passo acionável

1. Publicar versões atualizadas no `pub.dev` quando desejado (sem bloqueios abertos).

## Travas vivas

- Nenhuma trava bloqueante.

## Regras (não apagar ao instanciar)

1. Aponta para a fonte viva, nunca duplica status/métricas/backlog (cópia envelhece no próximo commit).
2. Sem histórico — histórico é `git log`. Atualizado no commit que fecha a unidade de trabalho.
3. Ordem de leitura ao retomar: `CHECKPOINT.md` → `docs/plan/state/UC-CURRENT.md` → código.
4. Ciclo pontual usa `checkpoint.md` minúsculo (scratch, eliminado ao fechar); continuidade usa este arquivo.
