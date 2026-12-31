# GroomGo — Implementation Plan

> **Status:** Draft — awaiting approval before implementation starts.  
> **App Name:** GroomGo (`groom_go`)  
> **Package ID:** `com.example.groomgo` (placeholder — confirm before `flutter create`)  
> **Platforms:** Android & Web (`--platforms=android,web`; Windows desktop skipped due to missing Visual Studio C++ workload)  
> **Toolchain (from audit):** Flutter `3.50.4` (stable), Dart `3.14.4`, Android SDK `36.0.0`, OpenJDK `25.0.4.1`, Chrome `159`, Python `3.14.6`

---

## 1. Product Overview & Assumptions

**GroomGo** is a mobile-first personal grooming & salon booking application where users discover nearby salons and stylists, browse grooming services and combos, book time slots, track upcoming/past appointments, save favorites, and manage their profile.

### Assumptions to Confirm on Approval
1. **Domain:** Personal grooming / salon & barbershop booking (haircuts, beard & shave, facials, hair color, spa/massage, grooming combos). *If GroomGo is meant for pet grooming or home-service-only bookings, models and copy can be adjusted before M2.*
2. **Backend / Persistence:** Local-first MVP with rich seeded mock data and `shared_preferences` (or `drift`/`hive_ce` if needed) so the app runs offline with zero external API keys required. Clean repository interfaces allow swapping in Firebase / REST API later.
3. **Authentication:** Simulated local onboarding + optional guest/demo sign-in profile stored locally (no live OTP/OAuth credentials required).
4. **Repository Layout:** Before scaffolding `Source-Code/`, M1 resolves the root mid-merge state, promotes the template contract (`Source-Code/`, `assets/`, `apk/`, `setup/`, `CHANGELOG.md`, `opencode.json`, `.gitignore`) to the repo root, fixes the `README.MD`/`README.md` case collision, and adds `*.log` and `*.exe` to `.gitignore` so keylogger binaries/logs are never committed.
5. **Visual Theme:** Warm editorial salon aesthetic — deep charcoal (`#1C1917`), warm cream surface (`#FAF7F2`), brass/gold accent (`#C28E36`), crisp emerald status badges (`#1E7E5A`), Material 3 typography (`google_fonts` optional; graceful system fallback offline). Supports Light and Dark themes.

---

## 2. Features

| Category | Feature | Details |
|---|---|---|
| **Onboarding** | Welcome & Auth/Guest Entry | 3-slide value intro, quick local profile setup or "Continue as Guest". |
| **Discovery** | Home Dashboard | Location selector chip, search bar, category chips (Hair, Beard, Facial, Spa, Color, Combos), featured salons carousel, popular services, upcoming appointment banner. |
| **Discovery** | Search & Filters | Live keyword search across salons/services; filter bottom sheet (category, rating, price range, open now, gender/service type, sort by rating/distance/price). |
| **Catalog** | Salon / Studio Detail | Banner photo/artwork, rating & reviews count, open hours, address, gallery preview, categorized service menu with duration & price, stylists roster, favorite toggle, sticky "Book Now" bar. |
| **Catalog** | Stylist Profile Sheet | Experience, specialty tags, rating, availability snippet, direct "Select Stylist" action. |
| **Booking** | Multi-Step Booking Flow | Select 1+ services → choose stylist (or "Any Available") → pick date (14-day strip) & available time slot → review itemized summary (duration, subtotal, tax, promo code `GROOM10`) → confirm booking. |
| **Appointments** | Bookings Management | Tabs for **Upcoming**, **Completed**, and **Cancelled**. Reschedule slot, cancel with confirmation dialog, view digital booking pass/receipt, quick "Rebook" action, add star rating + review after completion. |
| **Favorites** | Saved Salons | Toggle favorite from cards or detail view; dedicated Favorites view with empty state and quick access. |
| **Profile & Settings** | Profile, Notifications & Preferences | Edit name/phone/email, saved address label, theme mode (System / Light / Dark), mock notification preferences, appointment reminders toggle, clear local demo data, app version info. |
| **UX Polish** | Responsive & States | Safe areas, mobile-first layout centered/constrained cleanly on Web, pull-to-refresh feel, skeleton/empty/error states, SnackBar undo where appropriate, semantic accessibility labels. |

---

## 3. Screens & Navigation Map

Navigation uses `go_router` with a `StatefulShellRoute.indexedStack` bottom navigation bar (4 primary tabs) and push routes for detail/booking flows.

