# UC-CURRENT — Estado da Fatia Corrente

- **Estado `EPIC18`**: `UC-18.01`..`UC-18.05` concluídos localmente em 2026-12-11 (`57daf3c`, `41b2bd2`, `cc62170`, `b0762fb`, `a75f5f6`); **sem push**.
- **Estado `EPIC19`**: os seis UCs da ordem do PO para `EPIC19` foram concluídos localmente em 2026-12-11; **sem push**.
- **Commits**:
  - `UC-19.01` `9d80b55` — regressão de observers durante dispose.
  - `UC-19.02` `3102150` — fan-out com dependência idempotente.
  - `UC-19.03` `4ba3e67` — erro explícito ao ler scope descartado.
  - `UC-19.04` `8fa0402` — unsubscribe do Effect garantido por `finally`.
  - `UC-19.05` `3644636` — propagação de erro em Computed + RN-08.
  - `UC-19.06` `923808f` — reconciliação reentrante do Selector.
- **Gate `kortex_state`**: `flutter analyze` sem issues; `flutter test` 113/113; `dart format --output=none lib test` — 46 arquivos, 0 alterados.
- **Bloqueio de fechamento**: a ordem recebida reutiliza IDs com semântica diferente da matriz canônica de oito UCs em `epic-19-nucleo-reativo-robusto.md`. Não marcar DoD nem declarar EPIC fechada até reconciliação do PO.
- **Ao retomar**: ler `CHECKPOINT.md` → este arquivo → epic/código; resolver a divergência e executar o escopo restante, se confirmado.
- **Push**: proibido sem pedido explícito do PO; a ordem atual exige push único só após fechamento com gate verde.
