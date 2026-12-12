String readmeTemplate(String appName) =>
    '''
# $appName

Aplicação Flutter estruturada com **Kortex** (`kortex_lib` + `kortex_lint`).

## Arquitetura em 3 camadas

```text
lib/
├── main.dart                     # Chama AppBootstrap.run(const App())
├── app/                          # Casca global (bootstrap, tema, rotas, AppController)
│   ├── app.dart                  # App extends KortexPage<AppController>
│   ├── app_bootstrap.dart        # ErrorBoundary, orientação e KortexScope raiz
│   ├── app_controller.dart       # Estado global (ex.: ThemeMode)
│   ├── routes/                   # AppRoutes + AppRouter (KortexRouter)
│   └── themes/                   # AppColors, AppTheme, light_theme, dark_theme
├── core/                         # Utilitários compartilhados (sem dependência de app/ ou modules/)
│   ├── core.dart                 # Barrel de exports do core
│   └── device/                   # Helpers de plataforma (ex.: device_orientation.dart)
└── modules/                      # Fatias verticais de negócio (não importam app/)
    └── home/
        ├── home_context.dart     # Composition root do módulo (KortexScope + HomeController)
        └── features/counter/     # HomeController + HomePage (KortexPage<HomeController>)
```

Regra de ouro das dependências:
- `core/` não importa `app/` nem `modules/`.
- `modules/` pode importar `core/`, mas **não** importa `app/` (comunicação para cima via callbacks/rotas).
- `app/` conecta `routes/`, `themes/`, `core/` e `modules/`.

## Comandos úteis

```powershell
flutter pub get
flutter analyze
flutter test
flutter run
```

Para criar um novo módulo ou feature com o `kortex_cli`:

```powershell
kortex module clientes
kortex feature clientes salvar_cliente
```
''';
