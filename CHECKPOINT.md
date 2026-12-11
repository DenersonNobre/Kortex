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

- `EPIC18` (`UC-18.01`..`UC-18.05`, Contratos & Semântica de Domínio): **concluído localmente em 2026-12-11, sem push** (`kortex_core`, `kortex_supabase`, `kortex_firebase` verdes).
- Ordem do PO para `EPIC19`: seis UCs concluídos localmente em commits separados; pacote `kortex_state` com analyze limpo, 113/113 testes e format com 46 arquivos / 0 alterações. Sem push.
- A ordem do PO usa os mesmos IDs de uma matriz canônica diferente, com oito UCs. A EPIC e seu DoD permanecem abertos até reconciliação explícita; detalhes em `docs/plan/epics/epic-19-nucleo-reativo-robusto.md` e `docs/plan/state/UC-CURRENT.md`.
- Trabalho concorrente da `EPIC18` permanece fora do escopo desta execução.

## Próximo passo acionável

1. Reconciliar com o PO a ordem de seis UCs e a matriz canônica de oito antes de marcar o DoD da EPIC19.
2. Executar qualquer escopo canônico remanescente e o gate local; push somente sob pedido explícito do PO.

## Travas vivas

- Divergência entre a ordem de execução da EPIC19 e a matriz canônica; não declarar fechamento até resolvê-la.

## Regras (não apagar ao instanciar)

1. Aponta para a fonte viva, nunca duplica status/métricas/backlog (cópia envelhece no próximo commit).
2. Sem histórico — histórico é `git log`. Atualizado no commit que fecha a unidade de trabalho.
3. Ordem de leitura ao retomar: `CHECKPOINT.md` → `docs/plan/state/UC-CURRENT.md` → código.
4. Ciclo pontual usa `checkpoint.md` minúsculo (scratch, eliminado ao fechar); continuidade usa este arquivo.
