enum IssueStatus {
  open('Open'),
  inProgress('In Progress'),
  resolved('Resolved');

  const IssueStatus(this.label);

  final String label;
}

class CivicIssue {
  const CivicIssue({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.location,
    required this.status,
    required this.createdAt,
    required this.upvotes,
    this.isUpvoted = false,
  });

  final String id;
  final String title;
  final String description;
  final String category;
  final String location;
  final IssueStatus status;
  final DateTime createdAt;
  final int upvotes;
  final bool isUpvoted;

  CivicIssue copyWith({
    String? id,
    String? title,
    String? description,
    String? category,
    String? location,
    IssueStatus? status,
    DateTime? createdAt,
    int? upvotes,
    bool? isUpvoted,
  }) {
    return CivicIssue(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      location: location ?? this.location,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      upvotes: upvotes ?? this.upvotes,
      isUpvoted: isUpvoted ?? this.isUpvoted,
    );
  }
}
