# Diagnóstico completo do Kortex — 2026-12-25

## Escopo e limites da evidência

Auditoria estática do monorepo: documentação de produto, arquitetura e governança; manifests e workflows; código relacionado a segurança, concorrência, ciclo de vida, integração HTTP/sync e CLI. O checkout começou limpo em `main` e terminou limpo em `575aa561670b18e8247ae20b6f612d3dd6289b45`, igual a `origin/main`.

**Conclusão de evidência:** não foi reproduzida vulnerabilidade explorável nem memory leak. A matriz completa de análise e testes não terminou; portanto, este relatório não declara build ou suíte verdes. Durante a tentativa, quatro `example/pubspec.lock` foram alterados por resolução de dependências. Como o status inicial estava limpo, somente esses quatro arquivos foram restaurados e o status final foi confirmado limpo.

## Resumo executivo

1. Há deriva de estado entre `CHECKPOINT.md`, `UC-CURRENT.md` e o HEAD real.
2. O PRD descreve um produto menor que o monorepo atual e contradiz manifests quanto a dependências em `kortex_core`.
3. `SecretCipher` é uma API pública de cifra legada, sem autenticação AEAD; o código e o README avisam contra seu uso para proteção de produção, mas a API continua exportada.
4. A versão Flutter efetivamente resolvida no PATH foi 3.50.3, enquanto `.puro.json` indica `v3-47-6` e ambos os workflows pinam 3.47.6.
5. A CI cobre analyze/test dos pacotes, mas não publica cobertura com limiar e testa somente o exemplo de `kortex_state`. O PRD promete 100% dos cenários críticos sem métrica operacional.
6. Foram identificadas melhorias de controles de cadeia de dependências e de evidência de lifecycle. Nenhuma delas prova, por si só, a presença de CVE ou leak.

## Achados por criticidade

### P1 — Estado canônico e continuidade divergentes

**[FATO | confiança alta]** `CHECKPOINT.md` indica `617cfad` e push pendente; `docs/plan/state/UC-CURRENT.md` aponta `899b47b`; o checkout e `origin/main` estão em `575aa561670b18e8247ae20b6f612d3dd6289b45`. Os documentos também têm datas diferentes para o estado declarado.

**Impacto:** quem retoma trabalho pode agir sobre uma fatia ou estado de release já superado, ou repetir trabalho concluído.

**Mitigação:** atualizar ambos para a mesma fonte de verdade. Preferencialmente, retirar status mutável de commit/push do checkpoint e mantê-lo como ponteiro; alternativamente, adicionar um gate que compare o HEAD registrado ao checkout.

Referências: [CHECKPOINT.md](../../CHECKPOINT.md), [UC-CURRENT.md](../plan/state/UC-CURRENT.md). HEAD local e remoto foram verificados com `git rev-parse`.

### P1 — API criptográfica legada com risco de uso indevido

**[FATO | confiança alta]** `packages/kortex_core/lib/core/security/secret_cipher.dart` deriva a chave com SHA-256 seguido de MD5, sem KDF com salt, e usa AES-CFB64 sem autenticação. O arquivo declara que a implementação não serve para segredos críticos em produção. `SecretCipher` é exportada pelo barrel `kortex_core` e é listada no README. A busca não encontrou uso dessa API fora do próprio pacote, testes e documentação.

**[INFERÊNCIA | confiança média]** A principal exposição observada é consumidores interpretarem a API pública como criptografia de produção, apesar do aviso.

**Mitigação:** verificar consumidores antes de decidir compatibilidade. Se não houver uso externo a preservar, remover a API. Se houver, marcar como deprecated e oferecer migração para uma porta de criptografia autenticada, com gestão de chave explícita e implementação baseada em biblioteca criptográfica mantida. Não substituir por criptografia caseira.

Referências: [SecretCipher](../../packages/kortex_core/lib/core/security/secret_cipher.dart), [exports de core](../../packages/kortex_core/lib/core/core.dart), [README de core](../../packages/kortex_core/README.md).

### P1 — Escopo do PRD e dependências não representam o workspace atual

**[FATO | confiança alta]** O PRD marca roteador e CLI fora do escopo, mas o workspace contém `kortex_router` e `kortex_cli`, com épicos no plano marcados como concluídos. O PRD também inclui `kortex_core` entre os pacotes com zero dependências externas, mas o manifest de core declara `crypto` e `encrypt`. As instruções atuais do projeto explicitam a restrição de zero dependências em `kortex_state`, não em `kortex_core`.

**Impacto:** requisitos e contratos de arquitetura ficam ambíguos para revisão, release e novos consumidores.

