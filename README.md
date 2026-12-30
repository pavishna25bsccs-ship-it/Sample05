# PackSmart

An offline-first Flutter travel packing application located in `Source-Code/`.

## Screenshot
![PackSmart App Shell](assets/screenshots/01-app-shell.png)

## Features
- **100% Offline & Private:** All trips, checklists, templates, forgotten items, and preferences stay on-device (`SharedPreferences`). No account, no tracking, no internet required.
- **Splash Screen & Home Dashboard:** Animated splash screen, active trip summary, overall packed/pending progress, quick shortcuts (**New Trip**, **Saved Lists**, **Forgotten**), and live trip search.
- **Smart Offline Generator:** Rule-based packing list generator driven by trip type (`Weekend`, `Trekking`, `Business`, `Custom`, `Beach`, `Camping`, `International`, `Winter Ski`), duration, and weather (`Hot`, `Cold`, `Rainy`, `Mild`) with duplicate merging and duration-based quantity scaling.
- **Checklist Management:** Grouped by category (`Clothing`, `Toiletries`, `Documents`, `Electronics`, `Medicines`, `First Aid`, `Travel Essentials`, `Gear`, `Misc`) with inline `-`/`+` quantity steppers, add/edit/delete (with Undo), pack/unpack checkboxes, search, filters, remaining item counts, reset confirmation, travel overview card, and plain-text sharing (private notes excluded by default).
- **Manual Forgotten Items & "Forgot Last Time":** Manually log items forgotten after trips (never assuming unchecked items were forgotten). Recommends them when creating new trips with include/dismiss controls and duplicate prevention.
- **Editable Templates & Saved Trips:** Prebuilt templates plus custom reusable templates, and trip reopen/edit/duplicate (resets packed status)/archive/delete.
- **Settings & Backup:** Light/Dark/System theme, metric/imperial weight units (`kg`/`lb`), offline JSON backup export, privacy info, and local data deletion with confirmation.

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
adb install -r apk\packsmart-1.0.0.apk
```
