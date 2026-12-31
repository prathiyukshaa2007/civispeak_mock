# Firestore Security Rules Guide

The rules in `firestore.rules` enforce strict least-privilege access:

1. **Default Deny**: All unmatched paths deny both reads and writes.
2. **Authentication Required**: Users must be signed in (`request.auth != null`) to access app collections.
3. **Profile Privacy (`users/{userId}`)**: Only the matching account owner (or an admin claim) can read or delete a profile; updates validate required fields.
4. **Request Integrity (`participant_requests/{requestId}`)**: Only the sender or recipient can read/update/delete requests; newly created requests must start in `pending` state.
5. **Opportunity Moderation (`opportunities/{opportunityId}`)**: Creators can manage their own opportunities; administrators (`request.auth.token.admin == true`) can moderate and remove entries.
6. **Notifications (`notifications/{notificationId}`)**: Scoped to the owning user.

Deploy with:
```powershell
firebase deploy --only firestore:rules
```