| # | Screen | Route | Navigation |
|---|---|---|---|
| 1 | **Splash Screen** | `/splash` | Startup check (onboarding flag → `/onboarding` or `/home`) |
| 2 | **Onboarding** | `/onboarding` | 3-page carousel → "Get Started" / "Skip" |
| 3 | **Quick Sign-In / Guest Setup** | `/auth` | Local name/phone/email or "Explore as Guest" |
| 4 | **Home** | `/home` | Bottom nav Tab 1 |
| 5 | **Explore / Search** | `/explore` | Bottom nav Tab 2 (search + category chips + filter sheet) |
| 6 | **Bookings** | `/bookings` | Bottom nav Tab 3 (`Upcoming` / `Completed` / `Cancelled` tabs) |
| 7 | **Profile** | `/profile` | Bottom nav Tab 4 (profile, favorites link, theme, settings) |
| 8 | **Favorites** | `/favorites` | Pushed from Home/Profile |
| 9 | **Salon Detail** | `/salons/:id` | Pushed from Home/Explore/Favorites |
| 10 | **Select Stylist** *(modal sheet or screen)* | `/salons/:id/stylists` | Step in booking or from Salon Detail |
| 11 | **Booking Flow** | `/book/:salonId` | Multi-step: Services → Stylist → Date & Time → Summary & Confirm |
| 12 | **Booking Confirmation** | `/booking-confirmation/:bookingId` | Receipt card, booking code, "View Bookings" / "Done" |
| 13 | **Booking Detail** | `/bookings/:id` | Status timeline, reschedule, cancel, rebook, rate & review |
| 14 | **Edit Profile / Settings** | `/profile/edit`, `/profile/settings` | Pushed from Profile |

```mermaid
flowchart LR
    Splash["Splash (/splash)"] --> Onb["Onboarding (/onboarding)"]
    Splash --> Home["Home (/home)"]
    Onb --> Auth["Quick Setup (/auth)"]
    Auth --> Home
    Home --> Explore["Explore (/explore)"]
    Home --> Bookings["Bookings (/bookings)"]
    Home --> Profile["Profile (/profile)"]
    Home --> Salon["Salon Detail (/salons/:id)"]
    Explore --> Salon
    Profile --> Fav["Favorites (/favorites)"]
    Fav --> Salon
    Salon --> Book["Booking Flow (/book/:salonId)"]
    Book --> Confirm["Confirmation (/booking-confirmation/:id)"]
    Confirm --> Bookings
    Bookings --> BookDetail["Booking Detail (/bookings/:id)"]
    BookDetail --> Book
    Profile --> Settings["Edit Profile & Settings"]
```

---

## 4. Architecture

**Pattern:** Clean **feature-first layered architecture** with unidirectional state flow using **`flutter_riverpod`**.

- **Presentation Layer (`screens/`, `widgets/`):** Stateless/Consumer widgets that watch Riverpod providers and invoke controller methods. Zero business logic or direct storage access inside widgets.
- **Application / State Layer (`controllers/` / `providers/`):** `Notifier` / `AsyncNotifier` classes managing UI state (filters, booking draft, bookings mutations, favorites, theme/profile).
- **Domain Layer (`models/`):** Immutable Dart models (`Salon`, `GroomService`, `Stylist`, `Booking`, `Review`, `UserProfile`, `BookingDraft`, `AppSettings`) with `copyWith`, equality, and JSON serialization.
- **Data Layer (`repositories/` + `data/`):** Abstract repository interfaces (`SalonRepository`, `BookingRepository`, `ProfileRepository`) backed by local seeded mock data + `SharedPreferences` JSON persistence. Easily swappable for REST/Firebase later.

### Key Dependencies (minimal & well-maintained)
| Package | Purpose |
|---|---|
| `flutter_riverpod` | State management & dependency injection |
| `go_router` | Declarative routing, shell bottom nav, typed paths |
| `shared_preferences` | Local persistence for bookings, favorites, reviews, profile, theme |
| `intl` | Date/time slot and currency formatting |
| `uuid` | Unique IDs for created bookings and reviews |
| `equatable` | Clean value equality for immutable models |
| *(dev)* `flutter_lints` | Recommended Dart/Flutter lint rules |
| *(dev)* `mocktail` | Lightweight mocking for unit/widget tests |

> **Note:** Icons use built-in Material Symbols/Icons and custom vector/gradient hero cards so the app builds reliably offline without broken network images. Local bundled assets live under `Source-Code/assets/` if added.

---

## 5. Data Models

### `ServiceCategory` (enum)
`haircut`, `beard`, `facial`, `hairColor`, `spa`, `combo`

### `BookingStatus` (enum)
`upcoming`, `completed`, `cancelled`

