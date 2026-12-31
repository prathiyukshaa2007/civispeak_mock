import 'package:material_ui/material_ui.dart';

import '../models/connection_request.dart';

class ConnectionService extends ChangeNotifier {
  ConnectionService() {
    final now = DateTime.now();
    _requests.addAll([
      ConnectionRequest(
        id: 'conn-1',
        participantName: 'Maya Patel',
        opportunityTitle: 'Town Hall Speaking Circle',
        message: 'Would love to practice speaking before Tuesday meeting.',
        direction: ConnectionDirection.incoming,
        status: ConnectionStatus.pending,
        createdAt: now.subtract(const Duration(hours: 2)),
        statusNote: 'New request waiting for your review',
      ),
      ConnectionRequest(
        id: 'conn-2',
        participantName: 'David Kim',
        opportunityTitle: 'Public Form & Letter Workshop',
        message: 'Happy to review civic letters together this week.',
        direction: ConnectionDirection.incoming,
        status: ConnectionStatus.pending,
        createdAt: now.subtract(const Duration(days: 1)),
        statusNote: 'New request waiting for your review',
      ),
    ]);
  }

  final List<ConnectionRequest> _requests = [];

  List<ConnectionRequest> get requests => List.unmodifiable(_requests);

  List<ConnectionRequest> get incomingRequests => _requests
      .where((item) => item.direction == ConnectionDirection.incoming)
      .toList();

  List<ConnectionRequest> get outgoingRequests => _requests
      .where((item) => item.direction == ConnectionDirection.outgoing)
      .toList();

  int get pendingIncomingCount => _requests
      .where(
        (item) =>
            item.direction == ConnectionDirection.incoming &&
            item.status == ConnectionStatus.pending,
      )
      .length;

  bool hasRequestForOpportunity(String opportunityTitle) {
    return _requests.any(
      (item) =>
          item.direction == ConnectionDirection.outgoing &&
          item.opportunityTitle == opportunityTitle,
    );
  }

  void sendRequest({
    required String opportunityTitle,
    String participantName = 'Group Organizer',
    String message = 'Interested in joining and practicing with your group.',
  }) {
    if (hasRequestForOpportunity(opportunityTitle)) return;

    _requests.insert(
      0,
      ConnectionRequest(
        id: 'conn-${DateTime.now().millisecondsSinceEpoch}',
        participantName: participantName,
        opportunityTitle: opportunityTitle,
        message: message,
        direction: ConnectionDirection.outgoing,
        status: ConnectionStatus.pending,
        createdAt: DateTime.now(),
      ),
    );
    notifyListeners();
  }

  void acceptRequest(String requestId) {
    _updateStatus(
      requestId,
      ConnectionStatus.accepted,
      'Accepted by you',
    );
  }

  void rejectRequest(String requestId) {
    _updateStatus(
      requestId,
      ConnectionStatus.rejected,
      'Declined by you',
    );
  }

  void _updateStatus(
    String requestId,
    ConnectionStatus status,
    String statusNote,
  ) {
    final index = _requests.indexWhere((item) => item.id == requestId);
    if (index == -1) return;
    _requests[index] = _requests[index].copyWith(
      status: status,
      updatedAt: DateTime.now(),
      statusNote: statusNote,
    );
    notifyListeners();
  }
}

class ConnectionScope extends InheritedNotifier<ConnectionService> {
  const ConnectionScope({
    super.key,
    required ConnectionService connectionService,
    required super.child,
  }) : super(notifier: connectionService);

  static ConnectionService of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<ConnectionScope>();
    assert(scope != null, 'No ConnectionScope found in widget tree.');
    return scope!.notifier!;
  }
}
