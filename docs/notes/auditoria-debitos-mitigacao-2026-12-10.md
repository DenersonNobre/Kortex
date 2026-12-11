# Auditoria de débitos técnicos e plano de mitigação

**Data:** 2026-12-10\
**Escopo:** revisão estática do workspace, documentação canônica, CI, código de cache/reatividade/HTTP e alterações locais observadas em `kortex_lib`.\
**Status:** achados registrados; nenhuma mitigação implementada nesta auditoria.

## Síntese

O principal risco é a cobertura incompleta do CI: parte dos pacotes do workspace não recebe análise e testes automatizados nos workflows atuais. Há também divergência entre a arquitetura modular presente no repositório e documentos canônicos que ainda descrevem o produto como um pacote único. O checkpoint e alguns documentos de `kortex_lib` também não refletem os manifests e exports atuais.

Esta revisão não executou testes, análise estática nem publicação em dry-run. As conclusões abaixo são verificáveis por leitura dos arquivos citados; comportamento de build e publicação ainda precisa ser confirmado nos gates propostos.

## Débitos identificados

### D-01 — CI não verifica todos os pacotes do workspace

**Prioridade:** Alta\
**Tipo:** qualidade e automação\
**Evidência:** [.github/workflows/ci.yml](../../.github/workflows/ci.yml) e [.gitea/workflows/ci.yml](../../.gitea/workflows/ci.yml) executam format/analyze/test apenas para um subconjunto. Não há etapas por pacote para `kortex_router`, `kortex_core`, `kortex_widgets`, `kortex_rest`, `kortex_sqlite`, `kortex_supabase`, `kortex_firebase`, `kortex_l10n`, `kortex_br` e `kortex_cli`.

**Impacto:** mudanças nesses pacotes podem falhar sem reprovar os workflows principais do repositório.

**Mitigação:** derivar uma matriz de pacotes dos membros do `pubspec.yaml` raiz, ou manter um script que descubra os pacotes Flutter/Dart elegíveis. Rodar formatação, análise e testes para cada pacote; manter GitHub Actions e Gitea Actions com a mesma cobertura.

**Critérios de conclusão:**

- Todos os pacotes testáveis declarados no workspace aparecem no relatório do CI.
- Pacotes Dart puros usam comandos compatíveis com Dart; pacotes Flutter usam comandos Flutter.
- Uma falha intencional de um pacote coberto reprova o workflow.
- Os workflows GitHub e Gitea têm cobertura equivalente.

### D-02 — PRD, SPEC e arquitetura não refletem claramente a modularização

**Prioridade:** Alta\
**Tipo:** arquitetura e documentação\
**Evidência:** [SPEC.md](../architecture/SPEC.md) ainda descreve o sistema como um pacote reativo único e declara zero dependências externas de forma ampla. O [PRD.md](../product/PRD.md) restringe a política de dependências aos pacotes-núcleo em RNF-01, mas sua tabela de sucesso ainda declara zero dependências externas sem a mesma delimitação. O workspace atual contém pacotes de núcleo, suporte e adaptadores com dependências próprias.

**Impacto:** regras de dependência e fronteiras de responsabilidade ficam sujeitas a interpretações diferentes.

**Mitigação:** atualizar o quarteto canônico (`PRD.md`, `SPEC.md`, `DESIGN.md` e plano mestre) para declarar os limites por pacote: núcleo, suporte e adaptadores. Registrar explicitamente quais pacotes podem depender de terceiros e quais invariantes continuam obrigatórias para o núcleo reativo.

**Critérios de conclusão:**

- Requisitos e métricas não se contradizem sobre dependências externas.
- O diagrama de arquitetura corresponde aos pacotes e dependências reais.
- A SPEC define quais pacotes implementam cada invariante e onde ela se aplica.
- `AGENTS.md` e os documentos canônicos não impõem políticas divergentes.

### D-03 — CHECKPOINT registra versões antigas

