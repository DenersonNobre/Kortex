## Unreleased

- **Data integrity (UC-17.01):** `SupabasePostgrestAdapter.fetchUpdatedSince` now reads in deterministic `(updated_at, id)` order and paginates with inclusive `range()` windows, advancing by the number of rows actually returned (safe when a server-side cap is smaller than `pageSize`). An empty page ends the pull.
- **Cursor contract (UC-17.01):** `SupabaseIncrementalSync.pull` uses a composite cursor (`updated_at`, `id`), persists the cursor only after all pages are applied successfully, and suppresses replay of rows at or before the saved cursor boundary.
- **Failure contract (UC-17.01):** pull failures are surfaced as `IResult`/`IFailure` (no raw exception path) and the previous cursor is preserved.
- **Known limitation (offset pagination):** pages are not a snapshot. If a row already delivered is changed or deleted during a pull, offset drift can skip a row; a skipped row sits before the saved cursor and is not re-fetched automatically. Mitigation: idempotent upserts and a full resync (reset cursor) when drift is suspected. Follow-up: keyset pagination by `(updated_at, id)` (UC-17.05).

## 0.1.1

- Translate package documentation (`README.md`, `CHANGELOG.md`, and `pubspec.yaml` description) to English.

## 0.1.0

- Standardized `kortex_supabase` package with `kortex_core`, `lib/supabase/` structure, example, and tests.
- Documentation and `pub.dev` readiness for `SupabaseBootstrap`, `SupabaseAuthAdapter`, `SupabasePostgrestAdapter`, and `SupabaseIncrementalSync`.
