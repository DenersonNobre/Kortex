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

- `EPIC15` (Gate de Qualidade) e `EPIC16` (Compliance BR & CLI) concluídos. Gate de CI cobre
  15 pacotes + poc + example com lints, leak tracker e dry-run de publicação (exceção
  documentada p/ kortex_lint: analyzer plugin exige lib/main.dart). CNPJ alfanumérico RFB
  implementado com fixtures oficiais SERPRO; CLI blindado (contenção de path, --force,
  exit codes); templates geram código que compila (página self-contained).
- Auditoria de débitos fatiada em EPIC15..EPIC21 (união D-01..D-17 + gaps complementares).
- Circuito multiagente operacional: herald `opc03@d9ea708c`, claims, vigias via automação.

## Próximo passo acionável

1. `EPIC17` (Integridade de Dados): cursor Supabase, AsyncCache, Firestore, REST encode —
   `docs/plan/epics/epic-17-integridade-dados.md`.

## Travas vivas

- Nenhuma bloqueante.

## Regras (não apagar ao instanciar)

1. Aponta para a fonte viva, nunca duplica status/métricas/backlog (cópia envelhece no próximo commit).
2. Sem histórico — histórico é `git log`. Atualizado no commit que fecha a unidade de trabalho.
3. Ordem de leitura ao retomar: `CHECKPOINT.md` → `docs/plan/state/UC-CURRENT.md` → código.
4. Ciclo pontual usa `checkpoint.md` minúsculo (scratch, eliminado ao fechar); continuidade usa este arquivo.
