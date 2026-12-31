# Release Checklist

- [ ] Replace placeholder values in `lib/firebase_options.dart` via `flutterfire configure`
- [ ] Verify `android/app/google-services.json` is configured for your Firebase project
- [ ] Deploy Firestore rules: `firebase deploy --only firestore:rules`
- [ ] Run `flutter analyze` (expect zero issues)
- [ ] Run `flutter test --reporter expanded` (expect all 21 tests passing)
- [ ] Configure a production Android release keystore in `android/app/build.gradle.kts`
- [ ] Build APK: `flutter build apk --release`
- [ ] Verify APK metadata & signature with `aapt` and `apksigner`
- [ ] Install and smoke-test on target Android device
