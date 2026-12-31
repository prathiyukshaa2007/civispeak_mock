# Models

Immutable Dart domain models powering CiviSpeak:

- `civic_issue.dart` — `CivicIssue` and `IssueStatus` (`open`, `inProgress`, `resolved`)
- `government_service.dart` — `GovernmentServiceOpportunity` (`domain`, `description`, `outcome`)
- `language_opportunity.dart` — `LanguageOpportunity` (`language`, `category`, `location`, `requirements`, `availability`, `participantsCount`)
- `connection_request.dart` — `ConnectionRequest`, `ConnectionDirection`, and `ConnectionStatus`
- `app_notification.dart` — `AppNotification` with read/unread tracking
