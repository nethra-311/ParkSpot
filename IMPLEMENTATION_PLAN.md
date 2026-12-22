# ParkSpot — Implementation Plan

## 1. Goal (restated)

**App name:** ParkSpot (`parkspot`)

**Statement:** ParkSpot is a smart parking application that helps users find nearby parking locations, check available parking slots, view parking charges and reserve parking spaces. It is designed for vehicle owners who want to find parking easily and reduce the time spent searching for available spaces.

**Outcome:** Deliver a functional, responsive Flutter mobile application (Android + Web) with:
- An interactive parking map
- Parking availability dashboard
- Slot booking flow
- Booking history
- An admin interface to manage parking locations and availability

**Data stance (MVP):** Use clearly labelled **demonstration data** seeded locally on first launch. Parking availability is **simulated** (not real-time sensor data) and will be clearly labelled as simulated/demo in the UI. The application remains **offline-first where possible** (local data/persistence on-device). The data layer is structured behind repository interfaces so real-time sensor / API integration can replace the demo source later without rewriting the UI.

**Working folder:** `Source-Code/` (all `flutter` commands run here).

---

## 2. Screens and bottom navigation

### Bottom navigation (4 items)

| Tab | Icon | Screen | Purpose |
|---|---|---|---|
| Map | `map_outlined` | Parking Map | Interactive real-geographic map (Flutter Map + OpenStreetMap) with tappable parking-location markers, quick status/price preview, “Book” CTA |
| Availability | `dashboard_outlined` | Availability Dashboard | Summary cards + filterable list of locations/slots, live demo availability counts, charges |
| Bookings | `confirmation_number_outlined` | My Bookings / History | Upcoming + past bookings, status, cancel (demo), booking details |
| Admin | `admin_panel_settings_outlined` | Admin | Manage demo locations/slots: add/edit location, toggle availability, update charges/slot counts |

### Additional screens (navigated, not tabs)

| Screen | Reached from | Purpose |
|---|---|---|
| Location detail | Map marker / Dashboard card | Location info, slot list, charges, availability breakdown |
| Book slot | Location detail / Dashboard | Select slot/vehicle type/time window, confirm reservation (demo) |
| Booking confirmation | Book slot | Reservation summary + booking ID |
| Booking detail | Booking history | Full booking record, status, cancel action |
| Admin location form | Admin | Add/edit a parking location (name, area, total slots, price, type) |
| Splash / app shell | App start | Loads demo data + theme, then shows bottom-nav shell |

**No login** (not required by the statement). A local “demo user” profile is used for bookings.

---

## 3. Data model and local persistence (offline-first)

### Models (`lib/models/`)

| Model | Key fields | Notes |
|---|---|---|
| `ParkingLocation` | `id`, `name`, `address`, `area`, `latitude`, `longitude`, `totalSlots`, `availableSlots`, `pricePerHour`, `vehicleTypes`, `amenities`, `isActive`, `lastUpdated` | `latitude/longitude` used for map marker placement; demo coordinates |
| `ParkingSlot` | `id`, `locationId`, `label` (e.g. A-01), `type` (car/bike/ev), `isAvailable`, `floor` | Per-location slot inventory |
| `Booking` | `id`, `locationId`, `locationName`, `slotId`, `slotLabel`, `vehicleNumber`, `vehicleType`, `startTime`, `endTime`, `totalCharge`, `status` (confirmed/completed/cancelled), `createdAt` | Stored locally; demo booking lifecycle |
| `ParkingStats` (derived) | totals/available/occupied/revenue-demo | Computed from locations + bookings for dashboard |

### Demo data (`lib/data/`)
- `demo_parking_data.dart` — clearly labelled hardcoded seed list (6–8 locations, varied availability/prices/areas). Each record marked as demo in-code and in UI (`Demo data` badge).
- Seed includes realistic Indian-city-style parking examples (malls, metro, hospital, market) with coordinates for map placement.

### Persistence (offline-first)
- **Primary:** `shared_preferences` for storing JSON-serialized locations, slots, and bookings on-device (works on Android + Web).
- **Approach:** Repository pattern.
  - `ParkingRepository` (abstract interface) — `getLocations()`, `updateLocation()`, `getSlots()`, `updateSlot()`, etc.
  - `BookingRepository` (abstract interface) — `createBooking()`, `getBookings()`, `cancelBooking()`.
  - `LocalParkingRepository` / `LocalBookingRepository` — shared_preferences-backed implementations, seeded from demo data on first run.
- **Future real-time path:** swap/add `RemoteParkingRepository` (REST/WebSocket/sensor feed) behind the same interface; UI and models remain unchanged. A `DataSourceMode` flag (`demo` / `live`) is reserved in config.