**Prioridade:** Média\
**Tipo:** continuidade operacional\
**Evidência:** [CHECKPOINT.md](../../CHECKPOINT.md) lista versões de `kortex_forms` e `kortex_lib` que divergem dos respectivos `pubspec.yaml` no momento da auditoria.

**Impacto:** retomadas de trabalho e decisões de release podem partir de uma fotografia incorreta do workspace.

**Mitigação:** corrigir o checkpoint com base nos manifests atuais e preferir um resumo de estado/ação pendente a uma relação extensa de versões que envelhece rapidamente.

**Critérios de conclusão:**

- Versões mencionadas no checkpoint conferem com os manifests, ou são removidas.
- O estado real e o próximo passo têm data/evidência atualizadas.
- O documento continua dentro do limite de 60 linhas definido pelo próprio arquivo.

### D-04 — A alteração local de `kortex_lib` ainda não está refletida na documentação pública

**Prioridade:** Média\
**Tipo:** documentação de API e release\
**Evidência:** no diff local observado, `packages/kortex_lib/lib/kortex_lib.dart` e `packages/kortex_lib/pubspec.yaml` adicionam exports/dependências de `kortex_router` e `kortex_widgets`. A descrição do manifesto, o [README](../../packages/kortex_lib/README.md) e o [CHANGELOG](../../packages/kortex_lib/CHANGELOG.md) não descrevem de forma consistente esse conjunto. As alterações locais foram preservadas e não são consideradas publicadas.

**Impacto:** consumidores podem escolher o pacote ou atualizar a versão com uma expectativa incorreta sobre a API exportada.

**Mitigação:** antes de concluir essa mudança, decidir explicitamente quais pacotes o barrel deve exportar; alinhar descrição, README e changelog; adicionar ou ajustar teste de regressão para os exports públicos; validar o pacote antes de release.

**Critérios de conclusão:**

- Manifesto, barrel, README e changelog descrevem o mesmo conjunto de exports.
- Teste de regressão importa e usa símbolos representativos de cada export pretendido.
- O diff final contém apenas a mudança intencional e sua documentação.

### D-05 — Dry-run de publicação não é um gate geral do CI

**Prioridade:** Média\
**Tipo:** release e empacotamento\
**Evidência:** os workflows consultados não executam `dart pub publish --dry-run` para os pacotes publicáveis. O checkpoint menciona dry-run para uma validação específica, mas isso não equivale a uma cobertura geral automatizada.

**Impacto:** erros de empacotamento ou metadados podem surgir apenas durante a preparação de uma publicação.

**Mitigação:** adicionar validação de dry-run para cada pacote publicável em um job de release ou em uma matriz separada do CI, excluindo explicitamente pacotes privados e o workspace raiz.

**Critérios de conclusão:**

- Cada pacote publicável tem dry-run automatizado.
- Pacotes privados/não publicáveis são excluídos por regra explícita.
- Falha de dry-run impede a etapa de release.

### D-06 — `AsyncCache.invalidate()` não invalida cargas em andamento

**Prioridade:** Alta quando usado para dados mutáveis; média nos demais usos\
**Tipo:** concorrência e consistência de cache\
**Evidência:** em [`async_cache.dart`](../../packages/kortex_core/lib/core/patterns/async_cache.dart), `getOrLoad()` aguarda `load()` e sempre grava o resultado nas linhas 33–36. `invalidate()` só limpa o valor e a data nas linhas 41–44. Se uma carga começa, ocorre `invalidate()` e a carga antiga termina depois, ela volta a marcar o cache como válido. Os testes em [`async_cache_test.dart`](../../packages/kortex_core/test/core/async_cache_test.dart) cobrem TTL e invalidação após uma carga concluída, mas não essa intercalação.

**Impacto:** o próximo leitor pode receber por todo o TTL um valor anterior à invalidação, apesar de ter pedido explicitamente uma recarga.

**Mitigação:** associar cargas a uma geração monotônica. `invalidate()` incrementa a geração; uma carga só pode preencher o cache se a geração capturada no início ainda for atual. Decidir e documentar se chamadas simultâneas compartilham uma única carga (`single-flight`) ou iniciam cargas independentes.

