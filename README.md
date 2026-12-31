# GroomGo

A Flutter pet grooming booking and management application built with Material 3 (light and dark themes), Riverpod state management, GoRouter navigation, and offline-first local persistence.

- **App Name:** GroomGo
- **Package ID:** `com.example.groomgo`
- **Version:** `1.0.0`
- **SDKs:** Flutter `3.50.4`, Dart `3.14.4`, Android SDK `36.0.0`
- **Target Platforms:** Android, Web

## Features

- **Design System:** Material 3 light, dark, and system theme switching with reusable buttons, cards, inputs, navigation, loading skeletons, empty states, error states, and animations.
- **Onboarding & Auth:** Splash screen (hydrates offline state), onboarding flow, welcome screen, login, and registration with form validation.
- **Home Dashboard:** Welcome header, pet cards, grooming category strip, upcoming booking card, promotional carousel, quick actions, and unread notification badge.
- **5-Tab Bottom Navigation:** Persistent `StatefulShellRoute.indexedStack` across Home, Bookings, My Pets, Schedule, and Profile.
- **Pet Management & Details:** Create, edit, delete, search, and filter dogs and cats with breed catalog, age, weight, gender, profile photos (`image_picker`), grooming preferences, allergies, special instructions, and grooming history.
- **Grooming Packages:** Basic Bath, Full Grooming, Nail Care, Tick Treatment, and Premium Spa with descriptions, configurable size-based pricing, and package details.
- **Appointment Booking:** Validated 6-step booking flow (pet, package/size, date/time slot, Home Service or In-Studio address with saved-address fill and 6-digit pincode validation, special instructions, promo codes `PAW20`, `GROOM10`, `SPA150`).
- **Booking Management:** Confirmation screen, booking history, booking detail view, status badges/timeline, rescheduling, and cancellation.
- **Groomer Profiles:** 4 sample groomer profiles with bundled portraits, experience, ratings, and contact details (clearly labeled as `SAMPLE` data).
- **Arrival Tracking:** Status timeline, estimated arrival time, and interactive simulated map view (clearly labeled `SIMULATED GPS`).
- **Before & After Photos:** Upload photos, gallery view, interactive slider/side-by-side comparison, linked to pets and bookings.
- **Grooming History:** Aggregated timeline of completed appointments, pet notes, packages, and linked before/after photos.
- **Recurring Schedules:** Breed-based grooming recommendations, configurable frequency, preferred dates, and next-appointment reminders.
- **Local Notifications:** In-app notification center for booking confirmations, upcoming appointments, and recurring schedules with unread count and category preferences.
- **Profile & Settings:** Edit profile, saved addresses management, notification preferences, theme switching, help, and about screens.
- **Offline-First Persistence:** Local storage via `LocalDatabaseService` (`SharedPreferences`, schema v1) persisting pets, bookings, schedules, notifications, photos, addresses, profile, and theme settings across restarts.

## Project Structure

```text
.
├── Source-Code/              # Flutter application source (Android & Web)
│   ├── lib/                  # Screens, widgets, models, controllers, data, theme, routing
│   ├── test/                 # Unit and widget test suite (47 tests)
│   ├── assets/images/        # Bundled sample groomer portraits and before/after photos
│   └── android/              # Android configuration (com.example.groomgo)
├── apk/
│   └── groom_go-1.0.0.apk    # Verified Android release APK build
├── assets/
│   └── screenshots/          # Screenshot directory (currently empty; no device attached)
├── IMPLEMENTATION_PLAN.md    # Initial project plan draft
├── CHANGELOG.md              # Commit progression changelog
└── README.md                 # This file
```

## Setup, Test & Build

Run commands from `Source-Code/`:

```powershell
# Install dependencies
flutter pub get

# Static analysis
flutter analyze --fatal-infos

# Run tests
flutter test

# Run on Web
flutter run -d chrome --web-port=8080

# Build Android release APK
flutter clean
flutter pub get
flutter build apk --release
```

## Verified Build & QA Results

| Check | Result |
| --- | --- |
| `flutter analyze --fatal-infos` | **No issues found** |
| `flutter test` | **47/47 passed** |
| Android release APK build | **Succeeded** (`214.5s`) |
| APK Path | `apk/groom_go-1.0.0.apk` |
| APK Size | `60,951,391` bytes (`58.13 MB`) |
| APK SHA-256 | `1054FCA6FD04D7204A011835D920327DD93FC9F1F577C64525FFE2E688AEEABE` |
| Git HEAD | `57fe65e` (`origin/main` in sync prior to README update) |
| Device Install / Launch | **Not performed** (no Android device or emulator connected via `adb devices`) |
| Final Screenshots | **Not captured** (`assets/screenshots/` contains only `.gitkeep`) |

## Known Limitations

- **No device verification:** `adb devices` reported no connected Android devices or emulators, so the release APK was not installed or launched on a device during final QA.
- **No final screenshots:** Screenshots were not captured because no device/emulator is available.
- **Debug signing:** The release APK uses `signingConfigs.getByName("debug")` and must be signed with a release keystore before Play Store distribution.
- **Sample & simulated data:** Groomer profiles and bundled photos are sample data, and arrival tracking uses simulated GPS rather than live location services.
- **Local-only storage:** Persistence uses `SharedPreferences` via `LocalDatabaseService`; there is no remote backend, real authentication server, or push notification gateway.
- **APK size warning:** `apk/groom_go-1.0.0.apk` (`58.13 MB`) exceeds GitHub's 50 MB recommended file-size threshold (pushed with a `GH001` warning).
- **Windows desktop build:** Visual Studio C++ workload is not installed; supported targets in this environment are Android and Web.
- **Initial plan note:** `IMPLEMENTATION_PLAN.md` reflects the initial salon-booking draft created prior to clarifying the pet-grooming domain in Prompt 6.