**Mitigação:** revisar o PRD para refletir o escopo atual e decidir formalmente se `kortex_core` pode ter dependências externas. Se não puder, mover a funcionalidade criptográfica para um adaptador/pacote opcional; se puder, limitar a promessa de zero-deps ao conjunto real de pacotes.

Referências: [PRD — RNF e não objetivos](../product/PRD.md), [manifest de core](../../packages/kortex_core/pubspec.yaml), [plano mestre](../plan/README.md).

### P2 — Drift de SDK entre PATH, Puro e CI

**[FATO | confiança alta]** `.puro.json` registra `v3-47-6`. O comando `flutter` resolvido pelo shell veio de `A:\ferramentas\puro\envs\default\flutter\bin\flutter.bat` e reportou Flutter 3.50.3 / Dart 3.14.3. GitHub e Gitea CI declaram Flutter 3.47.6. A tentativa de executar diretamente `envs\v3-47-6\flutter\bin\flutter.bat --version` não retornou saída e foi interrompida; a causa não foi determinada.

**Impacto:** um resultado local pode diferir do gate de CI e mascarar regressões de SDK.

**Mitigação:** alinhar resolução do shell/editor ao ambiente Puro do repo; validar e registrar a versão antes de cada gate; não tratar resultados de 3.50.x como equivalentes aos de 3.47.6.

Referências: [.puro.json](../../.puro.json), [CI GitHub](../../.github/workflows/ci.yml), [CI Gitea](../../.gitea/workflows/ci.yml).

### P2 — Cobertura funcional e lifecycle sem métrica completa

**[FATO | confiança alta]** Os workflows executam format, analyze e test nos pacotes e na POC. Só o exemplo de `kortex_state` recebe `pub get`, analyze e test dedicados. Não há etapa `--coverage`, artefato de cobertura ou limiar. O PRD declara 100% dos cenários críticos sem definir um relatório verificável.

O levantamento de QA encontrou 152 arquivos Dart em árvores `test/` e 10 arquivos `flutter_test_config.dart`. `kortex_forms` não possui configuração/dependência de leak tracker, embora `KortexForm` e `KortexField` detenham sinais e implementem descarte. Isso é lacuna de evidência; não foi reproduzido vazamento. `kortex_l10n` também não tem gate, com menor relevância para lifecycle.

**Mitigação:** declarar cenários críticos por pacote e gerar cobertura sob um threshold acordado. Acrescentar testes explícitos de ownership/dispose em forms; incluir exemplos na CI quando forem parte do contrato de publicação. Aplicar leak tracking somente onde haja recursos com lifecycle relevante.

Referências: [workflow GitHub](../../.github/workflows/ci.yml), [PRD — métricas](../product/PRD.md), [kortex_forms manifest](../../packages/kortex_forms/pubspec.yaml), [KortexForm](../../packages/kortex_forms/lib/src/kortex_form.dart).

### P2 — Controles de cadeia e dependências de teste

**[FATO | confiança alta]** `kortex_core`, `kortex_persist`, `kortex_firebase`, `kortex_rest`, `kortex_sqlite`, `kortex_supabase` e `kortex_widgets` declaram `leak_tracker_flutter_testing: any`. Os workflows não mostram etapa de auditoria de CVEs/licenças nem `permissions` mínimos explícitos no GitHub; actions são referenciadas por tags (`@v4`, `@v2`).

**Limite:** não foi identificada CVE específica; ausência de scanner é ausência de controle, não prova de dependência vulnerável.

**Mitigação:** fixar versões compatíveis dos test tools; declarar permissões somente de leitura para jobs sem escrita; fixar actions por SHA e adicionar auditoria recorrente de advisories/licenças com exceções documentadas.

Referências: [manifest de core](../../packages/kortex_core/pubspec.yaml), [manifest de persist](../../packages/kortex_persist/pubspec.yaml), [manifest de Firebase](../../packages/kortex_firebase/pubspec.yaml), [manifest REST](../../packages/kortex_rest/pubspec.yaml), [manifest SQLite](../../packages/kortex_sqlite/pubspec.yaml), [manifest Supabase](../../packages/kortex_supabase/pubspec.yaml), [manifest de widgets](../../packages/kortex_widgets/pubspec.yaml), [CI GitHub](../../.github/workflows/ci.yml), [CI Gitea](../../.gitea/workflows/ci.yml).

### P2 — Idioma e convenção nominal em API pública