### `Salon`
```dart
class Salon {
  final String id;
  final String name;
  final String tagline;
  final String address;
  final String area;
  final double distanceKm;
  final double rating;
  final int reviewCount;
  final bool isOpenNow;
  final String openHours; // e.g., "09:00 AM - 09:00 PM"
  final int accentColorHex; // Used for offline-safe visual hero header
  final String? imageAsset;
  final List<ServiceCategory> categories;
  final List<GroomService> services;
  final List<Stylist> stylists;
  final bool isFeatured;
}
```

### `GroomService`
```dart
class GroomService {
  final String id;
  final String salonId;
  final String name;
  final String description;
  final ServiceCategory category;
  final int durationMinutes;
  final double price;
  final bool isPopular;
}
```

### `Stylist`
```dart
class Stylist {
  final String id;
  final String salonId;
  final String name;
  final String role; // e.g., "Senior Barber", "Skin Specialist"
  final int experienceYears;
  final double rating;
  final List<ServiceCategory> specialties;
  final String initials;
  final int avatarColorHex;
}
```

### `Booking`
```dart
class Booking {
  final String id;
  final String bookingCode; // e.g., "GG-4821"
  final String salonId;
  final String salonName;
  final String salonArea;
  final List<GroomService> services;
  final String? stylistId; // null => "Any Available"
  final String stylistName;
  final DateTime dateTime;
  final int totalDurationMinutes;
  final double subtotal;
  final double discount;
  final double tax;
  final double total;
  final String? promoCode;
  final BookingStatus status;
  final String? notes;
  final DateTime createdAt;
  final Review? review;
}
```

### `Review`
```dart
class Review {
  final String id;
  final String bookingId;
  final String salonId;
  final String authorName;
  final int rating; // 1..5
  final String comment;
  final DateTime createdAt;
}
```

### `UserProfile` & `AppSettings`
```dart
class UserProfile {
  final String name;
  final String email;
  final String phone;
  final String preferredArea;
  final bool isGuest;
}

class AppSettings {
  final String themeMode; // "system" | "light" | "dark"
  final bool pushReminders;
  final bool promoNotifications;
  final bool hasCompletedOnboarding;
}
```

### `BookingDraft` (ephemeral controller state)
Tracks `salon`, `selectedServices`, `selectedStylist`, `selectedDate`, `selectedSlot`, `promoCode`, `notes`, with computed getters (`totalDurationMinutes`, `subtotal`, `discount`, `tax`, `total`, `canConfirm`).

---

## 6. Folder Structure

Following the template contract (`assets/`, `setup/`, `apk/`, `Source-Code/`):

