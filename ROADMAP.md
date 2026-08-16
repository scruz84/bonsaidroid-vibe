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

## Medium priority — quality/UX gaps vs native

### 1. EXIF-based photo date auto-fill
Native reads a photo's EXIF capture date to prefill the "date of this photo" field
(`getPhotoInternalDate` in the old `MainActivity.kt`). Flutter's `add_photo_dialog.dart`
already documents this as an intentional scope cut — it just defaults to today and lets
the user edit manually. Worth adding via a plugin like `exif` or `native_exif` if photo
dating accuracy matters for the evolution timeline feature.

### 2. Telemetry toggle has no backing SDK
Settings' "send performance/crash data" toggle persists a preference but isn't wired to
anything — native actually flipped `FirebaseCrashlytics`/`FirebasePerformance`
collection on/off. Either:
- Add `firebase_crashlytics`/`firebase_performance` Flutter plugins and wire the toggle
  for real, or
- If Firebase isn't planned for the Flutter app, remove the toggle from Settings rather
  than leave a preference that visibly does nothing.

## Remaining housekeeping

- `metadata.json` (repo root) references `MAJOR_CAPABILITY_SERVER_SIDE_GEMINI_API`,
  presumably leftover from wherever this project was originally scaffolded — the native
  app never actually called Gemini (dependency was declared, unused). Worth a look to
  see if it's still meaningful for anything or safe to remove.
- `.env.example`/`GEMINI_API_KEY` — same dead-dependency story as above; only relevant
  if there's an actual plan to add a Gemini-backed feature to the Flutter app.

## Lower priority — now that Flutter is the only app

### 3. Test coverage
The Flutter test suite is currently one widget test (`test/widget_test.dart`) covering
empty states and the add-plant flow. Native had `androidTest`/Robolectric coverage for
comparison during the port; now that Flutter is the sole production app, it's worth
building out real coverage of its own — CRUD flows, backup export/import round-trips
(including the cross-language species-matching tolerance), and the language switcher.

### 4. CI
No CI configuration was found for either app. Worth adding a GitHub Actions workflow
running `flutter analyze` + `flutter test` on PRs, now that there's a single app to
gate.

### 5. iOS
Native was Android-only. Flutter opens the door to iOS with comparatively little
incremental work (the codebase has no Android-specific assumptions beyond the platform
plugins already in use — `image_picker`, `file_picker`, `sqflite`, `path_provider` all
support iOS). Not urgent, but worth deciding intentionally rather than by default.
