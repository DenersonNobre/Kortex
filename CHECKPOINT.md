# CHECKPOINT — kortex (monorepo)

> Ponteiro, nunca espelho (protocolo: `agents/rules/workflow_rules.md` §Continuidade).
> Backlog/DAG: `docs/plan/README.md` · fatia corrente: `docs/plan/state/UC-CURRENT.md` ·
> PRD: `docs/product/PRD.md` · SPEC: `docs/architecture/SPEC.md` · DESIGN: `docs/architecture/DESIGN.md` ·
> diário: `LEARNINGS.md`.
> **Budget: ≤60 linhas** — acima disso é espelho disfarçado de ponteiro; recorte.

## Contexto

Monorepo Dart Pub Workspace (`pubspec.yaml` raiz) com 15 pacotes + `poc/`. Versões vivem nos
manifests `packages/*/pubspec.yaml` — fonte viva, não replicar aqui.

## Estado real (verificado em 2026-12-11)

- `EPIC15` (Gate de Qualidade) e `EPIC16` (Compliance BR & CLI) concluídos com CI verde ×2
  (`940bbd5`). Gate cobre 15 pacotes + poc + example: lints, leak tracker, dry-run de
  publicação (exceção documentada p/ kortex_lint). CNPJ alfanumérico RFB implementado
  (fixtures oficiais SERPRO); CLI blindado (contenção de path, --force, exit codes);
  templates geram código que compila no CI. UC-20.02 antecipado (D-04 fechado).
- Débitos mortos: D-01, D-03, D-04, D-05, D-11, D-12. Pendentes: D-02, D-06..D-10, D-13..D-17
  (fatiados em EPIC17..EPIC21).
- Sessão encerrou com teardown de vigias/claims/herald (nada rodando em background).

## Próximo passo acionável

1. `EPIC17` (Integridade de Dados — risco de perda silenciosa): cursor Supabase, AsyncCache,
   Firestore, REST encode — `docs/plan/epics/epic-17-integridade-dados.md`.

## Travas vivas

- Nenhuma bloqueante.

## Regras (não apagar ao instanciar)

1. Aponta para a fonte viva, nunca duplica status/métricas/backlog (cópia envelhece no próximo commit).
2. Sem histórico — histórico é `git log`. Atualizado no commit que fecha a unidade de trabalho.
3. Ordem de leitura ao retomar: `CHECKPOINT.md` → `docs/plan/state/UC-CURRENT.md` → código.
4. Ciclo pontual usa `checkpoint.md` minúsculo (scratch, eliminado ao fechar); continuidade usa este arquivo.
