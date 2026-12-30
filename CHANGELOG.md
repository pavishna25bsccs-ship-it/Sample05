# Changelog

All notable changes to **PackSmart** are documented in this file.

## [1.0.0] - 2026-12-30

### Added
- **Models & Validation:** `Trip`, `PackingItem`, `ForgottenItem`, `PackingTemplate`, `PackingCategory`, `TripType`, and `Climate` with timestamps, validation, and JSON serialization.
- **Theme & UI:** Material 3 travel-inspired light/dark theme (`AppTheme`), responsive layout helper (`AppLayout`), animated `SplashScreen`, and enhanced Home Dashboard (`TripsScreen`).
- **Offline Generator:** `SmartSuggestionsEngine` with `generateListForTrip()` (duplicate merging) and `scaleQuantityForDuration()` (protects one-time essentials).
- **Screens:** `CreateTripScreen` (input/date validation, Forgot Last Time recommendations), `TripDetailScreen` (travel overview, search, filters, remaining counts, inline quantity steppers, reset confirmation, share without private notes), `TemplatesScreen`, `ForgottenItemsScreen` (manual logging, edit, delete), `InsightsScreen`, and `SettingsScreen` (privacy info, delete local data confirmation, JSON export).
- **Offline Storage:** `StorageService` using `SharedPreferences` for trips, custom templates, forgotten items, theme mode, and weight unit preference.
- **Android Build:** Release APK built and copied to `apk/packsmart-1.0.0.apk`.

### Verification
- `flutter test`: **9/9 tests passed** (models, validation, all trip types & weather combinations, duplicate merging, quantity scaling, offline storage, and provider operations).
- `flutter analyze`: **0 errors, 0 warnings** (`info`-level Flutter 3.47+ `material.dart` deprecation notices only).
