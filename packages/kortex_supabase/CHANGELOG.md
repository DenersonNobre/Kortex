## 0.2.0

- **Data integrity (UC-17.01):** `SupabasePostgrestAdapter.fetchUpdatedSince` now reads in deterministic `(updated_at, id)` order and paginates by keyset (`(updated_at, id)`) with `limit(pageSize)`, advancing after the last row actually returned (safe when a server-side cap is smaller than `pageSize`). An empty page ends the pull.
- **Cursor contract (UC-17.01):** `SupabaseIncrementalSync.pull` uses a composite cursor (`updated_at`, `id`), persists the cursor only after all pages are applied successfully, and suppresses replay of rows at or before the saved cursor boundary.
- **Failure contract (UC-17.01):** pull failures are surfaced as `IResult`/`IFailure` (no raw exception path) and the previous cursor is preserved.
- **Keyset pagination (UC-17.05):** removed offset-based pagination to eliminate offset drift. Pages now use a keyset predicate after the last `(updated_at, id)` seen, so rows deleted/changed between pages are not skipped; ties on `updated_at` remain stable via `id`.

## 0.1.1

- Translate package documentation (`README.md`, `CHANGELOG.md`, and `pubspec.yaml` description) to English.

## 0.1.0

- Standardized `kortex_supabase` package with `kortex_core`, `lib/supabase/` structure, example, and tests.
- Documentation and `pub.dev` readiness for `SupabaseBootstrap`, `SupabaseAuthAdapter`, `SupabasePostgrestAdapter`, and `SupabaseIncrementalSync`.