**Critérios de conclusão:**

- Um teste controlado inicia uma carga antiga, invalida, conclui a carga antiga e prova que o próximo acesso executa uma carga nova.
- A política de chamadas concorrentes está documentada e testada.
- Falha da carga não armazena valor nem deixa estado de carga pendente.

### D-07 — Falha no corpo ou cleanup pode deixar `KortexEffect` inscrito em dependências

**Prioridade:** Média\
**Tipo:** ciclo de vida e liberação de recursos\
**Evidência:** [`kortex_effect.dart`](../../packages/kortex_state/lib/src/reactive/kortex_effect.dart) marca o efeito como descartado e chama `_runCleanup()` antes de `_unsubscribeAll()` em `dispose()` (linhas 59–65). `_runCleanup()` chama o callback diretamente (linhas 100–105). Se ele lança, a execução sai antes de remover os observadores. Há também um caminho na execução: `_run()` limpa dependências anteriores e executa o callback sob `try/finally`, mas não remove dependências coletadas parcialmente se o corpo do efeito lançar (linhas 83–94). [`kortex_observer.dart`](../../packages/kortex_state/lib/src/reactive/kortex_observer.dart) registra o observer no nó antes de chamar `onRead` (linhas 137–142), então a assinatura parcial permanece. Os testes cobrem cleanup normal e descarte, mas não callbacks que lançam.

**Impacto:** fontes reativas podem continuar retendo e notificando o efeito, inclusive quando a construção inicial falha ou o efeito já foi descartado; a exceção também interrompe a limpeza determinística prometida pelo ciclo de vida.

**Mitigação:** em falha do corpo, remover subscriptions parciais antes de propagar o erro, preservando o comportamento de retry que o produto decidir suportar. Em `dispose()`, garantir `_unsubscribeAll()` em `finally`, mesmo se cleanup falhar. Definir se o erro é propagado, registrado ou agregado; não engolir falhas sem contrato explícito.

**Critérios de conclusão:**

- Testes com corpo e cleanup que lançam confirmam que subscriptions parciais são removidas e que o efeito deixa de reagir quando descartado.
- O comportamento da exceção é documentado e não mascara falha de limpeza subsequente.
- O caminho normal de reexecução mantém a ordem cleanup → execução.

### D-08 — Timeout do `RestClient` não cancela a requisição subjacente

**Prioridade:** Média\
**Tipo:** cancelamento e precisão do contrato HTTP\
**Evidência:** [`client.dart`](../../packages/kortex_rest/lib/rest/src/client.dart) aplica `Future.timeout()` à Future retornada por `send()` (linhas 96–105). Esse wrapper encerra a espera do chamador, mas não cancela a Future original nem garante cancelamento do transporte. O comentário da API (linhas 11–12) afirma que a requisição é abortada; [`client_test.dart`](../../packages/kortex_rest/test/rest/client_test.dart) chama o cenário de “timeout aborts slow request”, embora só verifique a resposta de timeout.

**Impacto:** operações de rede podem continuar consumindo recursos e produzir trabalho remoto depois que o chamador recebeu timeout; a documentação promete uma garantia que o código não fornece.

**Mitigação:** ou implementar cancelamento real usando uma porta/request abortável suportada pelo transporte, ou alterar contrato, documentação e teste para declarar que o timeout apenas interrompe a espera. Se adotar cancelamento, cobrir também transporte que não suporta aborto.

**Critérios de conclusão:**

- O contrato distingue timeout do chamador de cancelamento do transporte.
- Teste comprova cancelamento quando suportado, ou comprova e documenta que a operação pode continuar.
- A documentação e o nome dos testes refletem o comportamento observado.

### D-09 — API pública não segue uniformemente as convenções declaradas

