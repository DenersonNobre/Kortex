# kortex_cli

CLI em Dart puro para gerar a estrutura canônica de apps e módulos Kortex (**Kortex-first**: `kortex_lib`, `KortexRouter`/`kortex_router`, `KortexScope`, `IKortexController`, `KortexWatch`, rotas declarativas e testes).

## Instalação

```powershell
dart pub global activate kortex_cli
```

Ou execute diretamente a partir do monorepo:

```powershell
dart run packages/kortex_cli/bin/kortex.dart help
```

## Comandos

| Comando | Descrição |
| --- | --- |
| `kortex create <app_name>` | Cria a estrutura base do app em `<app_name>/` |
| `kortex module <module_name>` | Cria uma fatia vertical completa em `lib/modules/<module_name>/` |
| `kortex page <module_name> <page>` | Adiciona `<page>_page.dart` + `<page>_controller.dart` em `lib/modules/<module_name>/ui/` |
| `kortex help` | Exibe a ajuda dos comandos |

## Estrutura gerada

### `kortex create meu_app`

```text
meu_app/
├── pubspec.yaml                  # Dependência base: kortex_lib
├── lib/
│   ├── main.dart
│   ├── app/
│   │   ├── app.dart              # MaterialApp.router + KortexRouter
│   │   └── routes/
│   │       ├── app_routes.dart
│   │       └── app_router.dart   # KortexRouter + KortexRoute
│   ├── core/
│   └── modules/
└── test/
    └── widget_test.dart
```

### `kortex module work_orders`

```text
lib/modules/work_orders/
├── domain/
├── data/
├── features/
└── ui/
    ├── work_orders_controller.dart   # IKortexController + autoDispose
    ├── work_orders_page.dart         # StatelessWidget + KortexWatch
    └── work_orders_routes.dart       # KortexRoute + KortexScope
test/modules/work_orders/
└── work_orders_controller_test.dart
```

### `kortex page work_orders detail`

Gera `detail_page.dart` (`StatelessWidget`) e `detail_controller.dart` (`IKortexController`) dentro de `lib/modules/work_orders/ui/`.

## Exit codes

| Code | Meaning |
| :--- | :--- |
| `0` | Success. |
| `64` | Usage error: invalid command, missing arguments, path traversal attempt, or invalid name. |
| `74` | I/O error: existing target without `--force`, or failure while writing generated files. |

## `--force` and name restrictions

By default, the commands **never** overwrite existing files: a pre-flight check fails the command with exit code `74` before touching the disk. Pass `--force` to allow overwriting.

Names and path segments are validated against `[a-zA-Z0-9_-]+` and resolved paths must stay **inside** the target root (segments containing `..`, absolute paths, and out-of-root writes are rejected). This makes the generated tree safe even with untrusted arguments.
