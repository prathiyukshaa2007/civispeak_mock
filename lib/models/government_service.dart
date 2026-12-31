import 'package:material_ui/material_ui.dart';

class GovernmentServiceOpportunity {
  const GovernmentServiceOpportunity({
    required this.id,
    required this.domain,
    required this.title,
    required this.description,
    required this.outcome,
    required this.icon,
    required this.department,
  });

  final String id;
  final String domain;
  final String title;
  final String description;
  final String outcome;
  final IconData icon;
  final String department;
}
