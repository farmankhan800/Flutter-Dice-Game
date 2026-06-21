# 🎲 Dice Game — Flutter MAD Project

A full-featured Flutter Dice Game with score tracking, animations, confetti, leaderboard, and settings.

---

## 📋 Features Included

### Basic Features (From Proposal)
- Two player dice rolling
- Random dice values (1–6) with emoji dice faces
- Win/Loss/Draw detection per round
- Clean purple-themed dark UI

### Future Enhancements (Added)
- ✅ **Score Tracking** — Tracks wins/losses/draws per player
- ✅ **Multiple Rounds** — Configurable 1–10 rounds per match
- ✅ **Animations** — Dice rolling animation + confetti on win
- ✅ **Round History** — See every roll in current game
- ✅ **Leaderboard** — Match history saved on device
- ✅ **Player Stats** — Win rate, total games per player
- ✅ **Custom Player Names** — Set names in Settings
- ✅ **Settings Screen** — Sound toggle, vibration toggle, round count
- ✅ **Home Screen** — Navigation to all features
- ✅ **Haptic Feedback** — Phone vibrates on roll

---

## 📁 Project Folder Structure

```
dice_game/
├── lib/
│   ├── main.dart                  ← App entry point
│   ├── screens/
│   │   ├── home_screen.dart       ← Main menu
│   │   ├── game_screen.dart       ← Game logic & UI
│   │   ├── leaderboard_screen.dart← History & stats
│   │   └── settings_screen.dart   ← Settings
│   ├── models/
│   │   └── game_model.dart        ← Data models
│   └── services/
│       └── storage_service.dart   ← Save/load data
├── assets/
│   └── images/                    ← (empty, using emoji dice)
├── pubspec.yaml                   ← Dependencies
└── README.md                      ← This file
```

---

## 🚀 Step-by-Step Setup Guide

### STEP 1 — Install Flutter (Skip if already installed)

1. Go to: https://docs.flutter.dev/get-started/install
2. Choose your OS (Windows / Mac / Linux)
3. Download Flutter SDK and extract it
4. Add Flutter to your PATH (follow the guide on the website)
5. Open terminal and run:
   ```
   flutter doctor
   ```
   Fix any issues shown (mainly Android SDK)

---

### STEP 2 — Install Android Studio (Skip if already installed)

1. Download from: https://developer.android.com/studio
2. Install it with default settings
3. Open Android Studio → SDK Manager → Install Android SDK
4. Set up an emulator:
   - Tools → Device Manager → Create Device
   - Pick "Pixel 6" → Choose Android 13 → Finish

---

### STEP 3 — Save This Project

1. Download the ZIP file (provided)
2. Extract it somewhere easy — example:
   ```
   C:\Users\YourName\Desktop\dice_game\
   ```
   OR on Mac/Linux:
   ```
   ~/Desktop/dice_game/
   ```

---

### STEP 4 — Open Project in VS Code or Android Studio

**VS Code (Recommended):**
1. Open VS Code
2. File → Open Folder → Select the `dice_game` folder
3. Install Flutter extension if asked

**Android Studio:**
1. Open Android Studio
2. Open → Navigate to `dice_game` folder → OK

---

### STEP 5 — Get Dependencies

Open terminal inside the project folder and run:

```bash
flutter pub get
```

This downloads all packages (confetti, animations, fonts, etc.)
Wait for it to finish — it may take 1–2 minutes.

---

### STEP 6 — Run the App

**Option A — On Emulator:**
1. Start your Android emulator from Android Studio
2. In terminal:
   ```bash
   flutter run
   ```
3. Wait 1–2 minutes for first build
4. App will open on emulator 🎉

**Option B — On Real Phone:**
1. Enable Developer Mode on your phone:
   - Settings → About Phone → Tap "Build Number" 7 times
2. Enable USB Debugging:
   - Settings → Developer Options → USB Debugging ON
3. Connect phone via USB
4. Run:
   ```bash
   flutter run
   ```

**Option C — Build APK to install:**
```bash
flutter build apk --release
```
APK will be saved at:
```
build/app/outputs/flutter-apk/app-release.apk
```
Copy this to your phone and install it!

---

## ⚠️ Common Problems & Fixes

| Problem | Fix |
|---------|-----|
| `flutter: command not found` | Add Flutter to PATH (follow install guide) |
| `No devices found` | Start emulator or connect phone with USB debugging |
| `Gradle build failed` | Run `flutter clean` then `flutter pub get` again |
| Red errors in pubspec.yaml | Run `flutter pub get` in terminal |
| App crashes on start | Run `flutter run` and read error in terminal |

---

## 📱 How to Use the App

1. **Home Screen** → Tap "PLAY NOW" to start a game
2. **Game Screen** → Tap "ROLL DICE" button to roll
3. After each round, see who won
4. After all rounds complete, see match winner with confetti 🎉
5. Tap "Play Again" to restart
6. **Settings** → Change player names and number of rounds
7. **Leaderboard** → See match history and player stats

---

## 📦 Packages Used

| Package | Purpose |
|---------|---------|
| `google_fonts` | Poppins font |
| `flutter_animate` | Smooth animations |
| `confetti` | Confetti on win |
| `shared_preferences` | Save scores/settings locally |
| `audioplayers` | Sound effects (ready to add) |

---

## 👨‍💻 Project Info

- **Subject:** Mobile Application Development (MAD)
- **Language:** Dart / Flutter
- **Min SDK:** Android 5.0 (API 21)
- **Target SDK:** Android 13+

---
