# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project overview

BonsaiDroid is an offline-first Android app for bonsai enthusiasts: tracking plants, care activities (watering, pruning, wiring, etc.), evolution photos, and month-by-month care recommendations per species. Built with Kotlin, Jetpack Compose (Material 3), MVVM, and Room. UI strings are localized into Spanish (default), English, French, and Italian.

The repo currently contains **two parallel implementations**:
- `app/` — the original, feature-complete native Android app (Kotlin/Compose). This is the active codebase.
- `bonsaidroid_flutter/` — an early-stage Flutter rewrite (untracked, in progress on the `flutter` branch). Only data models, theme, and `main.dart` exist so far; treat it as a work-in-progress port of `app/`'s data layer, not a finished app.

Confirm which implementation a task targets before editing — file names overlap conceptually (e.g. both have a `PlantDatabase`, a species registry, a `WorkTaskType`) but live in different languages/directories.

## Common commands

All commands below run from the repo root and target the native Android app (`app/`).

```bash
./gradlew assembleDebug              # build debug APK
./gradlew build                      # full build (compile + lint + tests)
./gradlew test                       # run JVM unit tests (Robolectric) for all variants
./gradlew testDebugUnitTest          # run JVM unit tests for the debug variant only
./gradlew testDebugUnitTest --tests "org.bergidum.bonsaidroid.ExampleUnitTest"          # single test class
./gradlew testDebugUnitTest --tests "org.bergidum.bonsaidroid.ExampleUnitTest.bonsaiSpeciesRegistry_isCorrectlyConfigured"  # single test method
./gradlew connectedAndroidTest       # instrumented tests (needs a connected device/emulator)
./gradlew lint                       # Android lint
```

Unit tests live in `app/src/test/` and run on the JVM via Robolectric (configured with `testOptions { unitTests { isIncludeAndroidResources = true } }` so Compose/resource-dependent tests work without a device). There is also a Roborazzi screenshot test (`GreetingScreenshotTest.kt`); its baseline lives at `app/src/test/screenshots/`. Instrumented tests live in `app/src/androidTest/` and require a device/emulator.

### Secrets

The app calls the Gemini API and expects a `GEMINI_API_KEY` supplied via a `.env` file at the repo root (see `.env.example`), consumed at build time by the Secrets Gradle Plugin (`secrets { propertiesFileName = ".env" }`). Without it, the default placeholder from `.env.example` is used.

### Signing

Release builds sign with `KEYSTORE_PATH`/`STORE_PASSWORD`/`KEY_PASSWORD` env vars (falling back to `my-upload-key.jks` in the repo root). Debug builds sign with the checked-in `debug.keystore`. Firebase (`google-services.json`) is optional — `missingGoogleServicesStrategy = WARN`, so the build won't fail without it, but Crashlytics/Performance features will be inert.

## Architecture (`app/`)

Package root: `org.bergidum.bonsaidroid`, MVVM, offline-first with Room as the single source of truth.

```
MainActivity.kt          Single-file UI layer: entry point, MainActivity, and ALL Composable
                          screens/dialogs/cards (~4800 lines — PlantAppScreen, SettingsScreen,
                          AddPlantDialog, PlantDetailDialog, EditWorkLogDialog, etc.)
data/
  PlantEntities.kt        Room entities: Plant, PlantWorkLog, PlantPhoto
  PlantDao.kt              Room DAO — all SQL queries/inserts/deletes
  PlantDatabase.kt         Room database singleton
  PlantRepository.kt       Thin mediator between DAO and ViewModel (no business logic)
  BonsaiSpecies.kt         Predefined species catalog (30+ species) + per-species monthly
                            care calendars (BonsaiSpeciesRegistry)
  WorkTaskType.kt          Catalog of work/log task types with associated string res, color, emoji
ui/
  PlantViewModel.kt         Single AndroidViewModel: exposes StateFlow of plants/work logs,
                             theme mode and language preferences (via SharedPreferences),
                             all suspend CRUD operations through PlantRepository
  theme/                    Material 3 theme (Color.kt, Theme.kt, Type.kt)
```

Key points for navigating the code:
- There is no navigation library or multi-Activity/Fragment structure — the entire UI is one Activity with Compose state-driven screen switching inside `MainActivity.kt`. When adding a screen or dialog, follow the existing pattern of a top-level `@Composable fun XyzScreen/Dialog(...)` in that same file rather than introducing a new architecture layer.
- `PlantViewModel` is the single state owner; all Compose screens read from its `StateFlow`s and call its suspend functions for mutations. There's no per-screen ViewModel.
- Species care recommendations (`BonsaiSpeciesRegistry`) and task types (`WorkTaskType`) are static in-code catalogs, not stored in Room — only user plant/log/photo data is persisted.
- Localized strings live in `app/src/main/res/values{,-en,-fr,-it}/strings.xml`; species/task names are resolved through Android string resources (`nameRes`), not hardcoded, so any new species/task must add resource IDs across all four locales.
- Dependencies are centralized in `gradle/libs.versions.toml`; several are pre-declared but commented out in `app/build.gradle.kts` (CameraX, Accompanist permissions, DataStore, Navigation Compose, Firebase Auth/Firestore) — uncomment rather than re-adding when a feature needs them.
