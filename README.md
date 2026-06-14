# Life RPG

Dark-fantasy gamification app for real life. Flutter + Firebase (Auth + Firestore), syncs across Android and iPad.

## Features (Phase 1)

- 4 stats (INT, CAREER, WEALTH, BODY) with independent XP and levels
- Global level, point economy (earn via quests, spend in reward shop)
- Income logging (€ → points + WEALTH XP)
- Diminishing returns (same quest >3×/day = half XP, >5× = blocked)
- Everything editable in-app: quests, point values, rewards
- History log of all earns/spends
- Offline-capable (Firestore offline persistence), syncs when online

## Setup

Prerequisites: [Flutter SDK](https://docs.flutter.dev/get-started/install), Android Studio (for Android toolchain), a Google account for Firebase.

### 1. Generate platform folders

The repo contains only `lib/`, `pubspec.yaml`, and config. Generate the Android/iOS scaffolding:

```bash
cd life_rpg
flutter create --platforms android,ios --org com.htet --project-name life_rpg .
flutter pub get
```

If `flutter create` asks to overwrite `lib/main.dart`, say **no** (or restore it afterwards).

### 2. Firebase project

1. Go to https://console.firebase.google.com → Add project (e.g. `life-rpg`). Analytics not needed.
2. Install CLIs:
   ```bash
   npm install -g firebase-tools
   firebase login
   dart pub global activate flutterfire_cli
   ```
3. From the `life_rpg` folder:
   ```bash
   flutterfire configure --platforms android,ios
   ```
   This generates `lib/firebase_options.dart` (which `main.dart` imports) and registers the Android/iOS apps.

### 3. Enable services in Firebase console

- **Authentication** → Sign-in method → enable **Email/Password**
- **Firestore Database** → Create database (production mode) → Rules tab, paste:

```
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {

    // Each user's private data (quests, rewards, log, profile)
    match /users/{uid}/{document=**} {
      allow read, write: if request.auth != null && request.auth.uid == uid;
    }

    // Shared class definitions (HAL, YKKO) — seeded by the app on first run.
    // Read/write allowed for any signed-in user; no sensitive data here.
    match /classes/{classId} {
      allow read, write: if request.auth != null;
    }

  }
}
```

### 4. Run

```bash
flutter run
```

Create an account on the login screen. Default quests and rewards from the design doc are seeded automatically on first sign-up. Use the same account later on iPad — all data syncs via Firestore.

## iPad later

Same codebase. Building for iOS requires a Mac with Xcode; run `flutter run` with the iPad connected. Data appears automatically after login.

## Project structure

```
lib/
  main.dart                 # Firebase init, auth gate
  theme.dart                # dark fantasy theme
  providers.dart            # Riverpod providers
  game/leveling.dart        # XP/level math
  models/models.dart        # Quest, Reward, Profile, LogEntry
  services/firestore_service.dart
  screens/                  # login, home shell, quests, shop, history, manage
  widgets/stat_header.dart  # points + stat bars
```
