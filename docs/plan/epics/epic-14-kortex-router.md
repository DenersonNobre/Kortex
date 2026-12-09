# Épico 14: `kortex_router` — Adaptador Opcional sobre `go_router`

## Metadados

| Atributo | Valor |
| :--- | :--- |
| **Identificador** | `EPIC14` |
| **Dependências Diretas** | `EPIC13` |
| **Prioridade** | Alta |
| **Responsável (Arquiteto)** | Denerson Nobre |
| **Status Atual** | `Concluído` |
| **Referência da Proposta** | [docs/product/PROPOSTA_KORTEX_ROUTER.md](../../docs/product/PROPOSTA_KORTEX_ROUTER.md) |
| **Referência da SPEC** | [docs/architecture/SPEC.md](../../docs/architecture/SPEC.md) |

---

## 1. Objetivo de Negócio & Escopo

Entregar o pacote adaptador opcional `packages/kortex_router` sobre `go_router`, integrando reatividade (`toListenable()`), `KortexScope` por entrada/branch e guards puros tri-state, sem violar a fronteira de zero dependências externas de `kortex_state` / `kortex_core` (`INV-05`/`INV-06`).

- **Incluso**:
  - Fase 0: Matriz mínima Flutter/Dart + `go_router` e PoC de identidade de `KortexScope` (push duplicado, replace, restore, rebuild, branch).
  - Fase 1 (MVP): `KortexRouter`, `KortexRoute`, `IKortexGuard`, `KortexRouteContext`, `KortexDisposeBag` privado, extensions compiláveis e verificação de memory leaks (`leak_tracker`).
  - Fase 2: `KortexShellRoute` (scope por branch) e telemetria opt-in (`onTraceEvent` com schema allowlist).
  - Fase 3: Documentação pública 100% em inglês, `example/`, `flutter analyze` zero warnings e `dart pub publish --dry-run`.
- **Não Incluso / Fora do Escopo**:
  - Alterar `kortex_state` para depender de `go_router` ou de pacotes externos.
  - Telemetria automática por padrão, persistência/transporte de logs ou sanitização heurística de URI.
  - Exposição de `pageKey` como contrato público no MVP ou helper inválido (`popRouteSafe`).

---

## 2. Matriz de Casos de Uso (Feature Matrix)

| ID do Caso de Uso | Título do Caso de Uso | Fase | Dependências Internas | Status |
| :--- | :--- | :---: | :--- | :---: |
| **UC-14.01** | Spike & Matriz SDK/`go_router` + Identidade de `KortexScope` | Fase 0 | Nenhuma | `Concluído` |
| **UC-14.02** | Scaffold `kortex_router` + `KortexDisposeBag` & Ownership de `Listenable` | Fase 1 | `UC-14.01` | `Concluído` |
| **UC-14.03** | `KortexRouteContext`, `IKortexGuard` Tri-State & Tratamento de Erros | Fase 1 | `UC-14.02` | `Concluído` |
| **UC-14.04** | `KortexRouter`, `KortexRoute`, Extensions & Memory Leak Gate | Fase 1 | `UC-14.03` | `Concluído` |
| **UC-14.05** | `KortexShellRoute` (Scope por Branch) & Telemetria Opt-in Allowlist | Fase 2 | `UC-14.04` | `Concluído` |
| **UC-14.06** | Docs EN (`pub.dev`), `example/` & `dart pub publish --dry-run` | Fase 3 | `UC-14.05` | `Concluído` |

---

## 3. Definição de Pronto (DoD) do Épico

- [x] Todos os Casos de Uso (`UC-14.01..UC-14.06`) implementados e verdes.
- [x] `kortex_state` permanece com zero dependências externas (`pubspec.yaml` apenas com `flutter: sdk: flutter`).
- [x] `flutter test` (incluindo `leak_tracker_flutter_testing`) passando 100% sem memory leaks.
- [x] `flutter analyze` encerrando com `No issues found!` em todo o monorepo.
- [x] `dart pub publish --dry-run` verde em `packages/kortex_router` com artefatos públicos 100% em inglês.
- [x] `docs/plan/README.md` e este épico atualizados para `Concluído`.

