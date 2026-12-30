# Square Number

Square Number is a falling-number puzzle game built with Flutter. Guide each active square into a match, chain clears as the board settles, and keep the five-column stack below the top border. The repository includes release build tasks for Android, web, and Windows, plus Flutter platform targets for iOS, Linux, and macOS.

## Gameplay

1. Select **Start**, then drag the active falling square sideways or down. Releasing it snaps it to one of five columns; it continues falling until it lands, and landed squares cannot be moved.
2. Clear at least two equal squares that touch at an edge or corner, or clear an orthogonally connected chain of at least three unique values where each neighboring value differs by exactly one. Consecutive chains can turn corners, but a repeated value inside a chain (for example `1-2-1`) does not count.
3. For each matching group in a clear, calculate `(sum of values) x (number of squares in that group)`. Add those group scores together, then apply the current cascade multiplier.
4. When a clear removes support, falling squares can settle into another clear. The multiplier starts at x1, increases after each clear in the cascade, and resets when the next square appears. Floating score indicators show the points earned by each clear.
5. The effective speed starts at your chosen base speed, increases by `0.10x` every 501 points, and is capped at `1.50x`. Each speed increase displays a cartoon-style **Speed Up** celebration; each 1,000-point milestone displays **+1000**. When both trigger at the same time, the Speed Up message is queued and appears immediately after the +1000 celebration, so the two banners never overlap or block each other.
6. The run ends when a placed square extends above the top border.

## Controls And Saved Runs

- **Start/Pause** starts or pauses the current board; after game over the same control becomes **Restart**. On narrow boards the controls shrink, and on boards under 360dp they become icon-only buttons with tooltips.
- **New Game** records a positive current score as a completed run, clears the board, and immediately starts a new run. Game over also completes the run; the **Restart** control begins a fresh run.
- Moving the app to the background pauses the game and saves a non-empty board. The saved board and score are restored in a paused state on the next launch.
- Switching away from the game on a phone pauses an active run. Phone gameplay uses portrait orientation; changing orientation or resizing the board pauses a running game.
- Changing either generated-number bound starts a fresh board. Base speed and theme changes apply directly.
- Tablet and desktop layouts support portrait and landscape orientations.
- The current positive score appears in Score History only when it qualifies for the top 10. It is marked **Current** while in progress; completed entries retain their effective speed and Phone, Tablet, or Desktop layout label. Reaching a new Top 10 position shows a short **Top 10!** celebration on the board. **Clear History** removes completed-run history and resets the saved highest score to the current game score.

## Features

- Two matching systems: edge-or-corner equal groups and turning orthogonal consecutive chains
- Fixed five-column board on phone, tablet, and desktop, with square size derived from the board width
- Cascade multipliers with floating point indicators
- Cartoon-style celebrations for every speed increase and each 1,000-point milestone, shown one after another without overlapping when both fire together
- Device-local highest score, paused board, and top-10 completed-run history
- Live top-10 preview when the current score qualifies
- Configurable base speed from `0.20x` to `1.50x`
- Configurable minimum and maximum generated values
- System, light, and dark themes
- Adaptive phone, tablet, and desktop layouts (phone: Game/Settings top tabs; tablet/desktop: settings side panel titled Settings or Controls)
- Settings tabs for Controls, Score History, Information, and Help
- In-app feedback and bug-report form with app, platform, orientation, and layout diagnostics, plus a server response panel
- Hosted-submission viewer in the Information tab (entries filtered to this app)
- Opt-in **Upload App Data** button in the Information tab with a confirmation dialog
- Built-in How to Play reference in the Help tab covering controls, clears, scoring, cascades, speed milestones, saved runs, layouts, settings, Privacy Policy, and support/upload flows
- Animated startup splash screen
- **Privacy Policy** — the shield icon in the top bar (phone/tablet AppBar) or the side-panel header (tablet/desktop) opens the policy in a dialog over the current screen, with no network request. It shows the policy text plus an App information tile (programmer, package name, version, date updated). Close the dialog to return to the app.

Game state and score data use local preferences and do not require an account. There is no automatic cloud sync. Once per launch, the app posts only its app name, package name, developer name, and build date to the developer website. The Information tab connects to the configured support host when sending feedback or loading hosted submissions, and includes an opt-in **Upload App Data** button that sends the persisted best score, score history, and paused-game snapshot as CSV alongside the app identity fields to `https://stefanronnkvist.com/appdata.php` only after you confirm. The upload is published in the public, read-only listing at `https://stefanronnkvist.com/appdata.csv` (the CSV itself is not a write target). The uploader is implemented in `lib/services/app_data_uploader.dart`; the self-contained `uploadCurrentAppDataCsv()` entry point returns `bool` and never throws. Because the same form fields were used for the upload, the public listing includes the developer name and build date too.

## Store Listing

Google Play copy is maintained in [`store_listing/`](store_listing/):

- [`store_listing/google_play_short_synopsis.txt`](store_listing/google_play_short_synopsis.txt) — the short description used on the store listing.
- [`store_listing/google_play_long_synopsis.txt`](store_listing/google_play_long_synopsis.txt) — the full description, kept within the 4000-character Google Play limit.

`assets/play_store_512.png` is bundled as a Flutter asset. The short and long copy target Google Play's 80-character and 4000-character limits respectively.

## Tech Stack

- Flutter
- Dart SDK 3.12+
- Material 3
- `shared_preferences` for local board, best score, and top-10 history persistence
- `package_info_plus` for resolving the on-device package name in support submissions
- `http` for posting feedback, loading hosted submissions, and the opt-in app-data upload
- `msix` (dev dependency) for Windows Store packaging

## Getting Started

### Prerequisites

