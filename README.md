# PackSmart

A reusable packing-list builder for trips. Users pick trip type, duration and destination weather, the app generates a tailored checklist, remembers what they forgot last time and lets them save and share lists for weekend trips, treks or business travel.

## Application Outcome / Use
Travellers forget nothing thanks to reusable packing lists tailored to trip type, duration and weather. The app remembers past misses and lists can be shared for treks or business trips.

## Key Features
- **Smart Personalised Packing Generation:** Offline rule-based generator builds a tailored checklist from **trip type** (`Weekend`, `Trekking`, `Business`, `Custom`, `Beach`, `Camping`, `International`, `Winter Ski`), **duration**, and **destination weather** (`Hot`, `Cold`, `Rainy`, `Mild`).
- **Duration- & Weather-Based Quantities:** Automatically scales daily clothing quantities (such as shirts, underwear, and socks) by trip length while keeping one-time essentials (like passport, wallet, chargers, and first aid kit) at quantity `1`, and merges duplicate items cleanly.
- **Forgotten-Item Memory ("Forgot Last Time"):** Manually record items forgotten after past trips (never assuming unchecked items were forgotten). When planning new trips, PackSmart recommends those items with a **Forgot Last Time** label, letting you include or dismiss them while preventing duplicates.
- **Editable Packing Checklists:** Organized into clear categories — `Clothing`, `Toiletries`, `Documents`, `Electronics`, `Medicines`, `First Aid`, `Travel Essentials`, `Gear`, and `Misc`. Includes inline `-`/`+` quantity steppers, add/rename/edit/delete (with Undo), live progress bar, remaining item counts, and checklist reset with confirmation.
- **Saved Trips & Reusable Templates:** Reopen, edit, search, archive, delete, or duplicate saved trips (retaining custom items while resetting packed status). Includes prebuilt templates and lets you save any trip as a reusable custom template.
- **Search, Filters & Travel Overview:** Real-time search across trips and packing items, status/essential/category filters, and a travel overview card showing destination, duration, trip type, weather, and progress.
- **Easy Sharing (Privacy-First):** Share clean plain-text packing lists for treks, weekend trips, or business travel — private item notes are excluded by default.
- **100% Offline & Private:** All data stays on-device via `SharedPreferences`. No mandatory account, no tracking, no internet requirement, and no unnecessary permissions. Includes Light/Dark/System themes, metric/imperial weight units (`kg`/`lb`), offline JSON backup export, and local data deletion with confirmation.

## Setup & Installation
```powershell
cd Source-Code
flutter pub get
flutter analyze
flutter test
flutter build apk --release
```

Install the release APK on a connected Android device:
```powershell
adb install -r apk\PackSmart.apk
```