---

## 4. Casos de Uso Atômicos (Fatias de Execução para Agentes)

---

### Caso de Uso UC-14.01 — Spike & Matriz SDK/`go_router` + Identidade de `KortexScope` (Fase 0)

* **Identificador**: `UC-14.01`
* **Status**: `Concluído`
* **Gate DoR**: `tools/bin/claims claim -path . -slice UC-14.01 -owner <agente> -paths docs/product/PROPOSTA_KORTEX_ROUTER.md`
* **Gate DoD**: `tools/bin/claims release -path . -slice UC-14.01`

#### Narrativa (User Story)
- **Como** arquiteto do Kortex
- **Eu quero** validar em runtime a versão mínima de `go_router` e o comportamento de identidade de entradas/branches
- **Para que** o contrato de `KortexScope` por entrada seja baseado em evidência antes de congelar a API do MVP

#### Critérios de Aceitação (Gherkin Executável)

```gherkin
Esquema do Cenário: Validação de identidade de entrada no go_router
  Dado uma árvore com GoRouter na versão mínima da matriz suportada
  Quando ocorre a operação <operacao> na pilha de rotas
  Então o escopo associado comporta-se conforme <resultado_esperado>

  Exemplos:
    | operacao | resultado_esperado |
    | push duplicado da mesma rota | duas instâncias independentes de scope criadas e descartadas isoladamente |
    | replace / pushReplacement | scope anterior descartado e novo scope criado |
    | rebuild do widget pai | instância do scope preservada sem reinicialização |
```

#### Tarefas Técnicas
0. `TASK-00 (DoR)`: Obter claim atômico da fatia `UC-14.01`.
1. `TASK-01`: Definir faixa mínima Flutter/Dart + constraint de `go_router` na matriz do projeto.
2. `TASK-02`: Executar PoC/spike validando push duplicado, replace, restore, rebuild e troca de branch (sem expor `pageKey` como contrato público).
3. `TASK-FINAL (DoD)`: Registrar achados em `LEARNINGS.md` e liberar claim.

---

### Caso de Uso UC-14.02 — Scaffold `kortex_router` + `KortexDisposeBag` & Ownership de `Listenable` (Fase 1)

* **Identificador**: `UC-14.02`
* **Status**: `Concluído`
* **Gate DoR**: `tools/bin/claims claim -path . -slice UC-14.02 -owner <agente> -paths packages/kortex_router/`
* **Gate DoD**: `tools/bin/claims release -path . -slice UC-14.02`

#### Narrativa (User Story)
- **Como** desenvolvedor usando `kortex_router`
- **Eu quero** que bridges `toListenable()` criados pelo router sejam descartados automaticamente sem nunca descartar `Listenable` externo emprestado
- **Para que** não ocorram memory leaks nem invalidação de listeners compartilhados pelo app

#### Critérios de Aceitação (Gherkin Executável)

```gherkin
Esquema do Cenário: Ownership e descarte determinístico de Listenables
  Dado um KortexRouter configurado com <tipo_listenable>
  Quando KortexRouter.dispose() é invocado <vezes>
  Então o estado dos recursos segue <resultado>

  Exemplos:
    | tipo_listenable | vezes | resultado |
    | bridge próprio via toListenable() | 1 vez | bridge descartado exatamente uma vez |
    | Listenable externo emprestado | 1 vez | Listenable externo permanece ativo e não descartado |
    | bridge próprio via toListenable() | 2 vezes | operação idempotente sem exceção |
```

#### Tarefas Técnicas
0. `TASK-00 (DoR)`: Obter claim atômico da fatia `UC-14.02`.
1. `TASK-01`: Criar `packages/kortex_router/pubspec.yaml` (dependendo de `kortex_state` e `go_router`) e registrar no workspace raiz.
2. `TASK-02`: Implementar `KortexDisposeBag` privado e testes TDD (Red-Before-Green) de ownership/idempotência + `leak_tracker`.
3. `TASK-FINAL (DoD)`: Rodar `flutter analyze` e `flutter test`, commitar e liberar claim.

