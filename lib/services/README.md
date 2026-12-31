# Services

Application state and backend integration services:

- `auth_service.dart` — `AuthService` + `AuthScope` (`FirebaseAuth` with offline demo fallback and admin role support)
- `connection_service.dart` — `ConnectionService` + `ConnectionScope` (send, accept, reject, status tracking)
- `notification_service.dart` — `NotificationService` + `NotificationScope` (unread counts, mark read, mark all read)
- `firebase_bootstrap.dart` — Safe initialization guard when placeholder Firebase options are present
- `firestore_service.dart` — Full CRUD operations for `users`, `opportunities`, `participant_requests`, `issues`, and `notifications`