**[FATO | confiança alta]** O README de `kortex_core` contém seções em português e arquivos públicos, incluindo `secret_cipher.dart`, têm comentários/docstrings em português. As instruções do projeto determinam inglês nos artefatos publicados e prefixo `Kortex` para classes concretas, salvo exceções listadas; `SecretCipher` não aparece na lista de exceções.

**Mitigação:** revisar os READMEs e comentários de todos os pacotes publicáveis; automatizar um gate para idioma e convenção de nomes. Tratar a renomeação da classe com estratégia SemVer, preservando alias temporário se necessário.

Referências: [README de core](../../packages/kortex_core/README.md), [SecretCipher](../../packages/kortex_core/lib/core/security/secret_cipher.dart), [instruções de nomenclatura](../../AGENTS.md).

### P3 — Melhorias de custo e observabilidade assíncrona

- **[FATO | confiança alta]** `AsyncCache` não implementa single-flight e pode iniciar várias cargas em cache miss concorrente. O contrato documenta essa escolha. **Ação:** medir impacto; se necessário, oferecer coalescência opcional com regras explícitas para erro e invalidation. [código](../../packages/kortex_core/lib/core/patterns/async_cache.dart)
- **[FATO | confiança alta]** `fetchUpdatedSincePages` permite processamento paginado, mas `fetchUpdatedSince` acumula todas as páginas em memória antes de retornar. **Ação:** preferir a API paginada em datasets grandes e medir pico de memória antes de ampliar a API. [código](../../packages/kortex_supabase/lib/src/supabase_postgrest_adapter.dart)
- **[INFERÊNCIA | confiança média]** `KortexStreamResource` chama `subscription.cancel()` por `unawaited`; se um `onCancel` devolver Future com erro, não há canal síncrono para relatar a falha ao chamador. Não foi demonstrado leak. **Ação:** definir o contrato de erros de cleanup e cobrir a condição em teste. [código](../../packages/kortex_state/lib/src/reactive/kortex_stream_resource.dart)
- **[FATO | confiança alta]** O timeout do REST usa `Future.timeout`; a própria documentação informa que isso interrompe a espera do chamador, mas não cancela o transporte HTTP. **Ação:** manter o contrato explícito e avaliar transporte cancelável para casos em que cancelar o trabalho seja requisito. [código](../../packages/kortex_rest/lib/rest/src/client.dart)

Não recomendo micro-otimizações gerais sem benchmark. O núcleo já usa primitivas Dart 3, sinais tipados, fila/deduplicação de efeitos e paginação por callback. Medir custo de rebuild, alocação e dispatch antes de alterar essas estruturas.

## Riscos antigos revalidados

**[FATO | confiança alta, por inspeção estática]** Alguns riscos registrados antes não se repetem no código atual:

- `AsyncCache` usa geração monotônica para impedir que uma carga invalidada repovoe o valor;
- timeout REST documenta o limite real de cancelamento;
- pull Supabase usa keyset pagination por `(updated_at, id)`;
- CLI confere contenção de caminho e rejeita segmentos com symlink/junction.

Esses itens não foram confirmados por execução da suíte nesta auditoria.

## Plano de mitigação recomendado

1. **Imediato:** reconciliar `CHECKPOINT.md` e `UC-CURRENT.md`; registrar o estado canônico e remover duplicação temporal.
2. **Antes de promover API criptográfica:** auditar consumidores de `SecretCipher`; deprecar/remover ou migrar para solução AEAD mantida.
3. **Próxima revisão de produto:** alinhar PRD ao workspace real, às dependências aceitas e aos pacotes existentes.
4. **Próximo gate técnico:** corrigir o SDK resolvido no shell e executar matriz completa com a versão da CI, registrando logs por pacote.
5. **Qualidade:** definir cenário/cobertura por pacote, testar exemplos relevantes e fechar lifecycle/leak tests de forms.
6. **Cadeia:** fixar test tools e actions, aplicar permissões mínimas e automatizar auditoria de advisories/licenças.
7. **Otimização:** priorizar benchmarks para single-flight, paginação/memória e dispatch; otimizar apenas gargalos medidos.

## Registro final de evidência

- **[Leitura]** documentos canônicos, plano/épicos, manifests, workflows e código dos pontos listados acima.
- **[Verificação]** detector identificou Flutter/Dart; `flutter --version` via PATH retornou 3.50.3; início e fim da auditoria confirmaram checkout limpo em `main` igual a `origin/main`.
- **[Confirmação]** a matriz analyze/test foi interrompida antes de emitir resultado completo; não há aprovação de build/test nesta auditoria. Os quatro lockfiles alterados incidentalmente foram restaurados e o status final ficou limpo.
