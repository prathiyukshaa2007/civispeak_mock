enum ConnectionStatus {
  pending('Pending'),
  accepted('Accepted'),
  rejected('Rejected');

  const ConnectionStatus(this.label);

  final String label;
}

enum ConnectionDirection {
  incoming('Received'),
  outgoing('Sent');

  const ConnectionDirection(this.label);

  final String label;
}

class ConnectionRequest {
  const ConnectionRequest({
    required this.id,
    required this.participantName,
    required this.opportunityTitle,
    required this.message,
    required this.direction,
    required this.status,
    required this.createdAt,
    DateTime? updatedAt,
    this.statusNote = 'Awaiting response',
  }) : updatedAt = updatedAt ?? createdAt;

  final String id;
  final String participantName;
  final String opportunityTitle;
  final String message;
  final ConnectionDirection direction;
  final ConnectionStatus status;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String statusNote;

  ConnectionRequest copyWith({
    ConnectionStatus? status,
    DateTime? updatedAt,
    String? statusNote,
  }) {
    return ConnectionRequest(
      id: id,
      participantName: participantName,
      opportunityTitle: opportunityTitle,
      message: message,
      direction: direction,
      status: status ?? this.status,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      statusNote: statusNote ?? this.statusNote,
    );
  }
}
