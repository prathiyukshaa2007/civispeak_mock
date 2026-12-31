# Automated Tests

Run the complete test suite with:

```powershell
flutter test --reporter expanded
```

`widget_test.dart` covers 21 automated tests across:

- Splash screen transition to Login
- Sign-in, registration, password recovery, and logout
- Home dashboard, filtering, and civic report submission
- Bottom navigation across all 4 tabs
- Project Details & Opportunity Details views
- Posting and saving opportunities
- Participant connection requests (accept, reject, dates, status notes)
- App-wide search (title, language, location)
- In-app notifications (read/unread & mark all read)
- Profile editing
- Firebase bootstrap fallback & Firestore offline CRUD safety
- Admin Dashboard access restriction & moderation
- `AppErrorHandler` and `ErrorStateView`