---

### Caso de Uso UC-14.03 — `KortexRouteContext`, `IKortexGuard` Tri-State & Tratamento de Erros (Fase 1)

* **Identificador**: `UC-14.03`
* **Status**: `Concluído`
* **Gate DoR**: `tools/bin/claims claim -path . -slice UC-14.03 -owner <agente> -paths packages/kortex_router/`
* **Gate DoD**: `tools/bin/claims release -path . -slice UC-14.03`

#### Narrativa (User Story)
- **Como** desenvolvedor configurando autenticação e proteção de rotas
- **Eu quero** guards puros, ordenados e compatíveis com estado tri-state (`loading` / `authenticated` / `unauthenticated`)
- **Para que** redirecionamentos sejam determinísticos, idempotentes e sem flashes indevidos para `/login`

#### Critérios de Aceitação (Gherkin Executável)

```gherkin
Esquema do Cenário: Avaliação de IKortexGuard tri-state e curto-circuito
  Dado uma cadeia de guards com AuthStatus <estado> na rota <rota_atual>
  Quando o router avalia o redirecionamento
  Então o destino retornado é <destino>

  Exemplos:
    | estado | rota_atual | destino |
    | AuthStatus.loading | /home | /splash |
    | AuthStatus.unauthenticated | /home | /login |
    | AuthStatus.authenticated | /login | /home |
```

#### Tarefas Técnicas
0. `TASK-00 (DoR)`: Obter claim atômico da fatia `UC-14.03`.
1. `TASK-01`: Implementar `KortexRouteContext` imutável e `IKortexGuard` (convenção `I-`, `INV-08`).
2. `TASK-02`: Implementar avaliação em cadeia com curto-circuito, mesma localização, `redirectLimit` e roteamento de falhas para `errorBuilder`.
3. `TASK-03`: Cobrir com testes unitários TDD (Red-Before-Green) e `leak_tracker`.
4. `TASK-FINAL (DoD)`: Rodar `flutter analyze` e `flutter test`, commitar e liberar claim.

---

### Caso de Uso UC-14.04 — `KortexRouter`, `KortexRoute`, Extensions & Memory Leak Gate (Fase 1)

* **Identificador**: `UC-14.04`
* **Status**: `Concluído`
* **Gate DoR**: `tools/bin/claims claim -path . -slice UC-14.04 -owner <agente> -paths packages/kortex_router/`
* **Gate DoD**: `tools/bin/claims release -path . -slice UC-14.04`

#### Narrativa (User Story)
- **Como** desenvolvedor Flutter usando Kortex
- **Eu quero** declarar rotas com `KortexRouter` e `KortexRoute` (com `KortexScope` por entrada) e navegar via extensions tipadas
- **Para que** cada rota tenha escopo isolado, ciclo de vida seguro e API idiomática sobre `go_router`

#### Critérios de Aceitação (Gherkin Executável)

```gherkin
Esquema do Cenário: Ciclo de vida de KortexRoute e navegação imperativa
  Dado um KortexRouter montado com rotas declarativas
  Quando o usuário executa <acao_navegacao>
  Então a pilha e o escopo respondem com <comportamento>

  Exemplos:
    | acao_navegacao | comportamento |
    | context.kortexPush<int>('/detail') e pop(42) | Future completa com 42 e scope da rota é descartado |
    | context.kortexGo('/other') | pilha substituída e scope anterior descartado |
    | rebuild do widget pai | scope da rota ativa permanece preservado |
```

#### Tarefas Técnicas
0. `TASK-00 (DoR)`: Obter claim atômico da fatia `UC-14.04`.
1. `TASK-01`: Implementar `KortexRouter`, `KortexRoute` e extensions compiláveis (`kortexGo`, `kortexPush<T>`, `kortexPop<T>`).
2. `TASK-02`: Garantir zero telemetria automática no MVP (`CA-05`) e testes de widget com `leak_tracker_flutter_testing`.
3. `TASK-FINAL (DoD)`: Rodar `flutter analyze` e `flutter test`, commitar e liberar claim.

