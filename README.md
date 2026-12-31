# CiviSpeak

**Your voice for a better community.**

| Property | Value |
| --- | --- |
| **App Name** | CiviSpeak |
| **App ID (Android)** | `com.civispeak.civispeak` |
| **Version** | `1.0.0+1` |
| **Framework** | Flutter `3.50.4` (stable) / Dart `3.14.4` |
| **Platforms** | Android (`minSdk 24`, `targetSdk 36`), Web, Windows |
| **Design System** | Material 3 — Civic Blue, White & Slate Grey |
| **Repository** | https://github.com/prathiyukshaa2007/civispeak_mock.git |

## App Description

CiviSpeak is a civic engagement and community communication Flutter application designed to help residents discover government service opportunities, report local issues, join language practice sessions, connect with fellow participants, and track every request transparently.

The app features a consistent **blue, white, and grey** Material 3 interface, smooth animations and transitions, centralized error handling for network and database failures, and a Firebase-ready architecture (`FirebaseAuth` + `Cloud Firestore`) with an automatic offline demo fallback so it works seamlessly out of the box.

## Complete Features

1. **Animated Splash Screen**
   - Branded CiviSpeak logo emblem with pulsing concentric halo rings
   - Smooth fade/slide title, tagline pill, and 3-dot wave loading animation
   - Auto-routes to Login or Home depending on authentication state
2. **Authentication & Account Recovery**
   - Email & password Sign In and Registration with live validation
   - Password Recovery screen with confirmation feedback
   - Logout confirmation dialog from the Profile screen
   - Firebase Authentication integration with local demo mode fallback
3. **Home Dashboard**
   - Personalized welcome banner (`Welcome back, Civic Member`) and **Community Pulse** metrics
   - 2×2 **Quick Access** feature cards (`Submit Report`, `Explore Services`, `My Requests`, `My Profile`)
   - **Government Service Opportunities** carousel and **Service Categories** filters
   - Civic issue feed with upvoting and issue detail view
4. **Project Details Screen**
   - Dedicated view for every Government Service Opportunity displaying **Domain**, **Department**, **Description**, and **Outcome**
5. **Explore Language Practice Opportunities**
   - Live search bar and category filter chips (`All`, `Speaking`, `Writing`, `Reading`, `Civic Terms`, `Conversation`)
   - Cards highlighting language, level, schedule, location, and expected outcome
6. **Opportunity Posting Form**
   - Validated **Title**, **Category**, **Language**, **Location**, and **Description** fields
   - Immediately saves newly posted opportunities into app state and Firestore
7. **Opportunity Details & Connect**
   - Displays **Requirements**, **Availability**, **Schedule**, and live participant count
   - **Connect with Participants** action creating tracked outgoing requests
8. **Participant Connections & Request Tracking**
   - Send and receive connection requests with **Accept** and **Reject** options
   - Status summary cards (`Pending`, `Accepted`, `Rejected`) and filter chips
   - Formatted **Requested** and **Updated** dates with status update notes
9. **Application-Wide Search**
   - Accessible from the AppBar on all four main tabs
   - Searches opportunities, government services, and civic reports by **title**
   - Dynamic **Language** and **Location** filter chips
10. **In-App Notification System**
    - Bell icon with live unread badge counter
    - Filter chips (`All`, `Unread`, `Read`), tap-to-mark-read, and **Mark all read**
    - Automatic alerts when new civic or connection requests are created
11. **Editable User Profile**
    - Displays profile image/avatar, name, email, and district
    - **Edit Profile** screen with selectable avatar presets and email validation
12. **Role-Restricted Admin Dashboard**
    - Accessible only to administrators (`isAdmin`)
    - Activity statistics (`Users`, `Opportunities`, `Pending`, `Civic Issues`, `Unread Alerts`)
    - User directory and opportunity moderation (**Approve** / **Remove**)
13. **Cloud Firestore Database & Security Rules**
    - Full CRUD service for `users`, `opportunities`, and `participant_requests`
    - Strict `firestore.rules` protecting user profiles, requests, and admin-only actions
14. **Design System, Animations & Error Handling**
    - Consistent `TextTheme`, color tokens, `AppPageRoute`, and `FadeSlideIn` animations
    - Centralized `AppErrorHandler` and `ErrorStateView` for internet, auth, and database failures

## Demo Accounts (Local Mode)

When `lib/firebase_options.dart` contains placeholder credentials, CiviSpeak runs cleanly in local demo mode:

| Role | Email | Password |
| --- | --- | --- |
| Citizen | `citizen@civispeak.org` | `password123` |
| Admin | `admin@civispeak.org` | `admin123` |

## Getting Started

```powershell
# Install dependencies
flutter pub get

# Static analysis
flutter analyze

# Run automated tests (21 tests)
flutter test

# Run on Chrome or Android
flutter run -d chrome
flutter run

# Build release Android APK
flutter build apk --release
```

## Documentation

- [FIREBASE_SETUP.md](FIREBASE_SETUP.md) — Connect your live Firebase project
- [FIRESTORE_SCHEMA.md](FIRESTORE_SCHEMA.md) — Firestore collections, fields, and CRUD methods
- [firestore.rules](firestore.rules) — Production Firestore Security Rules
- [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) — App architecture and state flow
- [docs/FIREBASE_RULES_GUIDE.md](docs/FIREBASE_RULES_GUIDE.md) — Security rule explanation
- [docs/RELEASE_CHECKLIST.md](docs/RELEASE_CHECKLIST.md) — Pre-release checklist
- [CHANGELOG.md](CHANGELOG.md) — Release history
- [CONTRIBUTING.md](CONTRIBUTING.md) — Contribution guidelines
