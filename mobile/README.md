# Industrial App — Mobile

Flutter mobile application with Firebase authentication, role-based dashboards, user management and trade profiles.

## Prerequisites

- Flutter SDK
- Android SDK
- Android device or emulator
- Node.js 24 for Cloud Functions
- Firebase CLI
- Java compatible with the Firebase Emulator Suite

## Install Dependencies

From the mobile directory:

```bash
flutter pub get
```

## Run with Configured Firebase

```bash
flutter run
```

The application uses the configured Firebase project by default.

## Run with Local Firebase Emulators

From the project root, install Cloud Functions dependencies:

```bash
cd functions
npm ci
cd ..
```

Start the Firebase Emulator Suite:

```bash
firebase emulators:start --only auth,firestore,functions
```

Keep the emulator terminal running.

In another terminal, prepare the local test accounts:

```bash
cd functions
node scripts/seed-emulator.js
```

### Android Virtual Device

From the mobile directory:

```bash
flutter run --dart-define=USE_FIREBASE_EMULATORS=true
```

The default emulator host is `10.0.2.2`.

### Physical Android Device

Connect the computer and Android device to the same trusted network.

Replace `YOUR_PC_IP` with the computer's local IPv4 address:

```bash
flutter run --dart-define=USE_FIREBASE_EMULATORS=true --dart-define=FIREBASE_EMULATOR_HOST=YOUR_PC_IP
```

## Firebase Emulator Ports

| Service | Port |
|---|---|
| Authentication | 9099 |
| Firestore | 8080 |
| Cloud Functions | 5001 |
| Emulator UI | 4000 |

The Emulator UI is available at:

http://127.0.0.1:4000

## Backend Testing

With the emulators running, execute the following commands from the functions directory:

```bash
node scripts/seed-emulator.js
node scripts/test-onboarding.js
node scripts/test-onboarding-security.js
```

Run these tests against fresh emulator data for repeatable results.

## Static Analysis

```bash
flutter analyze
```

## Debug APK Build

```bash
flutter build apk --debug
```

## Important Notes

- Emulator mode is disabled by default.
- Local HTTP traffic is enabled through the Android debug manifest.
- Emulator test accounts are separate from production Firebase accounts.
- Sign out before switching Firebase environments. If a previous authentication session persists, clear the application's local data.
- Clearing application data removes local sessions and preferences.
- Staff onboarding through Cloud Functions is currently available only in local development mode.
- The callable function must be deployed and the application configuration updated before production onboarding can be enabled.
- Use the local emulators only on trusted networks.