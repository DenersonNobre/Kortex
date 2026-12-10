# UC-CURRENT — Estado da Fatia Corrente

- **Épico ativo**: `EPIC15` (Gate de Qualidade do Workspace — `docs/plan/epics/epic-15-gate-qualidade.md`)
- **Status**: `UC-15.01` concluído e 100% provado (reprovação: run `48639073766`; GH verde: `48649890967`; Gitea verde: run #678 após fix do runner glibc); `UC-15.02` em execução (opc03, lints nos 8 pacotes); `UC-15.04` implementado por opc04 (gate `dart pub publish --dry-run` nos 15 pacotes publicáveis, privados excluídos explicitamente; dry-run local validado em `kortex_br` — falha local só por git sujo, CI checkout é limpo; aguardando push/CI verde); `UC-15.03/05` pendentes
- **Último passo concluído**: UC-15.04 — passo `Publish dry-run` adicionado em paridade em `.github/workflows/ci.yml` e `.gitea/workflows/ci.yml` (claim `opc04@d9e25f60`)
- **Próximo passo**: push/CI do UC-15.04 (coord. opc03) → UC-15.02 concluir → UC-15.03 (leak tracker) → UC-15.05 (CHECKPOINT)
