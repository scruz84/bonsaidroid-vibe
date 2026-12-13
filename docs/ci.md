# CI: Android APK and iOS builds

`.github/workflows/build.yml` runs on every push to `main` (and on pull requests to `main`, and
manually via *Run workflow*). It has three jobs:

| Job | Runner | What it does |
|---|---|---|
| Analyze & test | `ubuntu-latest` | `flutter analyze --no-fatal-infos` + `flutter test` |
| Android APK | `ubuntu-latest` | `flutter build apk --release`, uploaded as the `android-apk` artifact |
| iOS | `macos-latest` | Signed `.ipa` (or unsigned if no certificates), uploaded as the `ios-ipa` artifact; optional TestFlight upload on pushes to `main` |
| GitHub Release | `ubuntu-latest` | Pushes to `main` and manual runs on `main` only: creates a release tagged `v<version>-build.<number>` with the APK and the `.ipa` attached (a re-run replaces its own release) |

Flutter is pinned to **3.44.8** (`FLUTTER_VERSION` in the workflow): newer stable releases break
`flutter pub get` because of the `intl` pin.

Every push to `main` (and every manual *Run workflow* on `main`, e.g. after adding signing
secrets) publishes both files as a GitHub Release (repo page → **Releases**), which
doesn't expire. They are also attached to each run as workflow artifacts for 30 days (bottom of the
run summary under the **Actions** tab), which is the only place PR builds show up.

## Build numbers

Every CI build gets `build-number = github.run_number + BUILD_NUMBER_OFFSET` (offset defaults to
100, so CI builds always sort above the `+2` in `pubspec.yaml`). The build name (`1.0.0`) still
comes from `pubspec.yaml`. To change the offset (e.g. to sit above the native app's last Play
Store `versionCode`), set a repository **variable** `BUILD_NUMBER_OFFSET`.

## In-app update notice

The Android app checks `GET /repos/scruz84/bonsaidroid-vibe/releases/latest` (at most once a day,
plus on demand from *Ajustes → Actualizaciones*) and, when the release's build number is higher
than the installed one, shows a notice with a button that downloads the `*-release.apk`
(`lib/data/update_checker.dart`). It relies on the tag format `v<version>-build.<number>` and on
the APK asset name ending in `-release.apk`, so keep both if the release job changes. Without
network it does nothing. iOS doesn't check, since the `.ipa` can't be installed from the release.

## Secrets

Everything below is optional: with nothing configured the workflow is still green and produces an
APK signed with the debug key plus an unsigned iOS build, with a warning in the run summary.
Add secrets under **Settings → Secrets and variables → Actions → New repository secret**.

### Android release signing

| Secret | Value |
|---|---|
| `ANDROID_KEYSTORE_BASE64` | The upload keystore, base64-encoded: `base64 -i upload-keystore.jks \| pbcopy` (macOS) or `base64 -w0 upload-keystore.jks` (Linux) |
| `ANDROID_KEYSTORE_PASSWORD` | Keystore password |
| `ANDROID_KEY_ALIAS` | Key alias (e.g. `upload`) |
| `ANDROID_KEY_PASSWORD` | Key password (optional; defaults to the keystore password) |

To create a new keystore:
`keytool -genkey -v -keystore upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload`.
If the app should update the existing Play Store listing of the native app, use that app's
original upload key instead.

Locally, the same signing applies if you create `android/key.properties` (gitignored; `storeFile`
is relative to `android/app/`):

```properties
storeFile=upload-keystore.jks
storePassword=...
keyAlias=upload
keyPassword=...
```

### iOS signing

The iOS bundle ID is `org.bergidum.bonsaidroidVibe` (`IOS_BUNDLE_ID` in the workflow; it must
match the Xcode project). In the Apple Developer portal you need an App ID for it, an **Apple
Distribution** certificate, and an **App Store** provisioning profile for that App ID.

| Secret | Value |
|---|---|
| `APPLE_TEAM_ID` | 10-character Team ID (developer.apple.com → Membership) |
| `IOS_DIST_CERT_P12_BASE64` | Apple Distribution certificate + private key exported from Keychain Access as `.p12`, base64-encoded |
| `IOS_DIST_CERT_PASSWORD` | Password chosen when exporting the `.p12` |
| `IOS_PROVISIONING_PROFILE_BASE64` | The `.mobileprovision` file, base64-encoded |

The export method defaults to `app-store-connect` (TestFlight/App Store). For an Ad Hoc build
installable on registered devices, set the repository **variable** `IOS_EXPORT_METHOD` to
`release-testing` and use an Ad Hoc profile.

### TestFlight upload

With the iOS signing secrets above plus an App Store Connect API key, every push to `main`
uploads the `.ipa` to TestFlight (`xcrun altool --upload-app`). Create the key in App Store
Connect → Users and Access → Integrations → App Store Connect API (role *App Manager*). The app
record for the bundle ID must already exist in App Store Connect.

| Secret | Value |
|---|---|
| `APP_STORE_CONNECT_API_KEY_ID` | Key ID |
| `APP_STORE_CONNECT_ISSUER_ID` | Issuer ID (shown above the keys list) |
| `APP_STORE_CONNECT_API_KEY_P8` | Full contents of the downloaded `AuthKey_XXXX.p8` file |

Pull-request runs never upload to TestFlight.