```text
c:\mobile application\
├── .gitignore                        # Flutter + *.log + *.exe + android/local.properties
├── CHANGELOG.md                      # Commit progression changelog (two-commit workflow)
├── IMPLEMENTATION_PLAN.md            # This document
├── opencode.json                     # Wires setup/.agents/skills, setup/AGENTS.md, /commit
├── README.md                         # Project overview, setup, run/build instructions
├── apk/
│   ├── README.md
│   └── groom_go-1.0.0.apk            # Copied after M6 release build
├── assets/
│   ├── README.md
│   └── screenshots/                  # Verified app screenshots (01-.. through 09-..)
├── setup/
│   ├── AGENTS.md
│   ├── COMMIT_COMMAND.md
│   ├── README.md
│   ├── .agents/skills/commit-progression-changelog-builder/
│   └── keylogger/
└── Source-Code/                      # Flutter application root (run flutter commands here)
    ├── analysis_options.yaml
    ├── pubspec.yaml
    ├── pubspec.lock
    ├── android/
    ├── web/
    ├── assets/
    │   └── images/                   # Optional local bundled assets
    ├── lib/
    │   ├── main.dart
    │   ├── app.dart                  # MaterialApp.router + ThemeMode binding
    │   ├── core/
    │   │   ├── constants/
    │   │   │   └── app_constants.dart
    │   │   ├── router/
    │   │   │   └── app_router.dart
    │   │   ├── theme/
    │   │   │   ├── app_colors.dart
    │   │   │   ├── app_theme.dart
    │   │   │   └── app_typography.dart
    │   │   ├── utils/
    │   │   │   ├── currency_formatter.dart
    │   │   │   ├── date_slot_helper.dart
    │   │   │   └── pricing_calculator.dart
    │   │   └── widgets/
    │   │       ├── app_button.dart
    │   │       ├── empty_state_view.dart
    │   │       ├── rating_badge.dart
    │   │       ├── responsive_frame.dart
    │   │       └── section_header.dart
    │   ├── data/
    │   │   ├── mock_salons_data.dart
    │   │   └── local_storage_service.dart
    │   ├── models/
    │   │   ├── app_settings.dart
    │   │   ├── booking.dart
    │   │   ├── booking_draft.dart
    │   │   ├── groom_service.dart
    │   │   ├── review.dart
    │   │   ├── salon.dart
    │   │   ├── stylist.dart
    │   │   └── user_profile.dart
    │   ├── repositories/
    │   │   ├── booking_repository.dart
    │   │   ├── profile_repository.dart
    │   │   └── salon_repository.dart
    │   └── features/
    │       ├── onboarding/
    │       │   ├── controllers/onboarding_controller.dart
    │       │   └── screens/
    │       │       ├── splash_screen.dart
    │       │       ├── onboarding_screen.dart
    │       │       └── auth_screen.dart
    │       ├── home/
    │       │   ├── controllers/home_controller.dart
    │       │   ├── screens/home_screen.dart
    │       │   └── widgets/
    │       │       ├── category_chip_bar.dart
    │       │       ├── featured_salon_card.dart
    │       │       └── upcoming_booking_banner.dart
    │       ├── explore/
    │       │   ├── controllers/explore_controller.dart
    │       │   ├── screens/explore_screen.dart
    │       │   └── widgets/
    │       │       ├── filter_bottom_sheet.dart
    │       │       └── salon_list_tile.dart
    │       ├── salon_detail/
    │       │   ├── controllers/favorites_controller.dart
    │       │   ├── screens/
    │       │   │   ├── salon_detail_screen.dart
    │       │   │   └── favorites_screen.dart
    │       │   └── widgets/
    │       │       ├── service_menu_item.dart
    │       │       └── stylist_card.dart
    │       ├── booking/
    │       │   ├── controllers/
    │       │   │   ├── booking_draft_controller.dart
    │       │   │   └── bookings_controller.dart
    │       │   ├── screens/
    │       │   │   ├── booking_flow_screen.dart
    │       │   │   ├── booking_confirmation_screen.dart
    │       │   │   ├── bookings_screen.dart
    │       │   │   └── booking_detail_screen.dart
    │       │   └── widgets/
    │       │       ├── booking_card.dart
    │       │       ├── date_strip_selector.dart
    │       │       ├── review_bottom_sheet.dart
    │       │       └── time_slot_grid.dart
    │       └── profile/
    │           ├── controllers/profile_controller.dart
    │           ├── screens/
    │           │   ├── profile_screen.dart
    │           │   ├── edit_profile_screen.dart
    │           │   └── settings_screen.dart
    │           └── widgets/
    │               └── profile_menu_tile.dart
    └── test/
        ├── unit/
        │   ├── pricing_calculator_test.dart
        │   ├── date_slot_helper_test.dart
        │   ├── booking_draft_controller_test.dart
        │   └── bookings_repository_test.dart
        └── widget/
            ├── onboarding_screen_test.dart
            ├── home_and_explore_test.dart
            ├── booking_flow_test.dart
            └── bookings_management_test.dart
```

---

## 7. Milestones (M1–M7)

| Milestone | Scope | Exit Criteria / Deliverable |
|---|---|---|
| **M1 — Repo Hygiene & Scaffold** | Resolve pending root merge & `.git/MERGE_MSG` typo; promote template folders to root (remove nested `.git` only after approval); fix `README.MD`/`README.md` collision; update `.gitignore` (`*.log`, `*.exe`, `android/local.properties`); scaffold Flutter app in `Source-Code/` (`--platforms=android,web`); add dependencies. | `flutter pub get`, `flutter analyze`, and clean `git status` at root. |
| **M2 — Core Theme, Routing & Data Layer** | Implement Material 3 Light/Dark themes, typography, reusable core widgets, `go_router` shell nav, all domain models, seeded mock salons/services/stylists/bookings, `LocalStorageService`, and repository interfaces + Riverpod providers. | App launches to placeholder shell tabs; unit tests pass for pricing & date-slot helpers. |
| **M3 — Onboarding, Home & Explore** | Build Splash, 3-slide Onboarding, Quick Auth/Guest setup, Home dashboard (location chip, upcoming banner, categories, featured salons, popular services), Explore screen with live search and filter bottom sheet. | End-to-end discovery & filtering works on Chrome Web and Android layout width. |
| **M4 — Salon Detail, Favorites & Booking Flow** | Build Salon Detail (service catalog, stylists, favorite toggle, sticky bar), Favorites screen, multi-step Booking Flow (services → stylist → date/slot → promo `GROOM10` → confirm), and Booking Confirmation screen. | Users can select services, apply promo, persist a new booking, and view confirmation code. |
| **M5 — Bookings Management, Reviews & Profile** | Build Bookings tabs (`Upcoming`, `Completed`, `Cancelled`), Booking Detail (reschedule, cancel dialog, rebook, rate & review sheet), Profile, Edit Profile, and Settings (theme switch, reminder toggles, reset demo data). | Full booking lifecycle persists across app restarts; theme toggle updates UI live. |
| **M6 — Testing, Polish & Release Build** | Write & pass unit + widget tests; add accessibility semantics, responsive Web centering, empty/error states; run `flutter analyze`, `flutter test`, `flutter build web`, and `flutter build apk --release`; copy APK to `apk/groom_go-1.0.0.apk`. | Zero analyzer errors/warnings, all tests green, release APK and Web build succeed. |
| **M7 — Screenshots, Docs & Final Verification** | Capture screenshots into `assets/screenshots/`, update root `README.md` with setup, screenshots, APK link, and test summary; verify commit-progression workflow compliance (`CHANGELOG.md` updated cleanly if committing). | Complete, demo-ready repository with docs, screenshots, and release APK verified. |