**Prioridade:** Baixa para funcionamento; média para consistência da API\
**Tipo:** compatibilidade e governança de API\
**Evidência:** a convenção em [`AGENTS.md`](../../AGENTS.md) exige interfaces/classes abstratas/seladas com `I` inicial e classes concretas com prefixo `Kortex`. Há exceções públicas no código, por exemplo `KortexLocalizations` abstrata em `packages/kortex_l10n/lib/src/l10n/kortex_localizations.dart`, `CircuitState` selada em `packages/kortex_rest/lib/rest/src/circuit_breaker_client.dart`, `RestClient` e `RetryClient` em `packages/kortex_rest/lib/rest/src/`, `SqliteProvider` em `packages/kortex_sqlite/lib/src/provider.dart` e `AsyncCache`/`AsyncLock` em `packages/kortex_core/lib/core/patterns/`. Também há docstrings em português em bibliotecas publicadas, por exemplo `packages/kortex_core/lib/core/models/money.dart`, apesar da regra de conteúdo público em inglês no `AGENTS.md`.

**Impacto:** convenções deixam de ser previsíveis e documentação/API pública diverge das regras do repositório. Renomear agora pode quebrar consumidores publicados.

**Mitigação:** decidir se a regra é obrigatória para todo o ecossistema ou só para `kortex_state`. Se for global, planejar aliases/depreciação e migração por versão, sem renomeação breaking silenciosa. Aplicar verificação automatizada de nomes e idioma nos novos arquivos; tratar o legado em migrações explícitas.

**Critérios de conclusão:**

- O escopo da regra de nomenclatura está declarado sem ambiguidade.
- Exceções existentes têm justificativa ou plano de migração.
- Novas APIs e docstrings têm gate automatizado compatível com o escopo decidido.

### D-10 — Pull incremental do Supabase pode avançar o cursor após uma página truncada

