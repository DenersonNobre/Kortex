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
- Ordem do PO para `EPIC19`: seis UCs concluídos localmente em commits separados; permanecem evidências parciais perante a matriz canônica.
- Na matriz canônica, `UC-19.01`..`UC-19.04` estão concluídos localmente; gates completos do UC-19.04: analyze sem issues, 133/133 testes e format com 46 arquivos / 0 alterações via Puro `v3-47-6`. Follow-up de debounce: RED observou 1 timer após dispose durante a fila; GREEN confirma 0 timers, com teste focado 34/34. Sem push.
- Os UCs canônicos `UC-19.05`..`UC-19.08` e o DoD global continuam abertos. Evidências por UC e critério estão em `docs/plan/epics/epic-19-nucleo-reativo-robusto.md`.
- Trabalho concorrente da `EPIC18` permanece fora do escopo desta execução.

## Próximo passo acionável

1. Implementar e provar `UC-19.05`..`UC-19.08` conforme o mapa de evidências.
2. Marcar DoD apenas após evidência integral e gate local; push somente sob pedido explícito do PO.

## Travas vivas

- Lacunas de evidência na matriz canônica da EPIC19; não declarar fechamento até cobri-las.

## Regras (não apagar ao instanciar)

1. Aponta para a fonte viva, nunca duplica status/métricas/backlog (cópia envelhece no próximo commit).
2. Sem histórico — histórico é `git log`. Atualizado no commit que fecha a unidade de trabalho.
3. Ordem de leitura ao retomar: `CHECKPOINT.md` → `docs/plan/state/UC-CURRENT.md` → código.
4. Ciclo pontual usa `checkpoint.md` minúsculo (scratch, eliminado ao fechar); continuidade usa este arquivo.
