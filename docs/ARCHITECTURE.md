# CiviSpeak Architecture

CiviSpeak follows a clean layered Flutter architecture without unnecessary external state libraries:

```text
main.dart (FirebaseBootstrap + global error handlers)
   └── CiviSpeakApp (MaterialApp + AppTheme + AuthScope + ConnectionScope + NotificationScope)
          ├── SplashScreen
          ├── Login / Register / ForgotPassword
          └── MainShell (AnimatedSwitcher + IndexedStack + NavigationBar)
                 ├── HomeScreen
                 ├── ExploreScreen
                 ├── RequestsScreen
                 └── ProfileScreen (→ EditProfileScreen / AdminDashboardScreen)
```

## State Management
- `AuthScope` (`InheritedNotifier<AuthService>`) — Current user, role, sign-in, register, update profile, logout
- `ConnectionScope` (`InheritedNotifier<ConnectionService>`) — Sent/received connection requests & status updates
- `NotificationScope` (`InheritedNotifier<NotificationService>`) — In-app unread badge & read/unread state
- `FirestoreService` — Cloud Firestore CRUD wrapper with offline fallback and friendly error reporting
