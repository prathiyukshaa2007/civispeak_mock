# Android Configuration

| Setting | Value |
| --- | --- |
| **Application ID** | `com.civispeak.civispeak` |
| **Namespace** | `com.civispeak.civispeak` |
| **Label** | `CiviSpeak` |
| **minSdk** | `24` (managed via Flutter) |
| **targetSdk / compileSdk** | `36` (managed via Flutter) |
| **Java / Kotlin Target** | `17` |

## Build Commands

```powershell
flutter build apk --debug
flutter build apk --release
```

`kotlin.incremental=false` is enabled in `gradle.properties` to avoid Windows Kotlin incremental cache lock issues when compiling Firebase plugins.
