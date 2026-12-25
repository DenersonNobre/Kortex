# kortex

Umbrella barrel for [`kortex`](https://pub.dev/packages/kortex) applications, re-exporting the seven Kortex packages from a single import:

- **`kortex`**: reactive primitives (`KortexSignal`, `IKortexController`), scopes, and widgets.
- **`kortex_core`**: `Result`, `Failure`, `Logger`, `SecretCipher`, `Debouncer`, `AsyncCache`, `AsyncLock`, `StateMachine`, `Specification`, `PageResult`, `UserSession`, and validators.
- **`kortex_forms`**: form orchestration (`KortexForm`, `KortexField`, validators, credential helpers).
- **`kortex_rest`**: HTTP client, retry client, middleware, and REST datasource helpers.
- **`kortex_router`**: declarative routing (`KortexRouter`, `KortexRoute`, shell routes).
- **`kortex_sqlite`**: SQLite provider and migration helpers.
- **`kortex_widgets`**: BR input fields and the widget library (`AsyncImage`, `AsyncButton`, `NotifierBuilder`, and more).

## Usage

```dart
import 'package:kortex_state/kortex_state.dart';
```

## Política de Dependências & Fronteira de API

- **Fronteira estrita de exports**: apenas `lib/kortex.dart` re-exportando os 7 pacotes (`kortex`, `kortex_core`, `kortex_forms`, `kortex_rest`, `kortex_router`, `kortex_sqlite` e `kortex_widgets`); nenhuma outra lib é exportada.
- **Sem duplicação de núcleo**: `kortex` (umbrella) não duplica primitivas reativas nem de ciclo de vida de `kortex`.

## Quando usar / Quando NÃO usar

- **Quando usar**: protótipos e módulos que consomem o ecossistema Kortex inteiro e preferem um único import (`IResult`/`IUseCase`, `PageResult`, `KortexForm`, `KortexRouter`, widgets BR).
- **Quando NÃO usar**: apps com dependência enxuta — importe os pacotes específicos diretamente para não puxar dependências de plataforma não utilizadas; não usar `SecretCipher` para proteção de segredos críticos em produção (AES-CFB64 sem AEAD/salt).
