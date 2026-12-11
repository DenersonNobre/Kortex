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

- `EPIC15` e `EPIC16` concluídos com CI verde ×2 (`940bbd5`).
- `EPIC17` (Integridade de Dados, escopo 17.01–17.04) **concluído localmente, sem push**:
  - 17.02 `32d1f5b` AsyncCache (geração monotônica) — core 112/112.
  - 17.04 `ff83c40`+`15877f6` REST (resource validado, body malformado, TimeoutFailure, doc ClientStack) — 35/35.
  - 17.01 `d4edb23` Supabase (paginação determinística `(updated_at,id)`, cursor composto, falha segura) — 50/50.
  - 17.03 `34966af` Firestore (sem rewrap, ValidationFailure, where/limit nativo) — 32/32.
  Analyze/format limpos nos 4 pacotes afetados.
- Follow-ups fatiados (descobertos na validação): `UC-17.05` keyset pagination (offset drift, Supabase) e
  `UC-17.06` cursor/startAfter Firestore + extensão `Paginate`.
- Débitos mortos: D-01, D-03, D-04, D-05, D-06, D-08, D-10, D-11, D-12 (D-06/D-08/D-10 no EPIC17).
  Pendentes: D-02, D-07, D-09, D-13..D-17 (EPIC18..EPIC21).

## Próximo passo acionável

1. Gate local EPIC17 (mesmo loop do CI) nos pacotes afetados + **push único** do fechamento;
   conferir CI verde ×2. Depois `EPIC18` (Contratos & Semântica).

## Travas vivas

- Nenhuma bloqueante.

## Regras (não apagar ao instanciar)

1. Aponta para a fonte viva, nunca duplica status/métricas/backlog (cópia envelhece no próximo commit).
2. Sem histórico — histórico é `git log`. Atualizado no commit que fecha a unidade de trabalho.
3. Ordem de leitura ao retomar: `CHECKPOINT.md` → `docs/plan/state/UC-CURRENT.md` → código.
4. Ciclo pontual usa `checkpoint.md` minúsculo (scratch, eliminado ao fechar); continuidade usa este arquivo.