**Prioridade:** Alta para tabelas que excedem o limite de resposta\
**Tipo:** sincronização e integridade de dados\
**Evidência:** [`SupabasePostgrestAdapter.fetchUpdatedSince`](../../packages/kortex_supabase/lib/src/supabase_postgrest_adapter.dart) faz uma única consulta `.select(...).gte(...)`, sem ordenação ou paginação. [`SupabaseIncrementalSync.pull`](../../packages/kortex_supabase/lib/src/supabase_incremental_sync.dart) calcula o maior `updated_at` retornado e persiste esse cursor. A documentação oficial do Supabase informa que projetos retornam no máximo 1.000 linhas por padrão e recomenda `range()` para paginação: [Supabase — Fetch data](https://supabase.com/docs/reference/javascript/v1/select). Os testes atuais usam conjuntos pequenos e não exercitam limite/paginação.

**Impacto:** quando o resultado excede o teto configurado, o adaptador pode receber apenas uma parte sem saber que foi truncada. Como não define ordenação, o lote pode conter uma linha com timestamp posterior às linhas omitidas; o cursor avança para esse timestamp e as omitidas com timestamps anteriores podem deixar de ser buscadas. Isso é uma hipótese de perda de dados condicionada ao volume/limite do projeto, mas o caminho de código que permite avançar cursor sobre a resposta parcial está presente.

**Mitigação:** paginar a leitura até detectar o fim do resultado; ordenar por `updated_at` e por uma chave única estável; só salvar cursor após todos os lotes serem aplicados com sucesso. Avaliar cursor composto `(updated_at, id)` ou janela de sobreposição com aplicação idempotente, especialmente para timestamps empatados e registros alterados durante a paginação.

**Critérios de conclusão:**

- Teste com mais de uma página comprova que nenhuma linha fica omitida.
- O cursor só avança depois que todos os lotes forem processados e persistidos.
- Falha em qualquer lote mantém o cursor anterior.
- Ordenação, desempate e política para alterações concorrentes estão documentados.

### D-11 — Validadores e máscaras de CNPJ ainda rejeitam o formato alfanumérico

**Prioridade:** Alta\
**Tipo:** regra de domínio e compatibilidade de integração\
**Evidência:** [`CnpjValidator`](../../packages/kortex_br/lib/src/cnpj.dart) transforma a entrada em `digitsOnly`, exige 14 dígitos e passa cada caractere por `int.parse`; [`CnpjFormatter`](../../packages/kortex_br/lib/src/cnpj.dart) também remove tudo que não seja dígito. A função [`digitsOnly`](../../packages/kortex_br/lib/src/digits.dart) remove letras. Os widgets [`KortexCnpjField`](../../packages/kortex_widgets/lib/src/br/kortex_cnpj_field.dart) e `KortexCpfCnpjField` dependem desse validador/formatador, e `PixKeyValidator` reutiliza o validador de CNPJ. A Receita Federal informa que o CNPJ alfanumérico se aplica a novas inscrições a partir de julho de 2026, mantendo 14 posições; publicou documentação técnica específica para o cálculo do DV ([página do projeto](https://www.gov.br/receitafederal/pt-br/acesso-a-informacao/acoes-e-programas/programas-e-atividades/cnpj-alfanumerico), [manual do DV](https://www.gov.br/receitafederal/pt-br/centrais-de-conteudo/publicacoes/documentos-tecnicos/cnpj/manual-dv-cnpj.pdf/view)).

**Impacto:** novos CNPJs alfanuméricos são rejeitados e letras podem ser apagadas pela máscara. Isso afeta validação direta, formulários/widgets e chaves PIX que carreguem CNPJ.

**Mitigação:** preservar a validação numérica existente e adicionar caminho alfanumérico conforme o manual oficial, aceitando letras/números nas 12 posições iniciais e mantendo os dois DVs numéricos. Atualizar máscara progressiva sem remover letras; revisar consumidores de CNPJ, inclusive PIX e chaves de acesso fiscal, conforme seus contratos. Não aceitar identificadores só por formato: o DV deve ser calculado pelo algoritmo oficial.

**Critérios de conclusão:**

- Fixtures oficiais ou vetores independentes revisados validam exemplos alfanuméricos e numéricos.
- Letras inválidas, posições indevidas, DV não numérico e DV incorreto são rejeitados.
- CPF continua numérico e comportamentos legados de CNPJ numérico permanecem válidos.
- Widgets e parsers consumidores preservam as 14 posições alfanuméricas sem truncar nem remover caracteres.

### D-12 — Comandos do CLI permitem escapar do diretório de geração e sobrescrever arquivos

**Prioridade:** Média\
**Tipo:** segurança e proteção de arquivos\
**Evidência:** [`DiskCliFileWriter`](../../packages/kortex_cli/lib/src/utils/cli_file_writer.dart) concatena `root.path` com `relativePath` e grava com `writeAsStringSync`, sem validar traversal nem modo exclusivo. [`CreateAppCommand`](../../packages/kortex_cli/lib/src/commands/create_app_command.dart) usa o argumento como diretório filho sem validar `..`; `CreateModuleCommand` e `CreatePageCommand` interpolam nomes diretamente nos caminhos. Os testes do CLI cobrem geração feliz, mas não tentam escapar da raiz nem criar sobre arquivos existentes.

**Impacto:** argumentos contendo segmentos `..` podem gravar fora da raiz esperada; nomes válidos que colidam com arquivos existentes sobrescrevem seu conteúdo silenciosamente.

**Mitigação:** validar nomes como segmentos permitidos, rejeitar caminhos absolutos e traversal, e confirmar contenção do caminho resolvido. Para a política de sobrescrita, falhar se o arquivo existir por padrão e aceitar substituição apenas com opção explícita. Considerar symlinks na validação da raiz real.

**Critérios de conclusão:**

- Testes com `..`, separadores mistos, caminho absoluto e symlink para fora da raiz falham sem escrita externa.
- Arquivo existente não é alterado sem opção explícita de sobrescrita.
- Geração normal segue funcionando em Windows e POSIX.

## Ordem sugerida de execução

1. **D-11 — CNPJ alfanumérico:** compatibilizar validação e entrada com o padrão oficial vigente.
2. **D-12 — Segurança do CLI:** impedir escrita fora da raiz e sobrescrita silenciosa.
3. **D-10 — Paginação do pull Supabase:** eliminar risco de avanço do cursor sobre resultado truncado.
4. **D-06 — Corrigir a geração de `AsyncCache`:** evitar que invalidação seja anulada por resultado tardio.
5. **D-07 — Tornar o descarte do `KortexEffect` resistente a falhas:** preservar liberação de observadores.
6. **D-08 — Definir e implementar semântica de timeout HTTP:** alinhar cancelamento real ou contrato de timeout sem cancelamento.
7. **D-01 — Cobertura do CI:** reduzir o risco de regressões não detectadas.
8. **D-02 — Alinhamento dos documentos canônicos:** definir regras claras para o restante do workspace.
9. **D-03 — Atualização do checkpoint:** remover informação operacional sabidamente desatualizada.
10. **D-04 — Fechamento da mudança de `kortex_lib`:** concluir documentação e testes junto ao diff local antes de publicar.
11. **D-05 — Dry-run por pacote:** completar o gate de release depois de identificar os pacotes publicáveis.
12. **D-09 — Convenções de API:** decidir escopo e migração sem quebrar consumidores inadvertidamente.

Os itens são débitos identificados, não trabalho concluído. A ordem é uma proposta de mitigação e pode ser ajustada ao próximo objetivo de release.

## Sessão adicional — validação independente

**Data:** 2026-12-10\
**Escopo:** confronto dos itens D-01 a D-12 com o workspace, testes existentes e fontes oficiais pertinentes.\
**Resultado:** os achados foram confirmados por inspeção; esta sessão não implementou mitigações.

### Resultado da validação

| Item | Resultado |
| --- | --- |
| D-01 | Confirmado: os workflows verificam somente parte dos pacotes membros do workspace. |
| D-02 | Confirmado: a SPEC ainda descreve o núcleo como sistema único; o PRD delimita dependências no RNF-01, mas a tabela de sucesso mantém formulação ampla. |
| D-03 | Confirmado: o checkpoint informa `kortex_forms` `0.1.0` e `kortex_lib` `0.1.0`; os manifests lidos informam `0.2.1` e `0.1.3`, respectivamente. |
| D-04 | Confirmado: exports locais de `kortex_router` e `kortex_widgets` não estão alinhados com a descrição do manifest, README e changelog de `kortex_lib`. |
| D-05 | Confirmado: não foi encontrado gate geral de `dart pub publish --dry-run` nos workflows. |
| D-06 | Confirmado: `invalidate()` não impede uma carga já iniciada de gravar o resultado depois. |
| D-07 | Confirmado: exceções no callback de cleanup podem interromper o unsubscribe; exceções no corpo podem deixar dependências parcialmente registradas. |
| D-08 | Confirmado: `Future.timeout()` encerra a espera do chamador, mas não cancela por si só a operação subjacente. O teste atual valida o timeout reportado, não o aborto do transporte. |
| D-09 | Confirmado, com decisão de escopo pendente: há APIs públicas que não seguem uniformemente as convenções documentadas. Uma migração precisa considerar compatibilidade de pacotes já publicados. |
| D-10 | Confirmado com ressalva: a consulta Supabase não pagina nem ordena e o cursor é calculado sobre o resultado recebido. A perda de dados depende do limite de linhas efetivo e do volume; o limite numérico de 1.000 mencionado acima não foi confirmado para a configuração deste workspace. |
| D-11 | Confirmado: validador e formatador removem caracteres não numéricos. A página oficial da Receita Federal informa que os sistemas entraram em produção em 27/07/2026 e que o formato se aplica a novas inscrições. |
| D-12 | Confirmado: o escritor concatena caminhos e grava sem verificar contenção da raiz ou impedir sobrescrita. A gravidade prática depende de quem controla os argumentos e o diretório de execução. |

### Testes executados

As suítes abaixo terminaram com sucesso. O estado verde atual não cobre os cenários de corrida, falha de cleanup, truncamento/paginação, CNPJ alfanumérico ou escape da raiz descritos nos débitos.

- `packages/kortex_core`: `flutter test` — 106 testes passaram.
- `packages/kortex_state`: `flutter test` — 107 testes passaram.
- `packages/kortex_rest`: `flutter test` — 33 testes passaram.
- `packages/kortex_supabase`: `flutter test` — 45 testes passaram.
- `packages/kortex_br`: `flutter test` — 19 testes passaram.
- `packages/kortex_cli`: `dart test` — 4 testes passaram.

Não foram executados `flutter analyze`, `dart analyze` nem `dart pub publish --dry-run` nesta sessão. Nenhuma implementação foi alterada; somente este registro foi complementado.

### Ajuste de prioridade sugerido

Manter D-11 e D-12 no início da fila. Considerar antecipar D-01 para estabelecer cobertura automatizada antes das correções; tratar D-10 e D-06 como prioritários nos produtos que usam sincronização paginada ou cache de dados mutáveis. Fechar D-04 antes de concluir ou publicar as mudanças locais de `kortex_lib`.


## Sessão adicional — auditoria do núcleo reativo (`kortex_state`)

**Data:** 2026-12-10\
**Escopo:** `packages/kortex_state/lib/src/reactive/` (`kortex_observer.dart`, `kortex_signal.dart`, `kortex_computed.dart`, `kortex_effect.dart`).\
**Método:** leitura do código e sondas executadas com `flutter test` em arquivo temporário (removido). Nenhuma mitigação implementada.\
**Resultado:** cinco gaps novos, todos reproduzidos. Nenhum é coberto pelos D-01 a D-12; G-3 e G-4 são adjacentes ao D-07.

### Cruzamento com os itens existentes

| Novo | Relação com a auditoria |
| --- | --- |
| D-13 | Novo. |
| D-14 | Novo. A INV-07 cobre só o `KortexScope`. |
| D-15 | Adjacente ao D-07 (mesma área), causa distinta: despacho no `KortexTracker`. |
| D-16 | Adjacente ao D-07 (guard `_isRunning`). |
| D-17 | Novo. |

Os 107 testes atuais de `kortex_state` passam e não cobrem nenhum destes cenários.

### D-13 — Glitch em diamante fora de `kortexBatch`

**Prioridade:** Alta\
**Tipo:** corretude da propagação reativa\
**Evidência:** com `a → b = a*2`, `a → c = a*3` e um `KortexEffect` lendo `b` e `c`, `a.value = 2` registrou `[2/3, 4/3, 4/6]`. O `Computed` com observadores recomputa de imediato em `_invalidate()`, sem ordenação topológica.

**Impacto:** o efeito observa o estado intermediário inconsistente `4/3` e roda mais de uma vez. A RN-02 promete "sem glitches" apenas dentro de batch.

**Mitigação:** modelo push-pull. A notificação só marca dependentes como sujos (com `version`); efeitos são enfileirados e rodam uma vez, relendo os computeds sob demanda.

**Critérios de conclusão:**

- Teste do diamante registra uma única execução com `4/6`.
- RN-08 na SPEC formaliza a semântica de propagação.
- Mudança de comportamento observável registrada no `CHANGELOG` (versão minor, pois a versão é `0.x`).

### D-14 — Ciclo em `KortexComputed` causa `StackOverflowError`

**Prioridade:** Média\
**Tipo:** robustez e falha explícita\
**Evidência:** `x = KortexComputed(() => x.value + 1); x.value` lançou `StackOverflowError`. `_recompute` não tem guarda de reentrância.

**Impacto:** erro opaco, sem indicar o ciclo; contraria a filosofia de falha explícita da INV-07, restrita ao escopo.

**Mitigação:** flag `_isComputing` em `_recompute()`; reentrada lança `StateError` descritivo. Custo O(1).

**Critérios de conclusão:**

- Ciclo direto e indireto (`a → b → a`) lançam `StateError`.
- O estado do `Computed` permanece consistente após a falha (sem `_isComputing` preso).
- Nova invariante registrada na SPEC.

### D-15 — Observer que lança interrompe a notificação dos demais

**Prioridade:** Média\
**Tipo:** ciclo de vida e isolamento de falhas\
**Evidência:** efeito `e1` lançou ao ver `s == 1`; o efeito `e2`, também inscrito em `s`, não executou. `_dispatchNow` e `_PendingFlush._notifyEach` não têm `try/finally`. No flush de batch, a fila restante também se perde.

**Impacto:** um consumidor defeituoso deixa outros observers desatualizados, sem sinal.

**Mitigação:** isolar cada observer, guardar o primeiro erro e relançá-lo ao fim com `Error.throwWithStackTrace`, o mesmo padrão do `KortexDisposeBag`.

**Critérios de conclusão:**

- Todos os observers são notificados mesmo com falha de um deles.
- O primeiro erro é propagado e os demais não são mascarados sem contrato.
- Cobre `_dispatchNow` e o flush de batch.

### D-16 — Efeito que escreve na própria dependência perde atualizações

**Prioridade:** Média\
**Tipo:** semântica de efeitos\
**Evidência:** `KortexEffect((_) { if (s.value < 3) s.value = s.value + 1; })` terminou com `s == 1`, não 3. O guard `_isRunning` descarta a notificação sem reagendar e sem alerta.

**Impacto:** atualização perdida em silêncio; comportamento não documentado.

**Mitigação:** decidir e documentar o contrato. Opção recomendada: reexecutar o efeito com limite de iterações (por exemplo 100) que lança `StateError` em caso de loop.

**Critérios de conclusão:**

- Contrato descrito na SPEC.
- Teste do caso acima converge ou falha de forma explícita.
- Loop infinito é interrompido pelo limite.

### D-17 — `KortexComputed` sem observadores nunca se desinscreve da fonte

**Prioridade:** Alta para sinais de vida longa\
**Tipo:** vazamento de memória e CPU\
**Evidência:** 1000 `Computed` lidos uma vez e descartados sem `dispose()` foram todos recomputados quando o sinal mudou (`recomputes = 1000`). `_invalidate()` apenas marca sujo; `removeObserver` não solta as dependências ao sair o último observer.

**Impacto:** instâncias abandonadas ficam retidas pelo sinal fonte e consomem CPU a cada mudança.

**Mitigação:** contagem de referências. Quando sai o último observer, o `Computed` chama `_unsubscribeAll()` e volta a avaliar de forma lazy na próxima leitura.

**Critérios de conclusão:**

- Computed sem observadores não fica no conjunto de observers da fonte.
- Leitura posterior continua correta (recomputa sob demanda).
- Teste de contagem de recomputações após descarte implícito.

### Ordem sugerida

1. D-14 e D-15: correções pequenas e sem quebra de API.
2. D-07 + D-16, juntos, por tocarem `kortex_effect.dart`.
3. D-13 + D-17, juntos, como redesenho push-pull (UC próprio no plano).

### Limites desta sessão

- Só `kortex_state` foi analisado. Os demais itens (D-06, D-08, D-10, D-11, D-12) não foram verificados.
- O D-07 e o D-03 não foram reproduzidos nem confirmados nesta sessão.
- As sondas foram feitas num único isolate; concorrência real entre isolates não foi avaliada.


## Encerramento (2026-12-11)

Todos os 17 débitos (`D-01` a `D-17`) foram mitigados e verificados nos épicos `EPIC15` a `EPIC21`:

- `D-01`, `D-03`, `D-04`, `D-05`, `D-06`, `D-08`, `D-10`, `D-11`, `D-12`: encerrados entre `EPIC15` e `EPIC17`.
- `D-07`, `D-13`–`D-17`: encerrados na `EPIC19` (`604e6c0`, `81e1032`, `7d8c4ff`, `05e2c3e`, `027621c`).
- `D-02`, `D-09`: encerrados na `EPIC20` (`9309ee4`, `834ae7c`).