### State management
- Lightweight `provider`/`ChangeNotifier` (or simple built-in `ValueNotifier`/`InheritedNotifier`) for app state — keeps dependencies minimal and Flutter-template-friendly. (Final choice confirmed at M1; default: `provider`.)

---

## 4. Theme and folder-by-folder file structure

### Theme (Material 3, light + dark)
- `ColorScheme.fromSeed(seedColor: const Color(0xFF1565C0))` (parking-blue) + accent green for “available”, amber for “limited”, red for “full”.
- Material 3 (`useMaterial3: true`), light and dark `ThemeData`.
- Consistent card shapes, spacing, typography, and status chips.
- Responsive layouts: `LayoutBuilder`/`Wrap`/grid for dashboard; map and lists adapt to width (web/mobile).

### Planned `lib/` structure

```
Source-Code/
  lib/
    main.dart                         # App entry, theme mode, providers
    app.dart                          # MaterialApp, theme config, routes
    config/
      app_constants.dart              # App name, demo-data label, keys
      app_routes.dart                 # Named route constants
    theme/
      app_theme.dart                  # Light/dark Material 3 ThemeData
      app_colors.dart                 # Status/brand colors
    models/
      parking_location.dart
      parking_slot.dart
      booking.dart
    data/
      demo_parking_data.dart          # Clearly labelled demo seed data
    repositories/
      parking_repository.dart         # Abstract interface
      booking_repository.dart         # Abstract interface
      local_parking_repository.dart   # SharedPreferences + demo seed
      local_booking_repository.dart   # SharedPreferences
    state/
      parking_provider.dart           # Locations/slots state + admin actions
      booking_provider.dart           # Booking state
      app_state.dart                  # Theme mode / app-level state
    screens/
      shell/
        app_shell.dart                # Bottom navigation shell
      map/
        parking_map_screen.dart       # Interactive map view
      dashboard/
        availability_dashboard_screen.dart
      booking/
        book_slot_screen.dart
        booking_confirmation_screen.dart
      history/
        booking_history_screen.dart
        booking_detail_screen.dart
      admin/
        admin_screen.dart
        admin_location_form_screen.dart
      location/
        location_detail_screen.dart
    widgets/
      location_card.dart
      slot_status_chip.dart
      availability_summary_card.dart
      booking_card.dart
      map_marker.dart                 # Interactive marker widget
      demo_data_banner.dart           # "Demo data" label
      empty_state.dart
    utils/
      formatters.dart                 # Currency/time formatting
      id_generator.dart
  test/
    widget_test.dart                  # Smoke test (updated)
    models_test.dart                  # Model serialization tests
  assets/
    screenshots/                      # (repo-level assets/screenshots used per instructions)
  pubspec.yaml
```

> Note: screenshots for the workflow are saved to the repo-level `assets/screenshots/` (per instructions), not inside `Source-Code/`.

---

## 5. Milestones (M1–M6)

Each milestone is a small, working, commit-ready increment. Each produces one screenshot and passes `flutter analyze` + `flutter test`.

| Milestone | Delivers | Screenshot (repo-level `assets/screenshots/`) | Verification |
|---|---|---|---|
| **M1 — App scaffold + theme + shell** | Flutter project created in `Source-Code/`, Material 3 light/dark theme, bottom-nav shell (4 tabs), placeholder screens, demo-data banner, app constants/routes. App runs on Chrome. | `01-app-shell-home.png` — app shell / map placeholder with bottom nav visible | `flutter analyze` (0 errors), `flutter test` (smoke test passes) |
| **M2 — Data models + demo data + local persistence** | Models (`ParkingLocation`, `ParkingSlot`, `Booking`), demo seed data (clearly labelled), repository interfaces + local SharedPreferences implementations, provider/state wiring, unit tests for model serialization. | `02-availability-dashboard.png` — dashboard showing demo locations/stats (data-driven) | `flutter analyze`, `flutter test` (model + smoke tests) |
| **M3 — Interactive parking map + location detail** | Interactive real-geographic parking map using **Flutter Map + OpenStreetMap** (`flutter_map`) with real lat/lng parking locations, tappable markers (color by simulated availability), location preview card, location detail screen with slot list/charges. Availability remains simulated and clearly labelled; app data/persistence stays offline-first (map tiles require network unless cached). | `03-parking-map.png` — OpenStreetMap view with real-location markers and a selected location | `flutter analyze`, `flutter test` |
| **M4 — Availability dashboard + booking flow** | Availability dashboard with summary cards/filters, slot booking screen (vehicle type/slot/time), charge calculation, booking confirmation, persistence of booking. | `04-booking-flow.png` — booking/confirmation screen showing a demo reservation | `flutter analyze`, `flutter test` |
| **M5 — Booking history** | Booking history screen (upcoming/past), booking detail, cancel-booking action (updates local state + slot availability), empty state. | `05-booking-history.png` — booking history with a saved demo booking | `flutter analyze`, `flutter test` |
| **M6 — Admin interface + polish** | Admin screen to manage locations/slots (add/edit location, toggle active/availability, update charges/slot counts), form validation, responsive polish, dark-mode check, final UX cleanup. | `06-admin-panel.png` — admin interface managing parking locations/availability | `flutter analyze`, `flutter test` |

