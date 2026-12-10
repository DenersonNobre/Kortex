# UC-CURRENT — Estado da Fatia Corrente

- **Épico ativo**: `EPIC15` (Gate de Qualidade do Workspace — `docs/plan/epics/epic-15-gate-qualidade.md`)
- **Status**: `UC-15.01/02/03/05` concluídos (opc03) — UC-15.03: leak tracker ativo em widgets/supabase/firebase/persist (br Dart puro sem gate, decisão documentada); gate revelou 2 vazamentos test-side já corrigidos (119/119 verde); `UC-15.04` implementado (opc04) — **CI vermelho**: dry-run pegou o débito D-04 (kortex_lib 0.1.3 publicado vs CHANGELOG 0.1.2 no repo), decisão do PO pendente
- **Último passo concluído**: UC-15.03 — 4 `flutter_test_config.dart` + 4 pubspecs + fixes de vazamento test-side
- **Próximo passo**: decisão do PO sobre D-04 (recomendo fechar: commit do diff de kortex_lib + CHANGELOG 0.1.3 + teste de exports) → push do UC-15.03 junto → CI verde ×2 → EPIC15 fechado
