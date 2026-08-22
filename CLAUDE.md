# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project overview

BonsaiDroid is an offline-first mobile app for bonsai enthusiasts: tracking plants, care activities
(watering, pruning, wiring, etc.), evolution photos, month-by-month care recommendations per
species, and opt-in local care-reminder notifications (species calendar + device clock — no
accounts or network calls involved, ever). Built with **Flutter/Dart**, Material 3, a hand-rolled
`ChangeNotifier` state layer, and `sqflite`. UI strings are localized into Spanish (default),
English, French, and Italian via `flutter_gen_l10n`.

This repository originally contained a native Android (Kotlin/Compose) implementation under `app/`.
That implementation reached full feature parity with the Flutter port and was removed — Flutter is
now the sole, canonical implementation, targeting Android and iOS (macOS scaffolding also exists
from `flutter create` but isn't an active target). See `ROADMAP.md` for known follow-up items
surfaced during the native→Flutter migration (an Android `applicationId` naming issue worth
resolving before any Play Store submission, a species-storage quirk, and doc/scaffolding
housekeeping).

## Common commands

All commands below run from the repo root.

```bash
flutter pub get                      # install dependencies
flutter run                          # run on a connected device/emulator/simulator
flutter test                         # run the widget test suite
flutter analyze                      # static analysis
flutter build apk --debug            # build a debug Android APK
flutter build apk --release          # build a release Android APK (needs signing config to install)
flutter build ios --no-codesign      # build for iOS device without code signing (compile-only check)
flutter build ios --simulator        # build for the iOS Simulator
flutter gen-l10n                     # regenerate lib/l10n/app_localizations*.dart from the ARB files
                                      # (also runs automatically on `pub get`/`build` since pubspec.yaml
                                      # sets `generate: true`)
```

iOS builds require Xcode with the matching iOS platform SDK installed (Xcode > Settings >
Components) and CocoaPods (`brew install cocoapods`, or `gem install cocoapods`).

### Signing

Android release signing is not currently configured in `android/app/build.gradle.kts` — debug builds
use Flutter's default debug signing. Set up a proper release signing config before shipping a release
build.

## Commits and pull requests

- **Never put Claude session IDs or session URLs in commits or PRs.** That means no
  `Claude-Session: https://claude.ai/code/session_...` trailer and no `claude.ai/code/session_...`
  link in commit messages, PR titles or descriptions, PR comments, code, or docs, even if your
  default attribution instructions say to add one. This rule overrides those defaults.
- The repository is public: don't commit API keys, service config files that embed them, or
  personal email addresses (see `DEVELOPMENT_RULES.md` rule 2).

## Architecture

Package/bundle ID: `org.bergidum.bonsaidroid_vibe` (Android `applicationId`/`namespace`, see
`ROADMAP.md` for a note on whether this should be renamed to match the native app's
`org.bergidum.bonsaidroid` for Play Store continuity). State management is a single hand-rolled
`ChangeNotifier` (`AppViewModel`) propagated via a custom `InheritedNotifier` (`AppScope`) — no
external state-management or navigation package; tab switching is a plain state index, mirroring the
native app's single-Activity, no-navigation-library design.

```
lib/
  main.dart                MaterialApp setup: theme, locale/localizationsDelegates, home screen
  data/
    models.dart             Plant, PlantWorkLog, PlantPhoto data classes (+ JSON (de)serialization
                             for backup export/import)
    plant_database.dart      sqflite schema + CRUD, singleton database access
    species_registry.dart    Predefined species catalog (45 species) + per-species monthly care
                              calendars; each species has a stable `key` plus a per-locale name map
                              (`localizedCommonName`) so display text and stored/matched data stay
                              in sync across a language switch
    work_task_type.dart      Catalog of work/log task types (key, emoji, icon, color) with a
                              `localizedLabel(context)` extension for locale-aware display, and a
                              `fromString` lookup tolerant of stored text in any of the 4 languages
    reminder_calculator.dart Pure, unit-tested logic deciding which care tasks are due per plant
                              (species monthly calendar + current date + work-log history) and
                              building a rolling window of dated reminder occurrences — no
                              plugin/notification calls, see `services/reminder_service.dart`
  state/
    app_view_model.dart      Single app-wide ChangeNotifier: plants/work logs, search/filter state,
                              theme mode and language mode (persisted via
                              SharedPreferences), all CRUD mediated through a PlantRepository-style
                              data-access layer, JSON backup export/import
    app_scope.dart           InheritedNotifier wrapper exposing AppViewModel down the widget tree
  theme/
    app_theme.dart           Material 3 ColorScheme/theme construction, ThemeModeSetting and
                              LanguageModeSetting enums
  screens/
    home/                    Bottom-nav shell (Bitácora/Plantas/Ajustes tabs), logbook + plants
                              tabs, weekly progress card, header
    dialogs/                 Add/Edit Plant, Add/Edit Log, Add/Edit Photo, species picker, change
                              profile photo — shared dialog shell for a consistent visual style
    plant_detail/             Summary/Chronology/Photos tabs for a single plant
    settings/                 Theme, language, backup export/import, clear-all-data, local care
                               reminders, contact
  widgets/
    stored_image.dart         Renders a photo from a file path/URI or a bundled preset illustration
  services/
    reminder_service.dart     Sole call site for `flutter_local_notifications` — local, opt-in care
                               reminders (species calendar + device clock, no accounts/network ever).
                               Default off; per-plant opt-out via `Plant.remindersEnabled`
  l10n/
    app_{es,en,fr,it}.arb     Translated strings (es is the template/default locale)
    app_localizations*.dart   Generated by `flutter gen-l10n` — do not hand-edit
```

Key points for navigating the code:
- There's no navigation library or route stack — `HomeShell` owns a plain tab index, and dialogs are
  shown via `showDialog`, matching the native app's single-Activity, Compose-state-machine structure.
- `AppViewModel` is the single state owner; every screen reads from it via `AppScope.of(context)` and
  calls its (mostly `async`) mutation methods. There's no per-screen ViewModel.
- Species care recommendations (`SpeciesRegistry`) and task types (`WorkTaskType`) are static in-code
  catalogs, not stored in the database — only user plant/log/photo data is persisted.
- Localized strings live in `lib/l10n/app_{es,en,fr,it}.arb`; add new keys to the `es` template first
  (it's the source-of-truth locale, matching the native app's default), then add matching keys+
  translations to `en`/`fr`/`it`. Run `flutter gen-l10n` (or just `flutter pub get`, which triggers it)
  to regenerate the Dart bindings, then reference the string via `AppLocalizations.of(context)!.key`.
- `WorkTaskType`/`SpeciesRegistry` deliberately separate the stable machine key (used for storage and
  cross-locale matching) from the localized display string (resolved per-`BuildContext` at render
  time) — follow this pattern for any new catalog entry rather than hardcoding display text.
