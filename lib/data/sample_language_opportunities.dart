import 'package:material_ui/material_ui.dart';

import '../models/language_opportunity.dart';

const List<String> languagePracticeCategories = [
  'All',
  'Speaking',
  'Writing',
  'Reading',
  'Civic Terms',
  'Conversation',
];

const List<LanguageOpportunity> languagePracticeOpportunities = [
  LanguageOpportunity(
    id: 'lang-1',
    title: 'Town Hall Speaking Circle',
    language: 'English',
    category: 'Speaking',
    level: 'Intermediate',
    schedule: 'Tue & Thu • 6:00 PM',
    description:
        'Practice presenting community concerns clearly and answering Q&A '
        'in a supportive neighborhood speaking group.',
    outcome: 'Greater confidence speaking at public civic meetings.',
    icon: Icons.record_voice_over_rounded,
  ),
  LanguageOpportunity(
    id: 'lang-2',
    title: 'Public Form & Letter Workshop',
    language: 'English / Spanish',
    category: 'Writing',
    level: 'Beginner',
    schedule: 'Wed • 5:30 PM',
    description:
        'Learn how to draft clear service requests, complaint letters, and '
        'neighborhood proposals for municipal offices.',
    outcome: 'Stronger written requests that get faster responses.',
    icon: Icons.edit_note_rounded,
  ),
  LanguageOpportunity(
    id: 'lang-3',
    title: 'Civic Vocabulary & Rights Club',
    language: 'Multilingual',
    category: 'Civic Terms',
    level: 'All Levels',
    schedule: 'Sat • 10:00 AM',
    description:
        'Interactive flashcards and roleplay covering local permits, voting '
        'guides, utility notices, and healthcare terminology.',
    outcome: 'Easier navigation of essential government documents.',
    icon: Icons.menu_book_rounded,
  ),
  LanguageOpportunity(
    id: 'lang-4',
    title: 'Library Reading & Policy Digest',
    language: 'English',
    category: 'Reading',
    level: 'Intermediate',
    schedule: 'Fri • 4:00 PM',
    description:
        'Read and summarize short city announcements and park updates together '
        'with local library volunteers.',
    outcome: 'Improved comprehension of civic notices and news.',
    icon: Icons.auto_stories_rounded,
  ),
  LanguageOpportunity(
    id: 'lang-5',
    title: 'Neighborhood Coffee Conversation',
    language: 'English / Hindi',
    category: 'Conversation',
    level: 'All Levels',
    schedule: 'Sun • 11:00 AM',
    description:
        'Casual small-group dialogue helping residents practice everyday '
        'communication with neighbors and community leaders.',
    outcome: 'Better fluency and stronger local community connections.',
    icon: Icons.forum_rounded,
  ),
];
