# CiviSpeak Cloud Firestore Database Schema

All CRUD operations are implemented in `lib/services/firestore_service.dart`.

## 1. `users` Collection
Document ID: lowercase user email (`users/{email}`)

| Field | Type | Description |
| --- | --- | --- |
| `name` | `string` | Display name |
| `email` | `string` | User email address |
| `district` | `string` | Neighborhood / district |
| `avatarIndex` | `number` | Selected profile avatar preset index |
| `createdAt` | `timestamp` | Account creation timestamp |
| `updatedAt` | `timestamp` | Last profile update timestamp |

**CRUD Methods**: `createUser`, `getUser`, `watchUsers`, `updateUser`, `deleteUser`

## 2. `opportunities` Collection
Document ID: opportunity ID (`opportunities/{id}`)

| Field | Type | Description |
| --- | --- | --- |
| `id` | `string` | Unique opportunity identifier |
| `title` | `string` | Opportunity title |
| `language` | `string` | Target language(s) |
| `category` | `string` | Speaking, Writing, Reading, Civic Terms, Conversation |
| `level` | `string` | Skill level |
| `schedule` | `string` | Meeting schedule |
| `location` | `string` | Physical or virtual venue |
| `description` | `string` | Full description |
| `outcome` | `string` | Expected learning/civic outcome |
| `requirements` | `array<string>` | Entry requirements |
| `availability` | `string` | Remaining seats / status |
| `participantsCount` | `number` | Current joined participants |
| `createdAt` | `timestamp` | Creation timestamp |
| `updatedAt` | `timestamp` | Last update timestamp |

**CRUD Methods**: `createOpportunity`, `getOpportunity`, `getOpportunities`, `watchOpportunities`, `updateOpportunity`, `deleteOpportunity`

## 3. `participant_requests` Collection
Document ID: request ID (`participant_requests/{id}`)

| Field | Type | Description |
| --- | --- | --- |
| `id` | `string` | Unique request identifier |
| `participantName` | `string` | Name of the participant or organizer |
| `opportunityTitle` | `string` | Related opportunity title |
| `message` | `string` | Intro message sent with the request |
| `direction` | `string` | `incoming` or `outgoing` |
| `status` | `string` | `pending`, `accepted`, or `rejected` |
| `statusNote` | `string` | Latest status note |
| `createdAt` | `timestamp` | Request creation date |
| `updatedAt` | `timestamp` | Last status update date |

**CRUD Methods**: `createParticipantRequest`, `getParticipantRequest`, `getParticipantRequests`, `watchParticipantRequests`, `updateParticipantRequest`, `updateParticipantRequestStatus`, `deleteParticipantRequest`

## Security Rules
Production security rules live in [firestore.rules](firestore.rules) and are
referenced by [firebase.json](firebase.json). They:
- Require authentication (`request.auth != null`) for all database access.
- Restrict `users/{userId}` profile reads and writes strictly to the account owner.
- Restrict `participant_requests/{requestId}` access strictly to the sender or recipient and require new requests to start as `pending`.
- Restrict `opportunities/{opportunityId}` updates/deletes to the owner.
- Restrict `notifications/{notificationId}` access strictly to the owning user.
- Default-deny all unmatched paths.

Deploy rules with the Firebase CLI:
```powershell
firebase deploy --only firestore:rules
```