- Flutter SDK installed and available in PATH
- A supported target toolchain (Android Studio, Xcode, Visual Studio for Windows desktop, etc.)

### Install Dependencies

```powershell
flutter pub get
```

### Run in Debug Mode

```powershell
flutter run
```

## Build Targets

The project includes task definitions for common release builds.

### Android APK (Release)

```powershell
flutter build apk --release
```

### Android App Bundle (Release)

```powershell
flutter build appbundle --release
```

### Web

```powershell
flutter build web
```

### Windows

```powershell
flutter build windows
```

### MSIX (Windows Package)

```powershell
dart run msix:create --build-windows=false
```

## Android Signing Notes

- Release signing is configured in `android/app/build.gradle.kts` and reads values from `android/key.properties`.
- On Windows, use forward slashes for the `storeFile` path in `key.properties`.
- Verify signing setup with:

```powershell
android/gradlew.bat :app:signingReport
```

## Project Structure

```
lib/
  main.dart                  entry point, startup app-data report, splash bootstrap
  app/
    main_app.dart            adaptive layout shell, theme, score history, settings wiring
    splash_screen.dart       animated splash
  game/
    falling_squares_area.dart  game loop, spawning, input, clears, scoring, pause save/restore
    falling_square.dart        mutable square model
  settings/
    settings_tab.dart        Controls, Score History, Information, Help tabs
    privacy_policy_tab.dart  Privacy Policy dialog (policy sections + metadata tile)
    score_history_entry.dart score-history model and JSON
    contact_page.dart        feedback form with diagnostics (POSTs to contact.php)
    submissions_csv_page.dart hosted-submission viewer (GETs submissions.csv)
  services/
    app_metadata.dart        single source of truth: app name, developer, package name,
                             versions, build date
    app_data_reporter.dart   startup identity POST to appdata.php
    app_data_uploader.dart   opt-in saved-data CSV upload
```

- `store_listing/`: Google Play listing copy
- `scripts/`: release build, version bump, and cleanup helper scripts (shared logic in `scripts/common.ps1`)
- `tool/`: Android release-lock preclean and dependency snapshot helpers
- `test/`: unit and widget tests for gameplay, persistence, and responsive layout
- `assets/`: bundled store icon and `APPDATA_REPORTING.md` startup-report spec
- `android/`, `ios/`, `web/`, `windows/`, `linux/`, `macos/`: platform targets
- `pubspec.yaml`: dependencies, Flutter package version, and MSIX configuration

#### Simplified structure

- One metadata module: `lib/services/app_metadata.dart` holds every identity and version constant (display name, developer, package name, `appVersion`, `appBuildNumber`, `appAabVersion`, `appMsixVersion`, `resolveBuildDate`, `resolveFullPackageName`). The Privacy Policy tile, the startup report, the opt-in upload, and the feedback form all import it.
- `FloatingPoints` lives inside `falling_squares_area.dart` (its only consumer).
- The Privacy Policy dialog lives in `lib/settings/privacy_policy_tab.dart` alongside the other settings pages; the separate `widgets/` folder is gone.
- The Help tab is built from one `_helpSections` list of `(icon, title, body)` tuples instead of ten repeated `ListTile` blocks.
- `SettingsTab` no longer takes unused square-size or game-area-width inputs; the game board computes its own size from the measured play-area width.
- `main_app.dart` passes the `MaterialApp`-level `navigatorContext` to every theme lookup, so side panels, headers, and dialogs follow the selected light/dark theme.
- All network calls (startup report, contact form, hosted submissions, app-data upload) live in `lib/services/` and `lib/settings/` and remain unchanged.

### Network endpoints

| Feature | Method | Endpoint |
| --- | --- | --- |
| Startup identity report | POST `form-urlencoded` | `https://stefanronnkvist.com/appdata.php` |
| Feedback form | POST `form-urlencoded` | `https://stefanronnkvist.com/contact.php` |
| Hosted submissions | GET | `https://stefanronnkvist.com/submissions.csv` |
| Opt-in app-data upload | POST `form-urlencoded` | `https://stefanronnkvist.com/appdata.php` (public result: `appdata.csv`) |

## Version

| Target | Version |
| --- | --- |
| Flutter package (`pubspec.yaml`) | `0.1.89+90` |
| MSIX package (`msix_config.msix_version`) | `1.89.90.0` |
| In-app metadata (`lib/services/app_metadata.dart`) | `0.1.89` / `90` |
| Privacy Policy metadata (`lib/services/app_metadata.dart`) | `0.1.89` |
| Android package name | `com.stefanronnkvist.paid.squarenumber` |

`scripts/bump-version.ps1` updates package version metadata in `pubspec.yaml`, `android/local.properties`, and `lib/services/app_metadata.dart`. It does not edit this README; update the version table above by hand.

## Documentation Maintenance

Keep this README, the Help tab in `lib/settings/settings_tab.dart`, and the Google Play copy in `store_listing/` aligned with the rules and settings implemented by the game. Google Play limits the short and long descriptions to 80 and 4000 characters respectively. Verify those limits with a character count of the two `store_listing/` files, then run `flutter analyze` and `flutter test`; there is no automated docs audit.

### Release flow

```powershell
pwsh -NoProfile -ExecutionPolicy Bypass -File scripts/bump-version.ps1
```

The version script updates `pubspec.yaml`, `android/local.properties`, and `lib/services/app_metadata.dart`. After running it, update the README version table and verify the Google Play descriptions by hand. Use `scripts/build-release.ps1 -Target apk|appbundle|msix` or `scripts/build-apk-release.ps1` for shipping builds.

## License

No license file is currently included. Add a `LICENSE` file if you plan to distribute publicly.
