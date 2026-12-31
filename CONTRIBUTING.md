# Contributing to CiviSpeak

## Development Setup
1. Install Flutter `3.50.4` (stable) or newer.
2. Run `flutter pub get` inside the project root.
3. Run `flutter analyze` and `flutter test` before committing.

## Code Standards
- Keep UI consistent with `AppTheme` blue, white, and slate grey tokens.
- Use `AppPageRoute` for new screen pushes to preserve smooth transitions.
- Route user-facing exceptions through `AppErrorHandler.friendlyMessage`.
- Add widget or unit tests for every new user flow.
