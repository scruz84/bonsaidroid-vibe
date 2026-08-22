# Development rules

Standing rules for changes to this codebase going forward, beyond what's
covered by code review on a case-by-case basis. This file exists to be
pasted/referenced as context in future chats about this codebase — if you're
an AI assistant or contributor picking up work here, treat each numbered
rule below as binding for the area it covers.

New rules get added here over time as they come up. Each one records when
it took effect and why, so old work isn't retroactively judged against a
rule that didn't exist yet.

---

## 1. Database backwards-compatibility

**Effective 2026-08-20.** From this point forward, every change to the data
model or the SQLite schema **must preserve backwards compatibility**:
existing installs with real, previously-stored data must open, read, and
write all of that data — plants, work logs, evolution photos — without data
loss, crashes, or silent corruption after upgrading to a new app version.
This applies to the on-device SQLite database *and* the JSON backup format.

### Scope

- `lib/data/models.dart` — `Plant`, `PlantWorkLog`, `PlantPhoto`: their
  fields, `toMap()`/`fromMap()` (SQLite row (de)serialization), and
  `toJson()`/`fromJson()` (backup export/import).
- `lib/data/plant_database.dart` — `AppDatabase`'s SQLite schema and
  `onUpgrade` migration logic.
- The JSON backup format produced by `AppViewModel.exportBackup` and
  consumed by its import path — a backup made by an older app version must
  still import cleanly into a newer one.

### Rules

1. **Adding a field**: give it a safe default in three places — the SQL
   column (`DEFAULT` clause, or nullable), `fromMap()`/`fromJson()`
   (`as T? ?? default`), and the model constructor. A row or backup written
   before the field existed must still parse without throwing.
2. **Removing a field**: stop writing it, but keep parsing tolerant of maps
   that still contain it (old rows/backups will). Never repurpose a
   column/key name for a different meaning later.
3. **Renaming a field**: don't do a silent rename that orphans old data.
   Either keep reading the old key as a fallback, or add an explicit
   migration step that copies the value across and only then drops the old
   column/key.
4. **Changing a field's type or semantics** (e.g. a string enum becoming an
   int, a date format changing): needs an explicit conversion step for
   existing values, not just a parser that assumes the new shape going
   forward.
5. **SQL schema/version bumps** (`AppDatabase._open`'s `version` and
   `onUpgrade` in `lib/data/plant_database.dart`): migrations must be
   **additive and non-destructive** — `ALTER TABLE ... ADD COLUMN ...`
   style steps gated on `oldVersion`, applied in order. **Never** drop and
   recreate tables to "sync" the schema.
   - Historical note: versions 1–5 shipped with a destructive
     `DROP TABLE` + recreate `onUpgrade`, which silently wiped user data on
     every version bump. That has been fixed (see `onUpgrade`'s comment in
     `plant_database.dart`) — do not reintroduce that pattern.
6. **JSON backup format**: `toJson()`/`fromJson()` must keep importing
   backups made by older app versions. Missing keys should fall back to
   defaults, never throw.
7. **Every model/schema change must add or extend a backwards-compatibility
   test** proving old-shaped data still loads correctly — see
   `test/data/model_backwards_compat_test.dart`, which is the pattern to
   extend when adding a new field or column.

### When in doubt

If a change can't be made compatible without a real migration (e.g.
converting existing values to a new format), write the migration —
don't ship a model change that silently drops or misreads data for anyone
who installed the app before the change.

---

## 2. Telemetry/crash-reporting consent

**Effective 2026-08-20.** Crashlytics, Performance Monitoring, and Analytics
(`lib/services/telemetry_service.dart`) may **only** collect or send data
when the user has explicitly allowed it. There is no code path, present or
future, that may enable collection any other way — no default-on
initialization, no "send once then ask," no silently re-enabling on update.

### How consent is tracked

- `AppViewModel.hasSeenTelemetryPrompt` — false until the user has resolved
  the first-run consent dialog (`TelemetryConsentDialog`). While false,
  telemetry collection must stay off regardless of
  `isTelemetryEnabled`'s value.
- `AppViewModel.isTelemetryEnabled` — the user's actual on/off choice,
  defaulting to `true` (suggested, not assumed) but never acted on until
  `hasSeenTelemetryPrompt` is true.
- Actual sending only happens when **both** are true. `main()` computes this
  once at startup (before Crashlytics can queue anything) and
  `AppViewModel.completeTelemetryPrompt`/`setTelemetryEnabled` re-sync it
  every time either value changes.

### Rules

1. **Never call `FirebaseCrashlytics`/`FirebasePerformance`/`FirebaseAnalytics`
   directly** outside `TelemetryService` — it's the one place that's allowed
   to talk to Firebase, specifically so the consent gate can't be bypassed by
   a call site that forgets to check it. Log Analytics events via
   `TelemetryService.instance.logEvent(...)`.
2. **`TelemetryService.setCollectionEnabled(false)` must be the effective
   state on every fresh install and every first launch after this feature
   shipped**, until the user explicitly confirms the prompt. Don't change
   the prompt to default to "already answered" or skip it for any user
   segment.
3. **Firebase init failures must fail silently.** No real Firebase project
   is configured yet (see `lib/firebase_options.dart`'s setup comment) —
   `TelemetryService.initialize()` swallows that and leaves telemetry
   unavailable rather than crashing the app. Keep that contract even after a
   real project is wired in — a Firebase-side outage should never break the
   app.
4. **Any new telemetry-adjacent SDK** (remote config, etc.) added later must
   follow the same pattern: routed through `TelemetryService`, gated on the
   same two flags, no separate consent UI unless the data category genuinely
   differs from "performance/crash/usage data" as described in the existing
   prompt copy. Analytics (added 2026-08-22) follows this: no separate
   consent UI, gated by the same `setCollectionEnabled` call as
   Crashlytics/Performance.
