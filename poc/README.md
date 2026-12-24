# POC — Kortex

App de demonstração do pacote `kortex` usando apenas a API pública
(`package:kortex/kortex.dart`), organizado no layout VSA do Oráculo
(`app/`, `core/`, `modules/<contexto>/{data,domain,features,ui}` quando
aplicável — `session/` é enxuto):

- Domínio puro em Dart: `Task`/`Category`, `Visit`, `Client` e `SessionUser`,
  com VOs validados (`TaskTitle`, `CategoryName`, `CategoryColor`,
  `VisitTitle`, `ScheduledAt`) e `AppResult<T>` selado — nenhuma exceção para
  falha esperada;
- Ports (`ITaskRepository`, `ICategoryRepository`, `IVisitRepository`,
  `IClientRepository`, `ISessionProvider`) + adapters em memória;
- Casos de uso em commands/queries/usecases, agregados por fachadas de
  presentation: `tasks_features.dart` (tasks), `VisitsListUseCases` /
  `AgendaUseCases` (visits) e `ClientsListUseCases` (clientes);
- Páginas `StatelessWidget` (`IKortexPage`) com `KortexWatch`, `KortexListener`
  e estados assíncronos (`IKortexAsyncState` / `KortexResource`); controllers
  `IKortexController` (com `KortexErrorMixin` em `ClientsListController`,
  `TasksController` e `VisitsController`) e `KortexCommand` em
  `VisitsController` para travar ações de duplo clique.

## Estrutura

```text
poc/lib/
├── main.dart                 # entrada fina: delega a AppBootstrap.run()
├── app/                      # bootstrap, shell, composition roots, rotas e tema
│   ├── app_bootstrap.dart
│   ├── app_shell.dart
│   ├── tasks_app.dart
│   ├── visits_app.dart
│   ├── routes/
│   └── themes/
├── core/
│   ├── core.dart             # barrel estratégico do core
│   ├── result.dart
│   └── ui/
└── modules/
    ├── session/
    ├── clients/
    ├── visits/
    └── tasks/
```

### `app/`

- `app_bootstrap.dart`: composition root e sequência de inicialização
  (logging, tratamento de erros e `runApp`); `main.dart` apenas chama
  `AppBootstrap.run()`;
- `app_shell.dart`: shell com `NavigationBar` + `IndexedStack` nas áreas
  Visitas, Agenda e Clientes;
- `visits_app.dart` e `tasks_app.dart`: montam o `KortexScope` de cada app
  (stores em memória, fachadas de casos de uso e controllers);
- `routes/`: `AppRouter`/`AppRoutes` com `KortexRouter` e as rotas nomeadas;
- `themes/`: `AppTheme` centralizado.

### `core/`

- `core.dart`: barrel estratégico expondo `result.dart` e os helpers de UI de
  erro (`error_feedback_mixin.dart`, `error_snackbar_listener.dart`);
- `result.dart`: `AppResult<T>` (baseado em `IResult`) e `AppFailure`.

### Módulos

- `session/`: `SessionUser`, `ISessionProvider` e adapter em memória;
- `clients/`: domínio, `data/`, `features/` (`usecases/` e
  `presentation/list_clients/`); sem `.index.dart` (imports concretos);
- `visits/`: domínio, `data/`, `visits_context.dart` (composition root de
  providers) e `features/` com `usecases/*` e `presentation/`
  (`list_visits/*` com Visitas e `agenda/*` com Agenda);
- `tasks/`: domínio, `data/`, `features/` (`tasks_features.dart`, `commands/`,
  `queries/`) e `ui/` (Tasks, controller e widgets).

### Imports e fronteiras

O único barrel interno é `core/core.dart`. Os pacotes externos do workspace
são consumidos pelos seus entrypoints públicos (`package:kortex/kortex.dart`,
`package:kortex_lib/kortex_lib.dart`, `package:kortex_router/kortex_router.dart`
e `package:kortex_persist/kortex_persist.dart`). Dentro de cada módulo, as
fachadas `tasks_features.dart` (tasks), `VisitsListUseCases`/`AgendaUseCases`
(visits, em `features/presentation/*`) e `ClientsListUseCases` (clientes, em
`features/presentation/list_clients/`) são o ponto de entrada dos casos de uso
para a UI. Os demais imports são diretos entre arquivos, sem barrels por pasta.

## Comandos

```sh
flutter pub get
flutter analyze
flutter test
flutter run
```
