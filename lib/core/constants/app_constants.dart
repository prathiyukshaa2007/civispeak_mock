import 'package:material_ui/material_ui.dart';

class AppConstants {
  const AppConstants._();

  static const String appName = 'CiviSpeak';
  static const String appTagline = 'Your voice for a better community';
  static const String appVersion = '1.0.0';

  static const List<String> issueCategories = [
    'All',
    'Roads',
    'Lighting',
    'Sanitation',
    'Water',
    'Parks',
    'Safety',
  ];

  static IconData iconForCategory(String category) => switch (category) {
    'Roads' => Icons.add_road_rounded,
    'Lighting' => Icons.lightbulb_outline_rounded,
    'Sanitation' => Icons.recycling_rounded,
    'Water' => Icons.water_drop_outlined,
    'Parks' => Icons.park_outlined,
    'Safety' => Icons.shield_outlined,
    _ => Icons.grid_view_rounded,
  };
}
