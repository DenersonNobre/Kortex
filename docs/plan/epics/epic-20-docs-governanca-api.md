# Épico 20: Documentação Canônica & Governança de API

## Metadados

| Atributo | Valor |
| :--- | :--- |
| **Identificador** | `EPIC20` |
| **Dependências Diretas** | `EPIC15`, `EPIC17`, `EPIC18` (docs descrevem a arquitetura pós-contratos) |
| **Prioridade** | Média-Alta (D-04 é gate de release de `kortex_lib`) |
| **Fonte** | D-02, D-04, D-09 |
| **Status Atual** | `Concluído` |

---

## 1. Objetivo & Escopo

Alinhar o quarteto canônico à arquitetura modular real (15 pacotes), fechar o diff local de `kortex_lib` com documentação e testes de exports, e decidir o escopo da convenção de nomenclatura com plano de migração sem quebra.

- **Incluso**: `PRD.md`, `SPEC.md`, `DESIGN.md`, `docs/plan/*`, `kortex_lib` (manifest/README/CHANGELOG/exports), decisão D-09 + gate automatizado de nomes/idioma.
- **Não incluso**: renomeação breaking silenciosa; nova documentação de features (EPIC21 cobre docs de produto).

## 2. Matriz de Casos de Uso

| ID | Título | Dependências | Fonte | Status |
| :--- | :--- | :--- | :--- | :---: |
| **UC-20.01** | Quarteto canônico modularizado: limites por pacote (núcleo/suporte/adaptadores), quais podem depender de terceiros, onde cada invariante se aplica | `EPIC18` | D-02 | `Concluído` |
| **UC-20.02** | Fechar diff local de `kortex_lib`: manifest description, README, CHANGELOG e teste de regressão dos exports (`kortex_router`, `kortex_widgets`) | `EPIC15` | D-04 | `Concluído (antecipado — desbloqueou o gate de dry-run do CI)` |
| **UC-20.03** | Governança de nomenclatura: escopo da regra `I-`/`Kortex` decidido, aliases/deprecations para legado, gate automatizado de nomes e idioma em APIs novas | `UC-20.01` | D-09 | `Concluído` |

## 3. DoD do Épico

- [x] PRD/SPEC/DESIGN sem contradição interna sobre dependências externas; diagrama corresponde aos pacotes reais.
- [x] Manifest, barrel, README e CHANGELOG de `kortex_lib` descrevem o mesmo conjunto de exports (com teste que importa símbolos representativos).
- [x] Escopo da regra de nomenclatura declarado sem ambiguidade; exceções com justificativa ou plano de migração.
- [x] **Bloqueio de release**: nenhum pacote é publicado antes de `UC-20.02` verde.
