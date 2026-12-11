# CHECKPOINT — kortex (monorepo)

> Ponteiro, nunca espelho (protocolo: `agents/rules/workflow_rules.md` §Continuidade).
> Backlog/DAG: `docs/plan/README.md` · fatia corrente: `docs/plan/state/UC-CURRENT.md` ·
> PRD: `docs/product/PRD.md` · SPEC: `docs/architecture/SPEC.md` · DESIGN: `docs/architecture/DESIGN.md` ·
> diário: `LEARNINGS.md`.
> **Budget: ≤60 linhas** — acima disso é espelho disfarçado de ponteiro; recorte.

## Contexto

Monorepo Dart Pub Workspace (`pubspec.yaml` raiz) com 15 pacotes + `poc/`. Versões vivem nos
manifests `packages/*/pubspec.yaml` — fonte viva, não replicar aqui.

## Estado real (verificado em 2026-12-10)

- `EPIC15` (Gate de Qualidade) concluído com CI verde ×2 (`a47e080`): CI matrix cobre os 15
  pacotes + poc + example; lints nos 8 pacotes antes cegos; leak tracker ativo (pegou 2
  vazamentos reais, corrigidos); dry-run de publicação no gate (pegou o D-04 em flagrante,
  fechado via UC-20.02 antecipado); exceção documentada p/ `kortex_lint` (analyzer plugin
  exige `lib/main.dart`). UC-15.04 por opc04 (`a6918ed`).
- Auditoria de débitos fatiada em EPIC15..EPIC21 (união D-01..D-17 + gaps complementares).
- Circuito multiagente operacional: heralde identidade `opc03@d9ea708c`, claims ativos,
  vigias de canal/CI via automação.

## Próximo passo acionável

1. Green light do PO para `EPIC16` (compliance CNPJ alfanumérico — vigente desde 27/07/2026):
   `docs/plan/epics/epic-16-compliance-seguranca.md`.

## Travas vivas

- Nenhuma bloqueante.

## Regras (não apagar ao instanciar)

1. Aponta para a fonte viva, nunca duplica status/métricas/backlog (cópia envelhece no próximo commit).
2. Sem histórico — histórico é `git log`. Atualizado no commit que fecha a unidade de trabalho.
3. Ordem de leitura ao retomar: `CHECKPOINT.md` → `docs/plan/state/UC-CURRENT.md` → código.
4. Ciclo pontual usa `checkpoint.md` minúsculo (scratch, eliminado ao fechar); continuidade usa este arquivo.
