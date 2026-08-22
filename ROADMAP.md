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
- **Real Firebase project linked (2026-08-22)**: `flutterfire configure` ran
  successfully against a real "bonsaidroid" project, resolving the 2026-08-20 blocker
  where the `firebase login` credential wasn't visible to the sandboxed Bash tool.
  `lib/firebase_options.dart` now holds real credentials (no longer the placeholder),
  and `android/app/google-services.json`/`ios/Runner/GoogleService-Info.plist`/
  `firebase.json` are checked in. `firebase_analytics` was also added alongside
  Crashlytics/Performance, behind the same `TelemetryService` consent gate (no separate
  consent UI) — see `DEVELOPMENT_RULES.md` rule 2. Telemetry now actually collects data
  once a user opts in; before this it silently stayed off regardless of the toggle.
- **Work-log card compacted** (`lib/screens/home/widgets/work_log_card.dart`, shared by
  the Bitácora tab and the plant-detail Cronología tab): tighter padding/icon sizing, and
  the trailing edit/delete `IconButton`s now set
  `style: IconButton.styleFrom(tapTargetSize: MaterialTapTargetSize.shrinkWrap)` —
  Material 3's default `.padded` tap target silently enforces a 48×48 minimum per button
  regardless of a smaller `constraints`, which is what was inflating the card even after
  shrinking other values; worth remembering next time an `IconButton` needs to be small.
- **Profile photo opens the full-screen viewer**: tapping a plant's profile photo
  (`_HeaderAvatar` in the AppBar, or the Summary tab's hero avatar) now pushes the same
  `PhotoViewerScreen` (swipeable, pinch-to-zoom) the Fotos tab uses, via a new
  `openProfilePhotoViewer` helper in
  `lib/screens/plant_detail/widgets/photo_viewer_screen.dart` — it matches
  `plant.profileImageUri` against the plant's evolution photos (sorted the same way the
  Fotos tab sorts them) and opens on that index, so swiping steps through the rest.
  No-ops if the plant has no profile photo set.
- **`pubspec.yaml` version bumped to `1.0.0+2`** (2026-08-22, was `1.0.0+1` since the
  native→Flutter migration — never bumped before this). Triggered by an "app appears to
  be invalid" install error on a test device; the actual cause was Android's
  same-package-different-signing-key conflict (a prior debug/release APK build was
  already installed under `org.bergidum.bonsaidroid`, signed with the same debug
  keystore — the fix was uninstalling the old copy, not the version number). Bumped the
  build number anyway since every APK built so far shared the same `versionCode`, which
  made installs ambiguous to debug and is worth avoiding going forward — bump the `+N`
  build number on every APK handed out for manual testing from now on.
- **Analytics confirmed working end-to-end (2026-08-22)**: verified in the Firebase
  console that events are actually arriving for the "bonsaidroid" project — the full
  consent → `TelemetryService` → `firebase_analytics` SDK → Firebase project pipeline
  is live, not just wired in code.
