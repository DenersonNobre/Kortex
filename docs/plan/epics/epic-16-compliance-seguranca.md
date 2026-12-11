# Épico 16: Compliance BR & Segurança do CLI

## Metadados

| Atributo | Valor |
| :--- | :--- |
| **Identificador** | `EPIC16` |
| **Dependências Diretas** | `EPIC15` |
| **Prioridade** | Crítica (prazo legal já vigente; risco de escrita fora da raiz) |
| **Fonte** | D-11, D-12 · auditoria de gaps (P0-5, template quebrado) |
| **Status Atual** | `Concluído` |

---

## 1. Objetivo & Escopo

(1) Compatibilizar validação/formatação de CNPJ com o **padrão alfanumérico vigente desde 27/07/2026** (RFB), sem quebrar o numérico; (2) blindar o CLI contra path traversal e sobrescrita silenciosa, com testes de exit codes e de conteúdo dos templates gerados.

- **Incluso**: `kortex_br` (validator/formatter/digits), consumidores em `kortex_widgets` (`KortexCnpjField`, `KortexCpfCnpjField`, `KortexMaskedBrField`, `PixKeyValidator`), `kortex_cli` (writer, comandos, templates).
- **Não incluso**: CPF alfanumérico, chaves de acesso fiscal, renomeação de APIs públicas.

## 2. Matriz de Casos de Uso

| ID | Título | Dependências | Fonte | Status |
| :--- | :--- | :--- | :--- | :---: |
| **UC-16.01** | CNPJ alfanumérico: DV conforme manual RFB, máscara preservando letras, fixtures oficiais + edge numérico `11111111111111` | `EPIC15` | D-11 | `Concluído` |
| **UC-16.02** | CLI: rejeitar traversal/absoluto, falhar sobre arquivo existente (opt-in `--force`), testes de exit 64 e contenção de raiz | `EPIC15` | D-12, P0-5 | `Concluído` |
| **UC-16.03** | Testes de conteúdo dos templates (output compilável via `dart analyze`) + fix do `page_template` (`readKortex` sem `KortexScope`) | `UC-16.02` | P1 CLI | `Concluído` |

## 3. DoD do Épico

- [x] Fixtures do manual RFB validam exemplos alfanuméricos e rejeitam letras mal posicionadas / DV não numérico / DV incorreto (vetores do ZIP oficial SERPRO).
- [x] CPF permanece numérico; CNPJ numérico legado 100% válido (19 testes originais intocados).
- [x] Widgets e máscaras preservam 14 posições alfanuméricas sem truncar.
- [x] Testes com `..`, caminho absoluto e escrita sobre existente falham **sem** escrita externa/silenciosa (Red provado: escape real da raiz antes do fix).
- [x] Templates gerados compilam (`kortex create` passa por `pub get --offline` + `flutter analyze` reais sobre o output; página self-contained com `KortexScope`).
