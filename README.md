# Listix

[![CI](https://github.com/nmenag/listix/actions/workflows/ci.yml/badge.svg)](https://github.com/nmenag/listix/actions/workflows/ci.yml)
[![PR Checks](https://github.com/nmenag/listix/actions/workflows/pr_checks.yml/badge.svg)](https://github.com/nmenag/listix/actions/workflows/pr_checks.yml)
[![Release](https://github.com/nmenag/listix/actions/workflows/release.yml/badge.svg)](https://github.com/nmenag/listix/actions/workflows/release.yml)

A fast, minimalist, **offline-first** shopping and checklist mobile application built with Flutter, Dart 3, Material 3, SQLite local persistence, Riverpod, and real-time collaboration through a pluggable backend adapter.

<p align="center">
  <img src="assets/screenshots/screenshot_1_home.jpg" width="18%" />
  <img src="assets/screenshots/screenshot_2_checklist.jpg" width="18%" />
  <img src="assets/screenshots/screenshot_3_share.jpg" width="18%" />
  <img src="assets/screenshots/screenshot_4_dark_mode.jpg" width="18%" />
  <img src="assets/screenshots/screenshot_5_privacy.jpg" width="18%" />
</p>

---

## 🎯 Overview & Vision

Listix is engineered for high-speed, everyday grocery and checklist management with an uncompromising commitment to local performance and seamless real-time collaboration:
- **Offline-First (Local SQLite)**: Instant operations with zero input lag. All lists and items are persisted locally on your device in SQLite. No network connection is needed to organize your private lists.
- **Offline Backup & Restore**: Export lists to JSON, CSV, or formatted Plain Text. Restore backups safely with overwrite or merge options using Android Storage Access Framework (SAF) and native share sheets.
- **Real-Time Collaboration**: Share lists with friends and family using a secure invite link or code. Changes sync instantly across all devices using Socket.IO Realtime synchronization.
- **Native Sharing & Deeplinks**: Share formatted lists directly through WhatsApp or Native Email, or copy an invite link. Integrated with app deeplinks to join a shared list seamlessly.
- **Dark Mode, Light Mode & System Default**: Tailored Material 3 themes with an intuitive appearance switcher in Settings.
- **Bilingual (English & Spanish)**: Full internationalization support with instant in-app language switching and system locale fallback.
- **App Store Optimization (ASO)**: Optimized metadata, keyword targeting, and concise benefit-driven microcopy (see [ASO Strategy](docs/ASO_COPY_OPTIMIZATION.md)).
- **Automated GitHub Releases**: CI/CD release workflow to build release APKs and App Bundles (AAB) with automated changelogs.

---

## 📱 Feature Scope

| Screen / Flow | Description |
| :--- | :--- |
| **1. Home / Lists Overview** | Scalable `ListixLogo` header, Settings action shortcut, list cards (with grid/list layout toggle), real-time pending progress badges, pull-to-refresh local reload, and swipe-to-delete. |
| **2. List Detail (ToDo Style)** | Header with list title, rename shortcut, share sheet trigger, real-time presence indicators, pending/completed counter with progress bar, and instant quick-add bottom bar. |
| **⚡ Quick Item Add** | Bottom input bar. Type item title and submit to immediately append to SQLite and broadcast via the backend without leaving the keyboard. |
| **✓ Interactive Items** | Animated custom checkbox, strikethrough typography animation, opacity dimming for finished items, collapsible completed group, and swipe-to-delete. |
| **3. Create / Edit List** | Minimalist single-input focus screen for creating or renaming lists. |
| **4. Share List (Modal Sheet)** | One-tap sharing to invite collaborators via a secure link to join and sync the list in real-time. |
| **5. Join Invite / Collaboration** | Invite screen to accept invitations via deeplink or manual code entry. |
| **6. Settings & Appearance** | Appearance selector, language switcher, Backup shortcut, Privacy Policy, Terms of Service, version info, and Ads/Notifications configuration. |
| **7. Backup & Restore** | Export lists to JSON, CSV, or Plain Text summary. Restore backups safely with overwrite or merge strategies via Android Storage Access Framework (SAF) or native sharing. |

---

## 🏗️ Architecture & Project Structure

Listix adheres to **Feature-First Clean Architecture**:

```text
lib/
├── main.dart                               # App bootstrap with ProviderScope
└── src/
    ├── app.dart                            # MaterialApp.router with themeMode & localization delegates
    ├── routing/                            # Declarative navigation with GoRouter
    │   ├── app_router.dart
    │   └── routes.dart
    ├── features/
    │   ├── about/                          # About screen & metadata
    │   ├── ads/                            # Google Mobile Ads integration
    │   ├── backup/                         # Full backup, JSON/CSV export, SAF & restore
    │   ├── collaboration/                  # Realtime collaboration, presence, and invite tokens
    │   ├── lists/                          # Core list management domain, SQLite repo & UI
    │   ├── notifications/                  # Local notifications management
    │   ├── settings/                       # Theme mode & app preferences
    │   └── sync/                           # Background synchronization coordination
    └── core/                               # Cross-cutting foundational modules
        ├── config/                         # App environment and API config
        ├── localization/                   # Bilingual strings & language switcher
        ├── network/                        # HTTP client and authentication session service
        ├── services/                       # URL launcher service
        ├── storage/                        # SQLite AppDatabase and table definitions
        ├── theme/                          # Material 3 Teal/Slate palette, dark/light themes & controller
        └── widgets/                        # Reusable core widgets (logo, empty states, sync indicator)
```

---

## 🛠️ Running in Development

Requires the Flutter SDK (Dart `^3.9.0`, see `pubspec.yaml`) and a connected device or emulator (`flutter devices`).

```bash
flutter pub get
```

Provide the backend URL with `--dart-define=API_BASE_URL=<url>` on every `flutter run` and build. Without it the app runs local-only (no sync or sharing).

> [!NOTE]
> Android builds define Gradle product flavors (`dev`, `preview`, `prod`). Always pass `--flavor dev` (or your target flavor) when running or debugging on Android; omitting `--flavor` causes Gradle to assemble all flavors without generating the default unflavored `app-debug.apk`.

```bash
flutter run --flavor dev --dart-define=API_BASE_URL=<backend-url>
flutter run --flavor dev -d <device-id> --dart-define=API_BASE_URL=<backend-url>   # pick one from `flutter devices`
```

- **Flavors & Environments**:
  - `dev` (default for local development): `--flavor dev --dart-define=APP_ENV=dev` (debug suffix `.debug`, app name "Listix Dev")
  - `preview` (staging/testing): `--flavor preview --dart-define=APP_ENV=preview` (suffix `.preview`, app name "Listix Preview")
  - `prod` (production): `--flavor prod --dart-define=APP_ENV=prod` (app name "Listix")
- `APP_ENV` (`dev` default, `preview`, `prod`) controls ads (AdMob):
  - `dev` / `preview`: Google's official AdMob **test** app and ad unit IDs (mock ads, safe to click).
  - `prod`: real AdMob IDs supplied at build time. Ads stay disabled in `prod` unless all three are set:
    ```bash
    flutter build appbundle --flavor prod --release \
      --dart-define=APP_ENV=prod \
      --dart-define=ADMOB_APP_ID=ca-app-pub-XXXX~YYYY \
      --dart-define=ADMOB_BANNER_ID=ca-app-pub-XXXX/YYYY \
      --dart-define=ADMOB_INTERSTITIAL_ID=ca-app-pub-XXXX/YYYY
    ```
    `ADMOB_APP_ID` is also injected into the Android manifest for the `prod` flavor (falls back to the test app ID when missing).
- Hot reload: press `r` in the `flutter run` terminal; hot restart: `R`. Run on two devices against the same backend to try sharing and realtime sync.
- Release builds: see `build-aab.sh`.
- For a local backend: run it locally and use `--dart-define=API_BASE_URL=http://10.0.2.2:3000` (Android emulator) or `http://localhost:3000` (desktop). Plain `http://` is allowed in debug builds only.

---

## 🧪 Testing & Quality Assurance

The test suite covers unit, widget, and integration tests across all features with a strict **100% test coverage** requirement enforced via CI:

```bash
# Run all unit and widget tests
flutter test --dart-define=API_BASE_URL=http://localhost:3000

# Run test suite and generate coverage profile
flutter test --dart-define=API_BASE_URL=http://localhost:3000 --coverage test/all_tests_coverage.dart

# Enforce strict 100% test coverage verification
dart run tool/verify_coverage.dart

# Run static code analysis
flutter analyze

# Verify code formatting
dart format --output=none --set-exit-if-changed .
```

---

## 📄 License

MIT License. Designed and built with Flutter and SQLite.
