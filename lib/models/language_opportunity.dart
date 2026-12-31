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
    this.requirements = const [
      'Open to all community residents',
      'Basic conversational interest in the topic',
      'Notebook or device for taking notes',
    ],
    this.availability = 'Open • 6 spots remaining',
    this.participantsCount = 12,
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
  final List<String> requirements;
  final String availability;
  final int participantsCount;
}
