# kortex_core

Core patterns (`IResult`, `IUseCase`), `Money`, `Logger`, `SecretCipher`, `Debouncer`, `AsyncCache`, `AsyncLock`, `StateMachine`, `Specification`, `PageResult`, `UserSession`, and validators — without `http` or `sqflite`.

## When to use / When NOT to use
- **When to use**: domain, use cases, `IResult`, `Money`, logging, and shared utilities.
- **When NOT to use**: do not use `SecretCipher` (deprecated) for critical production secrets (legacy AES-CFB64 without AEAD/salt).
