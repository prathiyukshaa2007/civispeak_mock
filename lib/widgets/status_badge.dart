import 'package:material_ui/material_ui.dart';

import '../models/civic_issue.dart';

class StatusBadge extends StatelessWidget {
  const StatusBadge({super.key, required this.status});

  final IssueStatus status;

  @override
  Widget build(BuildContext context) {
    final (backgroundColor, foregroundColor, icon) = switch (status) {
      IssueStatus.open => (
        const Color(0xFFF1F5F9),
        const Color(0xFF475569),
        Icons.radio_button_checked_rounded,
      ),
      IssueStatus.inProgress => (
        const Color(0xFFDBEAFE),
        const Color(0xFF1D4ED8),
        Icons.timelapse_rounded,
      ),
      IssueStatus.resolved => (
        const Color(0xFF1E3A8A),
        const Color(0xFFFFFFFF),
        Icons.check_circle_rounded,
      ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: foregroundColor),
          const SizedBox(width: 5),
          Text(
            status.label,
            style: TextStyle(
              color: foregroundColor,
              fontSize: 12,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.1,
            ),
          ),
        ],
      ),
    );
  }
}