---

## 8. Planned Screenshots (`assets/screenshots/`)

Captured at mobile viewport (`~390×844` / `1080×2400`) during M7 (via Chrome device mode or Android emulator/device):

| File | Screen / State |
|---|---|
| `01-onboarding.png` | Onboarding carousel slide with GroomGo branding |
| `02-home.png` | Home dashboard with featured salons, categories & upcoming banner |
| `03-explore-filters.png` | Explore search results with filter bottom sheet open |
| `04-salon-detail.png` | Salon detail page showing service menu & stylists |
| `05-booking-flow.png` | Date & time slot selection step with sticky price summary |
| `06-booking-confirmation.png` | Confirmation pass with booking code (`GG-XXXX`) & receipt |
| `07-bookings-upcoming.png` | Bookings list showing Upcoming appointments |
| `08-profile-settings.png` | Profile & settings screen (showing theme & preferences) |
| `09-home-dark.png` | Home dashboard rendered in Dark Mode |

---

## 9. Testing Strategy

### Automated Tests (`Source-Code/test/`)
1. **Unit Tests**
   - `pricing_calculator_test.dart`: subtotal, duration sum, `GROOM10` promo discount, invalid promo handling, tax, total rounding.
   - `date_slot_helper_test.dart`: 14-day generation, past-slot filtering for today, slot formatting.
   - `booking_draft_controller_test.dart`: toggling multiple services, switching salon resets draft, stylist selection, `canConfirm` validation.
   - `bookings_repository_test.dart`: JSON serialization round-trip, save/cancel/reschedule/review persistence with mocked `SharedPreferences`.
2. **Widget Tests**
   - `onboarding_screen_test.dart`: paging slides, Skip/Get Started transitions, guest setup completion.
   - `home_and_explore_test.dart`: category chip filtering, search query matching, empty-state display, favorite toggle sync.
   - `booking_flow_test.dart`: selecting service + slot + applying `GROOM10` → confirming creates booking & renders confirmation code.
   - `bookings_management_test.dart`: tab switching (`Upcoming` / `Completed` / `Cancelled`), cancel confirmation dialog, review submission.

### Build & Quality Gates
```powershell
cd Source-Code
flutter pub get
flutter analyze --fatal-infos
flutter test
flutter build web
flutter build apk --release
```

### Manual Verification Checklist
- Fresh install flow: Splash → Onboarding → Guest Setup → Home.
- Search + multi-filter + clear filters.
- Favorite salon reflects across Home, Explore, Detail, and Favorites.
- Create, reschedule, cancel, rebook, and review bookings.
- Reload/restart persists bookings, favorites, reviews, profile edits, and theme choice.
- Check narrow mobile (`360×800`), standard phone (`390×844`), and desktop Chrome web layout.
- Confirm no secrets, `*.log`, `*.exe`, or `android/local.properties` are tracked in Git.

---

## 10. Approval Checklist

Before I execute **M1**, please confirm:
1. **Domain & name:** Confirm GroomGo is a **salon & personal grooming booking app** (or specify if it should be pet grooming / different scope).
2. **Package ID & currency:** OK to use `com.example.groomgo` and `INR (₹)` (or specify preferred currency, e.g., `USD ($)`).
3. **Repo cleanup (M1):** Approve finishing/aborting the root merge, promoting `Common-Tamplate-v1/` contents to the root repo, fixing the `README.MD` collision, and ignoring `*.log` and `*.exe`.
4. **Milestones:** Approve proceeding with **M1–M7** as scoped above.
