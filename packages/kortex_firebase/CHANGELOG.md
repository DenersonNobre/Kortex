## 0.2.0

- **Failure semantics (UC-17.03):** `IFirestoreDataSource.guard` preserves typed `IFailure` (type/code/cause) instead of rewrapping; raw `FirebaseException` becomes `InfrastructureFailure` carrying the original exception as cause; unexpected errors become `UnexpectedFailure` preserving error and stack trace. Adapter `String` failures are mapped to `InfrastructureFailure` with the original message as cause (no adapter API break).
- **Input validation (UC-17.03):** missing/empty `id` on `create`/`readById`/`update`/`delete` returns `ValidationFailure` and never reaches Firestore.
- **Native query delegation (UC-17.03):** `readAll` delegates `where` (including `id` via `FieldPath.documentId` and `null` via `isNull`) and `limit(skip+take)` to Firestore, then applies residual `skip`/`take` in memory. `take == 0` performs no read.
- **Cursor pagination (UC-17.06):** `Paginate.cursor` (opaque, agnostic) is supported by `FirestoreAdapter.fetchAll`/`FirestoreCrudDataSource.readAll` as `startAfter` (String doc id -> `orderBy(documentId).startAfter([id])`; `List<Object?>` forwarded). When cursor is present, in-memory skip is not applied; `take` is used as native limit.
- **Known limitations (recorded):** negative `Paginate` values remain ignored (preserved behavior); `update` on a non-existent id creates the document (`set` + `merge:true`) — semantics pending; typed adapter failures (`String` → `IFailure`) deferred to EPIC18 (breaking change).

## 0.1.1

- Translate package documentation (`README.md`, `CHANGELOG.md`, and `pubspec.yaml` description) to English.

## 0.1.0

- Standardized `kortex_firebase` package with `kortex_core`, `lib/src/` structure, example, and unit tests.
- Documentation and `pub.dev` readiness for `FirebaseBootstrap`, `FirebaseAuthAdapter`, `FirestoreAdapter`, and `FirebaseIncrementalSync`.
