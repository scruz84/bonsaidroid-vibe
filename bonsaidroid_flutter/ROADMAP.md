# Post-migration roadmap

The native Android app (`app/`, Kotlin/Compose) has been removed from this repository.
`bonsaidroid_flutter/` is now the single, canonical implementation of BonsaiDroid. This
document tracks what came out of the native → Flutter parity audit and what's worth
doing next, roughly ordered by priority.

## Already done

- Full i18n: es (default)/en/fr/it, `flutter_gen_l10n`-based, real language switcher in
  Settings (was previously stubbed to Spanish-only).
- Weekly-progress percentage now matches native: computed over **all-time** logs, not
  the last 7 days (`lib/screens/home/home_shell.dart`).
- Full feature-parity audit against native across data layer, ViewModel, every
  screen/dialog, and the backup JSON schema — no functional gaps found beyond the items
  below.

## High priority — do before any Play Store submission

### 1. Application ID mismatch
Native was published (or was going to be published) as `org.bergidum.bonsaidroid`.
The Flutter Android project (`android/app/build.gradle.kts`) currently uses
`org.bergidum.bonsaidroid_vibe` (both `namespace` and `applicationId`). If this app is
meant to be an *update* to an existing native install rather than a fresh listing:
- Play Store treats `applicationId` as the permanent identity of a listing — it cannot
  be changed post-publish without creating a brand-new app entry, losing reviews,
  install counts, and forcing every existing user to manually reinstall (and lose any
  data that wasn't exported first, since Room's on-device DB is keyed to the package).
- Decide deliberately: rename Flutter's `applicationId`/`namespace` to
  `org.bergidum.bonsaidroid` now, while there's no live listing to break, **or**
  confirm this is intentionally a fresh listing and document why.
- Both were at `versionCode 1` / `versionName "1.0"` at the time `app/` was removed, so
  if native was never actually published, this is a zero-cost fix right now — it only
  gets expensive after the first release goes out.

### 2. Species selection stores a locale-dependent string
`plant_form_dialog.dart` writes `species.localizedCommonName(context)` into
`Plant.type` — i.e. whatever the species is called in the *currently active app
language* at the moment of selection. `SpeciesRegistry.find()` tolerates matching that
text back in any of the 4 languages, so this is internally consistent, but it means:
- Two plants of the same species picked in different languages end up with different
  `type` strings in the same database.
- Any external tooling/analytics grouping plants by the raw `type` field will
  fragment by language.

Consider switching `Plant.type` to store the stable machine `key` (e.g.
`'arce_palmatum'`) instead of display text, resolving the localized name for display
only via `SpeciesRegistry`. This also removes the need for `find()`'s multilingual
string-matching entirely, which is currently a straight port of `WorkTaskType`'s
by-necessity pattern for *free-text legacy data* — species selection, unlike work-log
task type, doesn't need to tolerate arbitrary historical strings if it switches to a
stable key going forward. (Would need a one-time migration for any already-created
plants if this ships after real user data exists.)

## Medium priority — quality/UX gaps vs native

### 3. EXIF-based photo date auto-fill
Native reads a photo's EXIF capture date to prefill the "date of this photo" field
(`getPhotoInternalDate` in the old `MainActivity.kt`). Flutter's `add_photo_dialog.dart`
already documents this as an intentional scope cut — it just defaults to today and lets
the user edit manually. Worth adding via a plugin like `exif` or `native_exif` if photo
dating accuracy matters for the evolution timeline feature.

### 4. Telemetry toggle has no backing SDK
Settings' "send performance/crash data" toggle persists a preference but isn't wired to
anything — native actually flipped `FirebaseCrashlytics`/`FirebasePerformance`
collection on/off. Either:
- Add `firebase_crashlytics`/`firebase_performance` Flutter plugins and wire the toggle
  for real, or
- If Firebase isn't planned for the Flutter app, remove the toggle from Settings rather
  than leave a preference that visibly does nothing.

## Housekeeping — repo now describes a deleted app in places

- **`CLAUDE.md`** (repo root) still documents `app/`'s architecture, Gradle commands, and
  the "two parallel implementations" framing as if `app/` still exists — this is the
  file that orients every future Claude Code session on this repo, so it should be
  rewritten to describe `bonsaidroid_flutter/` as the only implementation.
- **`README.md`** (repo root) is a (Spanish) walkthrough of the native Gradle/Kotlin
  project structure for a general audience — now stale, since that code is gone.
  `bonsaidroid_flutter/README.md` already has real Flutter-specific docs.
- **Root-level Gradle scaffolding** — `build.gradle.kts`, `settings.gradle.kts` (its
  `include(":app")` was removed alongside the deletion so the root project doesn't fail
  to configure), `gradle.properties`, `gradle/`, `gradlew`/`gradlew.bat`,
  `local.properties` — were all exclusively for the native `:app` module. With no
  Gradle subproject left at the root, this entire scaffold is now dead weight (Flutter's
  own Android build lives self-contained under `bonsaidroid_flutter/android/`). Safe to
  delete once you've confirmed nothing else depends on it.
- `metadata.json` (repo root) references `MAJOR_CAPABILITY_SERVER_SIDE_GEMINI_API`,
  presumably leftover from wherever this project was originally scaffolded — the native
  app never actually called Gemini (dependency was declared, unused). Worth a look to
  see if it's still meaningful for anything or safe to remove.
- `.env.example`/`GEMINI_API_KEY` — same dead-dependency story as above; only relevant
  if there's an actual plan to add a Gemini-backed feature to the Flutter app.

## Lower priority — now that Flutter is the only app

### 5. Test coverage
The Flutter test suite is currently one widget test (`test/widget_test.dart`) covering
empty states and the add-plant flow. Native had `androidTest`/Robolectric coverage for
comparison during the port; now that Flutter is the sole production app, it's worth
building out real coverage of its own — CRUD flows, backup export/import round-trips
(including the cross-language species-matching tolerance), and the language switcher.

### 6. CI
No CI configuration was found for either app. Worth adding a GitHub Actions workflow
running `flutter analyze` + `flutter test` on PRs, now that there's a single app to
gate.

### 7. iOS
Native was Android-only. Flutter opens the door to iOS with comparatively little
incremental work (the codebase has no Android-specific assumptions beyond the platform
plugins already in use — `image_picker`, `file_picker`, `sqflite`, `path_provider` all
support iOS). Not urgent, but worth deciding intentionally rather than by default.