---

### Caso de Uso UC-14.05 — `KortexShellRoute` (Scope por Branch) & Telemetria Opt-in Allowlist (Fase 2)

* **Identificador**: `UC-14.05`
* **Status**: `Concluído`
* **Gate DoR**: `tools/bin/claims claim -path . -slice UC-14.05 -owner <agente> -paths packages/kortex_router/`
* **Gate DoD**: `tools/bin/claims release -path . -slice UC-14.05`

#### Narrativa (User Story)
- **Como** desenvolvedor de apps com navegação em abas (`StatefulShellRoute`) e observabilidade controlada
- **Eu quero** escopo preservado por branch e telemetria opt-in via `onTraceEvent` com schema allowlist
- **Para que** cada aba mantenha seu estado isolado e nenhum dado sensível (URI/query/extra) vaze em logs

#### Critérios de Aceitação (Gherkin Executável)

```gherkin
Esquema do Cenário: Telemetria opt-in com schema allowlist
  Dado um KortexRouter com sink onTraceEvent <configuracao_sink>
  Quando ocorre uma transição para <rota> com query e extra
  Então a emissão de evento segue <resultado_telemetria>

  Exemplos:
    | configuracao_sink | rota | resultado_telemetria |
    | nulo (padrão) | /users/123?token=abc | nenhum evento emitido |
    | callback explícito | /users/123?token=abc | emite apenas routeTemplate e transitionType (sem query/extra) |
    | callback explícito em branch | /tab-a | emite routeTemplate do branch e transitionType |
```

#### Tarefas Técnicas
0. `TASK-00 (DoR)`: Obter claim atômico da fatia `UC-14.05`.
1. `TASK-01`: Implementar `KortexShellRoute` com `KortexScope` por branch.
2. `TASK-02`: Implementar `KortexRouterTraceEvent` (allowlist: `routeTemplate`, `transitionType`) e sink opt-in `onTraceEvent`.
3. `TASK-03`: Testes TDD + `leak_tracker` validando isolamento de branches e ausência de vazamento de URI/query/extra.
4. `TASK-FINAL (DoD)`: Rodar `flutter analyze` e `flutter test`, commitar e liberar claim.

---

### Caso de Uso UC-14.06 — Docs EN (`pub.dev`), `example/` & `dart pub publish --dry-run` (Fase 3)

* **Identificador**: `UC-14.06`
* **Status**: `Concluído`
* **Gate DoR**: `tools/bin/claims claim -path . -slice UC-14.06 -owner <agente> -paths packages/kortex_router/`
* **Gate DoD**: `tools/bin/claims release -path . -slice UC-14.06`

#### Narrativa (User Story)
- **Como** mantenedor do Kortex
- **Eu quero** publicar `kortex_router` no `pub.dev` com documentação 100% em inglês e `dry-run` verde
- **Para que** a comunidade possa adotar o adaptador com exemplos executáveis e qualidade de release

#### Critérios de Aceitação (Gherkin Executável)

```gherkin
Esquema do Cenário: Validação de pacote para publicação no pub.dev
  Dado o pacote packages/kortex_router pronto para release
  Quando executamos <comando_validacao>
  Então o resultado é <status_esperado>

  Exemplos:
    | comando_validacao | status_esperado |
    | flutter analyze | No issues found! (exit 0) |
    | flutter test | 100% verde sem memory leaks |
    | dart pub publish --dry-run | exit 0 sem warnings bloqueantes |
```

#### Tarefas Técnicas
0. `TASK-00 (DoR)`: Obter claim atômico da fatia `UC-14.06`.
1. `TASK-01`: Escrever `README.md`, `CHANGELOG.md`, `example/` e docstrings 100% em inglês.
2. `TASK-02`: Executar `flutter analyze`, `flutter test` e `dart pub publish --dry-run` em `packages/kortex_router/`.
3. `TASK-FINAL (DoD)`: Atualizar `docs/plan/README.md` e `EPIC14` para `Concluído`, commitar e liberar claim.
