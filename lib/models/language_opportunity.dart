import 'package:material_ui/material_ui.dart';

class LanguageOpportunity {
  const LanguageOpportunity({
    required this.id,
    required this.title,
    required this.language,
    required this.category,
    required this.level,
    required this.schedule,
    required this.description,
    required this.outcome,
    required this.icon,
    this.location = 'Community Center',
  });

  final String id;
  final String title;
  final String language;
  final String category;
  final String level;
  final String schedule;
  final String description;
  final String outcome;
  final IconData icon;
  final String location;
}
