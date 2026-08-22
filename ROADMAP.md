# Post-migration roadmap

The native Android app (`app/`, Kotlin/Compose) has been removed from this repository.
This Flutter app is now the single, canonical implementation of BonsaiDroid, living at
the repo root (moved out of the former `bonsaidroid_flutter/` subdirectory once it
became the only implementation). This document tracks what came out of the native →
Flutter parity audit and what's worth doing next, roughly ordered by priority.

## Already done

- Full i18n: es (default)/en/fr/it, `flutter_gen_l10n`-based, real language switcher in
  Settings (was previously stubbed to Spanish-only).
- Weekly-progress percentage now matches native: computed over **all-time** logs, not
  the last 7 days (`lib/screens/home/home_shell.dart`).
- Full feature-parity audit against native across data layer, ViewModel, every
  screen/dialog, and the backup JSON schema — no functional gaps found beyond the items
  below.
- Repo restructured now that Flutter is the only implementation: everything moved from
  `bonsaidroid_flutter/` to the repo root, `CLAUDE.md`/`README.md` rewritten to describe
  the Flutter-only layout, and the orphaned native Gradle scaffold (root
  `build.gradle.kts`/`settings.gradle.kts`/`gradle.properties`/`gradle/`) deleted —
  Flutter's own Android build is self-contained under `android/`. Verified with
  `flutter analyze`/`test`/`build apk --debug` from the new root.
