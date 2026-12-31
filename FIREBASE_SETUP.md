# Firebase Setup for CiviSpeak

CiviSpeak is wired with `firebase_core`, `firebase_auth`, and `cloud_firestore`
using a safe bootstrap so the app runs cleanly both with a live Firebase project
and in offline demo mode.

## 1. Create a Firebase Project
1. Open the [Firebase Console](https://console.firebase.google.com/).
2. Create a new project (e.g. `civispeak-app`).
3. Enable **Authentication → Sign-in method → Email/Password**.
4. Create a **Cloud Firestore** database (start in test mode during development).

## 2. Generate `firebase_options.dart`
Run the FlutterFire CLI from `D:\mock_app\civispeak`:

```powershell
dart pub global activate flutterfire_cli
flutterfire configure
```

This replaces the placeholder values in `lib/firebase_options.dart` and places
`android/app/google-services.json` automatically.

## 3. Firestore Collections Used
- `users` — User profile details (`name`, `email`, `district`, `avatarIndex`)
- `issues` — Civic issue reports
- `opportunities` — Language practice opportunities
- `connection_requests` — Participant connection requests & status updates
- `notifications` — In-app notifications and read/unread state

## Local Demo Mode
When `lib/firebase_options.dart` still contains placeholder values,
`FirebaseBootstrap.initialize()` skips live initialization and CiviSpeak falls
back seamlessly to its in-memory demo services (`citizen@civispeak.org` /
`password123`).
