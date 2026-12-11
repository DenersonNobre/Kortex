# UC-CURRENT — Estado da Fatia Corrente

- **Estado `EPIC18`**: `UC-18.01`..`UC-18.05` concluídos localmente em 2026-12-11 (`57daf3c`, `41b2bd2`, `cc62170`, `b0762fb`, `a75f5f6`); **sem push**.
- **Estado `EPIC19`**: seis UCs da ordem do PO concluídos como evidência parcial; matriz canônica `UC-19.01` e `UC-19.02` concluídas localmente; **sem push**.
- **Commits**:
  - `UC-19.01` `9d80b55` — regressão de observers durante dispose.
  - `UC-19.02` `3102150` — fan-out com dependência idempotente.
  - `UC-19.03` `4ba3e67` — erro explícito ao ler scope descartado.
  - `UC-19.04` `8fa0402` — unsubscribe do Effect garantido por `finally`.
  - `UC-19.05` `3644636` — propagação de erro em Computed + RN-08.
  - `UC-19.06` `923808f` — reconciliação reentrante do Selector.
- **Gate `kortex_state` após UC-19.02**: `flutter analyze` sem issues; `flutter test` 125/125; `dart format --output=none lib test` — 46 arquivos, 0 alterados.
- **Bloqueio de fechamento**: UCs canônicos `UC-19.03`..`UC-19.08` e itens restantes do DoD pendentes. O mapa por UC e critério está em `epic-19-nucleo-reativo-robusto.md`.
- **Ao retomar**: ler `CHECKPOINT.md` → este arquivo → mapa da epic; iniciar `UC-19.03` com claim próprio.
- **Push**: proibido sem pedido explícito do PO; a ordem atual exige push único só após fechamento com gate verde.
