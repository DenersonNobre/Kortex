# UC-CURRENT — Estado da Fatia Corrente

- **Épico ativo**: `EPIC16` (Compliance BR & Segurança CLI — `docs/plan/epics/epic-16-compliance-seguranca.md`)
- **Status**: `UC-16.01` e `UC-16.02` concluídos (CNPJ alfanumérico RFB com fixtures oficiais SERPRO, Gate /review APROVADO; CLI com guard de contenção/--force/exit codes — Red provado: escape real de raiz e sobrescrita silenciosa); `UC-16.03` (templates compiláveis + fix `page_template`) na fila; EPIC15 concluído com CI verde ×2; commit `b34229f` (fechamento EPIC15) em estoque para o push do EPIC16
- **P2 backlog (não bloqueantes, do review UC-16.01)**: dedup `_asciiZero` × magic numbers em `digits.dart`; doc de alfabeto maiúsculo em `CnpjValidator.validate`; follow-up `KortexMaskedBrField` (cursor em edição no meio)
- **Próximo passo**: `UC-16.03` → Gate `/review` do épico → commit de fechamento → push único