- **Local care reminders shipped (2026-08-22)** — closes the #1 competitive gap identified
  below. `lib/data/reminder_calculator.dart` (pure, unit-tested: which tasks are due per
  plant/month from `SpeciesRegistry` + work-log history, and a rolling window of dated
  occurrences) plus `lib/services/reminder_service.dart` (the sole `flutter_local_notifications`
  call site, mirroring `TelemetryService`'s one-gatekeeper shape). Entirely offline —
  "time of year" comes from the species monthly calendar plus the device's own clock, never
  geolocation/weather. Opt-in via a new Settings toggle (default **off**; the OS notification
  permission is requested only when the user turns it on). Reminders are recomputed (cancel +
  reschedule) on every plant/work-log mutation and on a language change, since notification
  text is baked in at schedule time. Tapping a reminder deep-links to that plant's detail
  screen via a new app-wide `navigatorKey` in `main.dart`, including from a cold start.
  Android manifest gained `POST_NOTIFICATIONS`/`RECEIVE_BOOT_COMPLETED` permissions and core
  library desugaring (required by the plugin below API 26).
  - **Per-plant opt-out added the same day**: `Plant.remindersEnabled` (default `true`), a
    toggle in the Add/Edit Plant dialog — lets one plant be excluded from an otherwise-enabled
    schedule (matches Bonsai Care App's per-tree reminder toggle). Schema bumped to version 6
    via an additive `ALTER TABLE` per `DEVELOPMENT_RULES.md` rule 1. The flag is only checked
    in the scheduling layer (`upcomingOccurrences`), not `dueTaskTypes` — what a species
    calendar recommends doesn't change just because notifications for that plant are muted.
  - **Two pre-existing bugs fixed in passing**: `updatePlantProfilePhoto` and backup import's
    plant reconstruction both silently reset a plant's `style`/`price`/`purchaseLocation` back
    to their defaults on every call (missing from those `Plant(...)` constructors) — caught
    while wiring `remindersEnabled` through the same call sites.
  - **Known gap, not yet closed**: a plant whose species isn't one of the 45 catalog entries
    gets no reminders at all — `SpeciesRegistry.find()` returns `null`, so there's no calendar
    to check against. Closing this is species-coverage item below (generic per-category
    fallback), deliberately not guessed at rather than risk wrong care advice.
  - Deliberately **not** built (explicitly out of scope, per the user): richer per-task
    notification body text/links to educational content — the app doesn't have that content to
    draw from yet.
- **Firebase removed (2026-12-12)**: before making the repository public, Firebase
  (Crashlytics/Performance/Analytics), `TelemetryService`, the first-run consent dialog
  and the Settings telemetry toggle were removed, along with `firebase_options.dart`,
  `google-services.json`, `GoogleService-Info.plist` and `firebase.json`. The API keys
  were also scrubbed from the whole git history. The app now sends no data at all; the
  Firebase entries above are kept as history only. See `DEVELOPMENT_RULES.md` rule 2.

## Competitive analysis (2026-08-22)

Reviewed the two most prominent bonsai-care apps on Google Play: **Appy Bonsai**
(`com.appybonsai.AppyBonsai`) and **Bonsai Care App** (`app.bonsaicare`, published by Bonsai
Empire — 4.72★/250 ratings, ~42k installs). Neither does photo-based species ID or anything
AI-driven; both are structured around the same core loop BonsaiDroid already has (per-plant
records, species-aware care guidance, photo history over time). The things they compete on that
we currently don't are **reminders** and **community/brand content**.

**Appy Bonsai** — freemium (Premium $2.49/mo or $29.99/yr; free tier caps saved items):
- Inventory scope goes beyond the plant itself: pots, stones, tools, display stands, companion
  plants, accessories, each with its own photos/history — not just bonsai trees.
- Substrate/soil-mix generator: computes drainage/aeration/water-retention/pH proportions from
  species + climate + watering method + development stage.
- Claims 20,000+ species/cultivars (vs. our 45 curated species) — reads as a bulk-imported
  taxonomy rather than 45 species with hand-authored monthly calendars like ours, but it's a
  headline number on the store listing.
- Collection cost/financial tracking.
- QR-code based ownership transfer of a tree's full record ("traceability" when a bonsai
  changes hands), plus general record export/share via link or QR.
- 29+ languages; iOS/iPadOS/macOS + Android.

**Bonsai Care App** (Bonsai Empire) — freemium (Premium $2.99/mo; free tier caps at 5 trees):
- Care reminders/notifications are the headline feature: watering/fertilizing/repotting alerts
  described as "based on the tree species and time of year" — climate-aware.
- Reminds users to take seasonal progress photos (we have a Photos tab but nothing prompts use
  of it).
- Social feed: share trees publicly, comment, like, follow/favorite other users' trees.
- Free educational article/video library from Bonsai Empire — an established brand supplying
  content without per-user authoring cost.
- Effectively English-only; leans on the Bonsai Empire brand/community rather than app-native
  i18n depth.

**Where we already hold up well** — worth keeping as explicit selling points rather than
chasing full feature parity on everything above: real es/en/fr/it i18n (both competitors are
weaker here), fully offline/no-account-required (neither competitor offers this — both push
social/cloud features), and per-species monthly care calendars that are hand-authored rather
than a bulk taxonomy dump.

**Biggest gap at the time of this analysis: BonsaiDroid had no reminder/notification system at
all.** No `flutter_local_notifications` (or any scheduling code) existed in `pubspec.yaml`/`lib/`
— a user had to remember to open the app themselves. Both competitors lead their store listings
with reminders, and a forgotten watering is the exact failure mode this app exists to prevent.
**Closed the same day — see "Local care reminders shipped" in "Already done" above.**

**Decision (2026-08-22): no accounts, no network dependency — ever.** BonsaiDroid stays
fully offline and registration-free; that's a differentiator, not a gap to close. This rules
out Bonsai Care App's social feed (comments/likes/following) outright — it's dropped from the
roadmap rather than deprioritized — and it also rules out doing "climate-aware" reminders the
way competitors do (geolocation + a live weather API). The plan below gets the same
species-and-time-of-year awareness the competitors advertise entirely from data already on the
device (the species monthly calendar + the phone's own clock), and gets substrate/climate
awareness for the soil-mix calculator from a self-selected local proxy instead of a weather
call. See the detailed plan in "Next up" below.

## Next up (do this first)

### 1. Reported lag navigating the work/log task-type picker
User-reported on a real device (2026-08-18): a bit of lag when navigating through the
different work types when adding a log. A code read of `TaskTypeChipRow`
(`lib/screens/dialogs/task_type_chip_row.dart`) and `WorkTaskType`
(`lib/data/work_task_type.dart`) found nothing obviously expensive — builder-pattern
lists, `const` icon/color data per enum value, no IO/DB calls in `build()`. Needs
on-device profiling (or at least a `flutter run --release` check, to rule out
debug-build/DevTools overhead) to find an actual cause before attempting a fix.

### 2. Seasonal progress-photo nudges
Reuses the `ReminderService`/`ReminderCalculator` infrastructure shipped above — no new
dependency.

- Per plant, track the most recent `PlantPhoto.date` (already stored, no schema change).
- If a plant has zero photos, or its newest is older than a configurable threshold (default
  ~30 days, exposed next to the reminder toggle in Settings), schedule a local notification
  ("Time for a new photo of *Plant Name*").
- Tapping it opens `AddPhotoDialog` for that plant directly (same deep-link payload mechanism
  the care reminders use, routed to the Photos tab's add-photo flow instead of plant detail).
- Nest this under the same Settings section/toggle as care reminders rather than a second
  separate consent flow. Should also respect `Plant.remindersEnabled`, same as care reminders.

### 3. Substrate/soil-mix generator
A fully static, on-device calculator — matches Appy Bonsai's standout feature without needing
a backend, AI, or the weather/geolocation data it actually uses for "climate."

- `BonsaiSpecies` (`lib/data/species_registry.dart`) has no explicit category field today —
  the deciduous/conifer/pine/juniper/tropical/succulent/Mediterranean grouping only exists
  implicitly in which private builder (`_deciduous`, `_conifer`, ...) constructed each entry.
  Add an explicit `SpeciesCategory` enum field, populated at each builder call site, so it can
  be queried directly — additive to a static in-code catalog, not the SQLite schema, so
  `DEVELOPMENT_RULES.md` rule 1 doesn't apply, but every existing species entry needs the new
  field filled in.
- New pure function (e.g. `lib/data/soil_mix_calculator.dart`):
  `SoilMix calculate({required SpeciesCategory category, required DevelopmentStage stage,
  required WateringHabit habit})` returning component ratios (akadama/pumice/lava
  rock/organic compost, or equivalent) from a static, hand-authored table keyed by
  category × stage × habit — same spirit as the existing hand-curated care calendars, not a
  bulk-imported formula.
- **Inputs, kept fully offline**: species (already known from the plant record → category),
  a simple development-stage picker (seedling/developing/mature/refinement — UI-only, not
  necessarily persisted), and a **self-selected watering habit** (e.g. "I water
  lightly/normally/heavily") as the local, no-network stand-in for the "climate" input
  competitors pull from geolocation + a weather API.
- **UI**: a "Soil mix" action from the plant detail Summary tab or the species picker,
  opening a calculator dialog in the existing shared dialog shell, showing the ratio
  breakdown plus a one-line rationale.
- **Tests**: pure function, trivially table-driven over the category × stage × habit matrix.

### 4. Species coverage — without chasing the 20,000+ number
Appy Bonsai's 20,000+ figure reads as a bulk taxonomy import; our differentiator is
hand-authored monthly calendars per entry, not raw count, and that's worth keeping rather than
racing to match it. Two tracks, both content-only (no architecture change beyond #3's
`SpeciesCategory` field):

1. **Modest expansion of the curated 45**: add realistic gaps (common species a BonsaiDroid
   user is likely to actually own) the same way existing entries are added — a private
   builder call in `species_registry.dart` plus `localizedNames` entries in all four locales.
2. **Generic per-category fallback for anything not in the catalog**: today a plant whose
   species doesn't match `SpeciesRegistry.find()` gets free text and *zero* calendar — no
   care guidance, and (per the shipped reminders above) no reminders either. Add one generic,
   conservative monthly profile per `SpeciesCategory` (generic deciduous / conifer / tropical /
   succulent / Mediterranean). When adding/editing a plant with a non-catalog species, let the
   user optionally pick the closest category — defaulting to "none," never forced — so most
   plants end up with *some* calendar-driven care guidance and reminders instead of none.

This directly unblocks reminders (shipped above) for the long tail of plants that aren't one
of the 45 named species — the single biggest remaining reminders gap, worth prioritizing.

## Lower priority — now that Flutter is the only app

### 5. Monetization decision
Both competitors are freemium (item/tree caps + a paid unlock). BonsaiDroid currently has no
IAP and no artificial limits. A one-time or subscription unlock via Play Billing/App Store
doesn't require an account either, so it's compatible with the no-registration decision above
— but still worth an explicit product call (stay fully free vs. add a premium tier) before
investing further, since it changes how much of the above is worth polishing.

### 6. CI
No CI configuration was found for either app. Worth adding a GitHub Actions workflow
running `flutter analyze` + `flutter test` on PRs, now that there's a single app to
gate — especially with real test coverage to actually run.

### 7. iOS
Native was Android-only. Flutter opens the door to iOS with comparatively little
incremental work (the codebase has no Android-specific assumptions beyond the platform
plugins already in use — `image_picker`, `file_picker`, `sqflite`, `path_provider` all
support iOS). Not urgent, but worth deciding intentionally rather than by default. Note that
local reminders (shipped above) are unverified on iOS specifically — the `DarwinNotification*`
code paths compile but haven't been exercised on a real device/simulator yet.

### 8. Broaden inventory beyond the plant itself
Appy Bonsai tracks pots, tools, stands, and companion plants as first-class inventory items,
not just the tree. A larger data-model change (and needs the backwards-compatibility rules in
`DEVELOPMENT_RULES.md` rule 1).