- **Application ID fixed**: `android/app/build.gradle.kts` `namespace`/`applicationId`
  (and `MainActivity.kt`'s package) changed from `org.bergidum.bonsaidroid_vibe` to
  `org.bergidum.bonsaidroid`, matching native. Verified via `aapt2 dump badging` on a
  built debug APK.
- **Species storage fixed**: `PlantFormDialog` now persists the picked species' stable
  `key` into `Plant.type` instead of its locale-dependent display text (falling back to
  free text for manual/non-catalog entries or hand-edited fields).
  `SpeciesRegistry.find()` gained key matching (kept alongside its existing multilingual
  name matching, for backward compatibility with plants saved before this fix), plus a
  `displayName()` helper now used everywhere `plant.type` is rendered.
- **Gemini API key reference removed**: deleted `.env.example` (its sole content was the
  unused `GEMINI_API_KEY` placeholder), dropped `MAJOR_CAPABILITY_SERVER_SIDE_GEMINI_API`
  from `metadata.json`'s `majorCapabilities`, and removed the now-moot "Secrets" section
  from `CLAUDE.md`.
- **EXIF-based photo date auto-fill added**: `add_photo_dialog.dart` now reads a picked
  image's EXIF `DateTimeOriginal`/`DateTime` tag (via the pure-Dart `exif` package) and
  prefills the photo date field with it, falling back to today when there's no EXIF data
  (bundled presets, some camera captures) — matches native's `getPhotoInternalDate`
  behavior, including its silent-fallback-on-failure semantics. Still user-editable.
- **Test coverage added** (94 tests across `test/data/`, `test/state/`, `test/screens/`):
  model JSON round-trips, `SpeciesRegistry`/`WorkTaskType` matching logic, `AppViewModel`
  CRUD/filtering/backup/preference-persistence against a real `sqflite_common_ffi` DB,
  and widget tests for the language switcher and the species-picker save/reopen flow.
  Writing this coverage surfaced and fixed two real, currently-shipping bugs:
  - **Critical**: `Plant`/`PlantWorkLog`/`PlantPhoto` defaulted `id` to `0` and always
    included it in `INSERT` statements. SQLite only autoincrements on an explicit `NULL`
    id, not a literal `0`, so the *second* insert into any of these three tables always
    threw a UNIQUE-constraint exception — as shipped, a user could add exactly one
    plant, one work log, and one photo, ever (also broke bulk-logging and importing
    multi-row/onto-non-empty backups). Fixed in `lib/data/models.dart`: `toMap()` now
    omits `id` when it's `0`, letting SQLite autoincrement for real.
  - `WorkTaskType.fromString` silently misclassified 3 of the app's own fr/it ARB
    strings: French "Défoliation" and Italian "Defogliazione" fell through to `.other`
    (accented/non-matching substrings), Italian "Legatura" (wiring) likewise fell to
    `.other`, and French "Rempotage" (repotting) was misclassified as pruning (matched
    pruning's generic `POTA` substring before repotting's own check ran). Fixed in
    `lib/data/work_task_type.dart`.

## Next up (do this first)

### 0. Finish the real Firebase project setup for telemetry
`firebase_core`/`firebase_crashlytics`/`firebase_performance`/`firebase_analytics` are
wired in (`lib/services/telemetry_service.dart`), gated on explicit user consent: a first-run
dialog (`lib/screens/dialogs/telemetry_consent_dialog.dart`) must be confirmed before
any collection starts (`AppViewModel.hasSeenTelemetryPrompt`/`completeTelemetryPrompt`),
and the Settings toggle keeps controlling it afterward
(`AppViewModel.setTelemetryEnabled`). See `DEVELOPMENT_RULES.md` rule 2 for the full
consent contract this must keep respecting.

Still needed before this actually collects anything: a real Firebase project.
`lib/firebase_options.dart` is a placeholder with fake credentials (see the comment at
its top) — nothing will be collected/sent until someone runs:
```
dart pub global activate flutterfire_cli   # already done on this machine (2026-08-20)
firebase login                             # interactive, needs a Google account
flutterfire configure
```
which links a real project, registers the Android (`org.bergidum.bonsaidroid`) and iOS
apps, downloads `android/app/google-services.json` (+ iOS's
`GoogleService-Info.plist`), and regenerates `firebase_options.dart` for real.
`TelemetryService.initialize()` already fails safe (telemetry just stays off) as long as
that hasn't happened, so this is safe to leave pending indefinitely.

**Blocker hit 2026-08-20, unresolved**: `firebase login` (interactive, browser-based)
completed successfully when run from a `!`-prefixed shell command, but the resulting
credential isn't visible to Claude's own sandboxed Bash tool — `firebase login:list`
from that tool still reports no authorized accounts, and neither
`~/.config/configstore/firebase-tools.json` nor macOS Keychain
(`security find-generic-password -s firebase-tools`) show anything, suggesting
firebase-tools' credential storage isn't shared between the two shell contexts on this
machine. The documented CI workaround, `firebase login:ci` (prints a portable token
instead of using keychain), refuses to run at all in that same non-interactive-feeling
context ("Cannot run login:ci in non-interactive mode"), including when wrapped in a
pty via `script`. Next session should either: have the user run every
`firebase`/`flutterfire` command themselves via `!` and relay output back
command-by-command (tedious but should work, since the interactive browser flow itself
does work there), or investigate why login:ci's TTY detection fails specifically in
that shell context.

### 1. Reported lag navigating the work/log task-type picker
User-reported on a real device (2026-08-18): a bit of lag when navigating through the
different work types when adding a log. A code read of `TaskTypeChipRow`
(`lib/screens/dialogs/task_type_chip_row.dart`) and `WorkTaskType`
(`lib/data/work_task_type.dart`) found nothing obviously expensive — builder-pattern
lists, `const` icon/color data per enum value, no IO/DB calls in `build()`. Needs
on-device profiling (or at least a `flutter run --release` check, to rule out
debug-build/DevTools overhead) to find an actual cause before attempting a fix.

## Lower priority — now that Flutter is the only app

### 2. CI
No CI configuration was found for either app. Worth adding a GitHub Actions workflow
running `flutter analyze` + `flutter test` on PRs, now that there's a single app to
gate — especially with real test coverage to actually run.

### 3. iOS
Native was Android-only. Flutter opens the door to iOS with comparatively little
incremental work (the codebase has no Android-specific assumptions beyond the platform
plugins already in use — `image_picker`, `file_picker`, `sqflite`, `path_provider` all
support iOS). Not urgent, but worth deciding intentionally rather than by default.
