# UC-CURRENT — Estado da Fatia Corrente

- **Estado**: `EPIC17` (escopo 17.01–17.04) concluído localmente em 2026-12-11; **sem push**.
  Nenhum claim ativo (UC-17.01/17.03/17.04 liberados). Branch `main` à frente do remoto.
- **Última conclusão**:
  - `UC-17.02` `32d1f5b` (AsyncCache geração monotônica) — core 112/112.
  - `UC-17.04` core `ff83c40` + rest `15877f6` — REST 35/35.
  - `UC-17.01` `d4edb23` — Supabase 50/50 (paginação + cursor composto + falha segura).
  - `UC-17.03` `34966af` — Firebase 32/32 (sem rewrap, validação, where/limit nativo).
- **Pendências descobertas (fatiadas, não bloqueiam fechamento 17.01–17.04)**:
  - `UC-17.05` keyset pagination Supabase (offset drift) — `docs/plan/epics/epic-17-integridade-dados.md`.
  - `UC-17.06` cursor/startAfter Firestore + extensão `Paginate` no core.
- **Ao retomar**: `CHECKPOINT.md` → este arquivo → código. Próximo passo: gate local do EPIC17
  (analyze/test/format nos pacotes afetados: core, rest, supabase, firebase) e **push único** do
  fechamento do épico; depois conferir CI verde ×2 nos remotos.
- **Regra de push em vigor (PO)**: commits locais por UC sob claim; push único por fechamento
  de épico com gate local prévio (mesmo loop do CI).
- **P2 backlog (não bloqueante)**: dedup `_asciiZero` em `digits.dart`; doc alfabeto maiúsculo em
  `CnpjValidator.validate`; follow-up `KortexMaskedBrField` (cursor no meio); param `context`→`scope`
  no `create` do `page_template`; `KortexExitCodes.success` em vez de literal `0`.
