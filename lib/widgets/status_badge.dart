import 'package:material_ui/material_ui.dart';

import '../models/civic_issue.dart';

class StatusBadge extends StatelessWidget {
  const StatusBadge({super.key, required this.status});

  final IssueStatus status;

  @override
  Widget build(BuildContext context) {
    final (backgroundColor, foregroundColor) = switch (status) {
      IssueStatus.open => (
        const Color(0xFFFFF3E0),
        const Color(0xFFE65100),
      ),
      IssueStatus.inProgress => (
        const Color(0xFFE3F2FD),
        const Color(0xFF1565C0),
      ),
      IssueStatus.resolved => (
        const Color(0xFFE8F5E9),
        const Color(0xFF2E7D32),
      ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status.label,
        style: TextStyle(
          color: foregroundColor,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
