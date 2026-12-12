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
| **UC-16.02** | CLI: rejeitar traversal/absoluto e escapes por symlink/junction; falhar sobre arquivo existente (opt-in `--force`); validar contenção física da raiz | `EPIC15` | D-12, P0-5 | `Concluído` |
| **UC-16.03** | Testes de conteúdo dos templates (output compilável via `dart analyze`) + fix do `page_template` (`readKortex` sem `KortexScope`) | `UC-16.02` | P1 CLI | `Concluído` |

### UC-16.02 — complemento de aceite: symlink/junction

**User Story:** Como pessoa executando o `kortex_cli`, quero que os comandos de geração recusem destinos que resolvam para fora da raiz física do projeto, para que symlinks ou junctions preexistentes não redirecionem arquivos gerados para outros diretórios.

**Cenários de aceite:**

```gherkin
Scenario: rejeitar destino que escapa por symlink ou junction
  Given um segmento do caminho de saída dentro da raiz aponta por symlink ou junction para fora dela
  When um comando module, feature ou page tenta gerar arquivos sob esse segmento
  Then o comando falha antes de gravar qualquer arquivo
  And o destino externo permanece inalterado

Scenario: permitir geração em destino físico contido na raiz
  Given o caminho de saída existe dentro da raiz e não redireciona para fora dela
  When um comando module, feature ou page gera seus arquivos
  Then os arquivos são criados dentro da raiz
  And o comando termina com sucesso
```

**Evidência Red-Before-Green (relato do Coder):**

- Comando: `dart test test/kortex_cli_security_test.dart --plain-name 'module rejeita junction/symlink e preserva destino externo'`.
- RED antes do fix: exit code `1`; na linha 69, matcher reportou `Expected: <64> / Actual: <0>`. Os asserts posteriores do sentinel não executaram nessa fase; portanto, o estado RED prova que o CLI não rejeitou o caminho, mas não prova por si só que o sentinel foi alterado.

**Evidência Green (relato do QA):**

- `dart test` terminou com exit code `0` (`29/29`).
- O teste criou uma junction real no Windows, sem skip; o CLI retornou `64`, o sentinel permaneceu intacto e `outside/clients` não foi criado.
- A suíte completa passou, incluindo o caso de geração em caminho válido dentro da raiz.

**Limite residual:** a validação e as gravações são operações distintas. Um processo concorrente capaz de trocar uma junction/symlink entre a checagem e a escrita ainda pode criar uma janela TOCTOU; essa corrida não foi exercitada nem eliminada por esta evidência. O aceite cobre links preexistentes estáveis durante a execução do comando.

## 3. DoD do Épico

- [x] Fixtures do manual RFB validam exemplos alfanuméricos e rejeitam letras mal posicionadas / DV não numérico / DV incorreto (vetores do ZIP oficial SERPRO).
- [x] CPF permanece numérico; CNPJ numérico legado 100% válido (19 testes originais intocados).
- [x] Widgets e máscaras preservam 14 posições alfanuméricas sem truncar.
- [x] Testes com `..`, caminho absoluto e escrita sobre existente falham **sem** escrita externa/silenciosa (Red provado: escape real da raiz antes do fix).
- [x] Teste Red-Before-Green com junction real no Windows: RED falha na rejeição (exit 1, esperado 64/observado 0); GREEN no pacote completo (29/29), sem skip, rejeita com exit 64, preserva sentinel e não cria `outside/clients`. Limite TOCTOU registrado no UC-16.02.
- [x] Templates gerados compilam (`kortex create` passa por `pub get --offline` + `flutter analyze` reais sobre o output; página self-contained com `KortexScope`).
