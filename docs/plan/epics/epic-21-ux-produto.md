# Épico 21: UX, Produto & Cobertura Residual

## Metadados

| Atributo | Valor |
| :--- | :--- |
| **Identificador** | `EPIC21` |
| **Dependências Diretas** | `EPIC15`, `EPIC16` (fixtures CNPJ completas), `EPIC19` (semântica reativa estável antes de widgets reagirem a ela) |
| **Prioridade** | Média |
| **Fonte** | Auditoria de gaps (P1-9..P1-12, P2 de widgets/l10n/forms) |
| **Status Atual** | `Concluído` |

---

## 1. Objetivo & Escopo

Fechar a camada de produto: acessibilidade, widgets que reagem ao estado externo, cobertura de rotas dinâmicas, regras BRL explícitas, ponte i18n e decisão sobre validação assíncrona.

- **Incluso**: `kortex_widgets`, `kortex_router` (testes), `kortex_br` (BRL), `kortex_l10n`, `kortex_forms`.
- **Não incluso**: mudanças no núcleo reativo (EPIC19), contratos de dados (EPIC18).

## 2. Matriz de Casos de Uso

| ID | Título | Dependências | Fonte | Status |
| :--- | :--- | :--- | :--- | :---: |
| **UC-21.01** | A11y: `Semantics`/`semanticLabel` nos estados (skeleton, busy, error), ícones e campos de `kortex_widgets` | `EPIC15` | P1-9 | `Concluído` |
| **UC-21.02** | `KortexMaskedBrField` sincroniza com o signal em `reset()` externo (controller, não `initialValue`) + round-trip testado | `EPIC16` | P1-10 | `Concluído` |
| **UC-21.03** | Router: testes de `pathParameters` (`:id`), rotas nomeadas e rotas aninhadas (`routes:`) | `EPIC15` | P1-11 | `Concluído` |
| **UC-21.04** | `parseToCents`: regra explícita para valores sem separador decimal (`'R$ 5'` = reais) + testes de round-trip com `formatCents` | `EPIC15` | P1-12 | `Concluído` |
| **UC-21.05** | l10n: ponte das strings pt-BR hard-coded dos widgets; pluralização via ARB (se requisito de produto); testes dos caminhos de erro (locale não suportado, delegate ausente) | `EPIC15` | P2-9, P2-11 | `Concluído` |
| **UC-21.06** | Forms: decidir e implementar `AsyncKortexValidator` (debounce + race-guard por geração) **ou** documentar a decisão síncrona-only | `EPIC19` | P2-8 | `Concluído` |

## 3. DoD do Épico

- [x] Estados dos widgets são legíveis por screen reader (Semantics cobre skeleton/busy/error).
- [x] `field.reset()` reflete no texto do campo mascarado (round-trip verde).
- [x] Rotas com `:id`, nome e aninhamento cobertas por testes widget.
- [x] `parseToCents(formatCents(n)) == n` para a regra definida.
- [x] Nenhuma string de UI hard-coded em pt-BR fora do pacote de l10n (ou ponte estabelecida).