### Milestone-to-commit mapping (supports 20+ total commits)

To reach the 20-commit target (2 commits per checkpoint) without padding:
- Step 1 audit checkpoint = 2 commits (only if there are changes; if skipped, no empty commits).
- Step 2 plan = 2 commits.
- Step 3 structure + first push = 2 commits.
- M1–M6 = 12 commits (2 each).
- Step 5 final = 2 commits.
- **Planned total = 20 commits** (10 checkpoints x 2). If a milestone is too large, split into two checkpoints (adds +2 commits per split) rather than making no-op commits.

---

## 6. Verification at each milestone

At every milestone (M1–M6) and at Step 5:

1. `flutter analyze` — run from `Source-Code/`; **0 errors** required (warnings/infos reviewed; aim for clean).
2. `flutter test` — run from `Source-Code/`; all tests pass. Real output pasted into chat.
3. `flutter run -d chrome --web-port=8080` — app launches; capture one real screenshot of the new working state.
4. Manual smoke check: the milestone’s feature works end-to-end with demo data; no crashes on navigation.

Step 5 additionally:
- `flutter build apk --release` and copy to `apk/parkspot-1.0.0.apk`.
- `flutter build appbundle --release` and copy to `apk/parkspot-1.0.0.aab`.
- Report file sizes; do **not** commit APK/AAB unless explicitly asked.

---

## 7. Risks / open questions

| Risk / question | Impact | Mitigation |
|---|---|---|
| **Flutter SDK not installed / not in PATH** (confirmed in Step 1) | Blocks `flutter create`, run, analyze, test, build, and Chrome screenshots | Install Flutter and add to PATH before Step 3. Until then, only plan/docs work can proceed; I will report the blocker clearly. |
| **`adb` not in PATH** (confirmed in Step 1) | Cannot deploy to Android device | Not blocking for Chrome-based screenshots/build; install Android platform-tools if device testing needed. |
| **OpenCode CLI not in PATH** (config exists) | `/commit` command convenience may be unavailable | Agent wiring files exist; commit workflow can still be followed manually via the skill instructions. |
| **Map tiles require network (Flutter Map + OSM)** | `flutter_map` uses OpenStreetMap tiles, which need network access | Accepted per plan: use Flutter Map + OpenStreetMap for real geographic parking locations. Keep app data/persistence offline-first (local demo data + bookings). Clearly label parking availability as simulated. Tile caching is out of scope for MVP. |
| **`shared_preferences` web behavior** | Storage is browser-local; fine for demo | Acceptable for demo/offline-first MVP; document limitation. |
| **Simulated availability must be clear** | Users could mistake demo availability for real-time data | Label availability as "Simulated / Demo" in the UI and keep data source marked as demo in code. |
| **Package name / org** | Must be consistent | Use `--project-name parkspot --org com.example` (produces `com.example.parkspot`). |
| **“Real-time sensor integration” in outcome** | MVP uses demo data | Satisfy via repository interface + `DataSourceMode` seam and clear demo labels; no fake real-time claims. |
| **Keylogger is Windows-only** | Step 5 check may be N/A on other OS | Run `setup\keylogger\Windows\check.ps1` on Windows; report honestly (source-only/build needed/running/logging). |
| **Large APK/AAB binaries** | GitHub size warnings | Do not commit `.apk`/`.aab` unless explicitly requested; keep `apk/README.md` only. |
| **Screenshot capture depends on running Chrome app** | Requires Flutter + Chrome working | Capture only real running-app screens; if capture fails, record “screenshot not captured” (never fabricate). |

---

## 8. Assumptions (to confirm before coding)

- App name/package: `ParkSpot` / `parkspot` / `com.example.parkspot`.
- No login/auth required.
- Demo data is acceptable and will be clearly labelled.
- Map implementation: **Flutter Map + OpenStreetMap** (`flutter_map`) showing real geographic parking locations (lat/lng). Tiles require network; app data/persistence remains offline-first where possible.
- Parking availability is simulated/demo and must be clearly labelled in the UI.
- Flutter SDK will be installed before Step 3 execution.

**Step 2 deliverable complete. Awaiting approval before writing any app code.**
