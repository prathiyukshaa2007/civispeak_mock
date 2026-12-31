# CiviSpeak

**Your voice for a better community.**

CiviSpeak is a modern Flutter application built with a **blue, white, and grey** Material 3 design system that connects residents with government service opportunities, civic issue reporting, language practice sessions, participant connections, and community updates.

## Features

- **Animated Splash Screen**: Branded CiviSpeak logo with pulsing halo rings, tagline, and smooth wave loading animation transitioning into Login or Home.
- **Authentication & Recovery**: Email/password Login, Account Registration, Password Recovery, and Logout powered by Firebase Authentication with seamless local demo fallback.
- **Home Dashboard**: Welcome banner with **Community Pulse** metrics (`Open`, `Active`, `Resolved`, total upvotes), **Quick Access** feature cards, **Government Service Opportunities**, **Service Categories**, and civic issue feed.
- **Project Details**: Dedicated view for Government Service Opportunities displaying **Domain**, **Department**, **Description**, and **Outcome**.
- **Explore Opportunities**: Language practice sessions with live search and category filter chips (`All`, `Speaking`, `Writing`, `Reading`, `Civic Terms`, `Conversation`).
- **Post Opportunity Form**: Create and save new practice opportunities with **Title**, **Category**, **Language**, **Location**, and **Description** fields.
- **Opportunity Details & Connect**: Displays **Requirements**, **Availability**, **Schedule**, live participant count, and a **Connect with Participants** action.
- **Participant Connections & Request Tracking**: Send and receive connection requests with **Accept** / **Reject** controls, status summary cards (`Pending`, `Accepted`, `Rejected`), filter chips, request dates, and update notes.
- **Application-Wide Search**: Accessible from the AppBar on all four main tabs; searches opportunities, government services, and civic reports by **title** with dynamic **Language** and **Location** filters.
- **In-App Notifications**: Bell icon with live unread badge, filter chips (`All`, `Unread`, `Read`), tap-to-mark-read, and **Mark all read**.
- **Editable User Profile**: Displays profile image/avatar, name, email, and district with an **Edit Profile** screen and avatar preset selector.
- **Role-Restricted Admin Dashboard**: Accessible only to administrators; displays activity statistics, user directory, and opportunity moderation (**Approve** / **Remove**).
- **Cloud Firestore & Security Rules**: Complete CRUD service for `users`, `opportunities`, and `participant_requests` plus production-ready `firestore.rules`.

## Tech Stack

- **Framework**: Flutter `3.50.4` (stable) / Dart `3.14.4`
- **UI**: Material 3 (`material_ui: ^1.1.0`)
- **Backend**: Firebase Core, Firebase Authentication, Cloud Firestore
- **Platforms**: Android, Web, Windows

## Demo Accounts (Local Mode)

When `lib/firebase_options.dart` contains placeholder credentials, CiviSpeak automatically runs in offline demo mode:

| Role | Email | Password |
| --- | --- | --- |
| Citizen | `citizen@civispeak.org` | `password123` |
| Admin | `admin@civispeak.org` | `admin123` |

## Project Structure

```text
lib/
├── main.dart                          # App entry point & Firebase bootstrap
├── app.dart                           # Root widget, themes, and InheritedNotifier scopes
├── firebase_options.dart              # Firebase platform configuration (replace via FlutterFire)
├── core/
│   ├── constants/app_constants.dart   # App strings, categories, and icon mappings
│   └── theme/app_theme.dart           # Blue, white, and grey Material 3 theme
├── data/
│   ├── sample_issues.dart             # Seed civic issue reports
│   ├── sample_language_opportunities.dart
│   └── sample_services.dart           # Seed government service opportunities
├── models/                            # Domain models (issues, services, opportunities, requests, notifications)
├── services/                          # AuthService, ConnectionService, NotificationService, FirestoreService, FirebaseBootstrap
├── widgets/                           # Reusable cards and badges
└── screens/
    ├── auth/                          # Login, Register, Forgot Password
    ├── splash_screen.dart
    ├── main_shell.dart                # Bottom navigation shell (Home, Explore, Requests, Profile)
    ├── home_screen.dart
    ├── explore_screen.dart
    ├── post_opportunity_screen.dart
    ├── opportunity_details_screen.dart
    ├── project_details_screen.dart
    ├── requests_screen.dart
    ├── search_screen.dart
    ├── notifications_screen.dart
    ├── profile_screen.dart
    ├── edit_profile_screen.dart
    ├── report_issue_screen.dart
    ├── issue_detail_screen.dart
    └── admin_dashboard_screen.dart
```

## Getting Started

```powershell
# Install dependencies
flutter pub get

# Run static analysis
flutter analyze

# Run all automated tests
flutter test

# Run the app (Chrome or Android emulator)
flutter run -d chrome
flutter run
```

## Firebase Configuration

See [FIREBASE_SETUP.md](FIREBASE_SETUP.md) for configuring a live Firebase project and [FIRESTORE_SCHEMA.md](FIRESTORE_SCHEMA.md) for the database schema and security rules (`firestore.rules`).

To deploy security rules:

```powershell
firebase deploy --only firestore:rules
```
