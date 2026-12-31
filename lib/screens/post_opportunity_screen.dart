import 'package:material_ui/material_ui.dart';

import '../core/theme/app_theme.dart';
import '../data/sample_language_opportunities.dart';
import '../models/language_opportunity.dart';

class PostOpportunityScreen extends StatefulWidget {
  const PostOpportunityScreen({super.key});

  @override
  State<PostOpportunityScreen> createState() => _PostOpportunityScreenState();
}

class _PostOpportunityScreenState extends State<PostOpportunityScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _locationController = TextEditingController();
  final _languageController = TextEditingController(text: 'English');
  String _selectedCategory = 'Speaking';

  List<String> get _categories =>
      languagePracticeCategories.where((c) => c != 'All').toList();

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _locationController.dispose();
    _languageController.dispose();
    super.dispose();
  }

  IconData _iconForCategory(String category) => switch (category) {
    'Speaking' => Icons.record_voice_over_rounded,
    'Writing' => Icons.edit_note_rounded,
    'Reading' => Icons.auto_stories_rounded,
    'Civic Terms' => Icons.menu_book_rounded,
    _ => Icons.forum_rounded,
  };

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final language = _languageController.text.trim();
    final opportunity = LanguageOpportunity(
      id: 'lang-${DateTime.now().millisecondsSinceEpoch}',
      title: _titleController.text.trim(),
      language: language.isEmpty ? 'English' : language,
      category: _selectedCategory,
      level: 'All Levels',
      schedule: 'Community Posted',
      location: _locationController.text.trim(),
      description: _descriptionController.text.trim(),
      outcome: 'Community-led ${_selectedCategory.toLowerCase()} practice.',
      icon: _iconForCategory(_selectedCategory),
    );

    Navigator.of(context).pop(opportunity);
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Post Opportunity')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppTheme.deepBlue, AppTheme.primaryBlue],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(18),
              ),
              child: const Row(
                children: [
                  CircleAvatar(
                    backgroundColor: Color(0x26FFFFFF),
                    child: Icon(
                      Icons.add_circle_outline_rounded,
                      color: AppTheme.white,
                    ),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Share a practice opportunity',
                          style: TextStyle(
                            color: AppTheme.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'Invite neighbors to learn and practice together.',
                          style: TextStyle(
                            color: Color(0xFFDBEAFE),
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: colorScheme.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: colorScheme.outlineVariant),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x0A0F172A),
                    blurRadius: 12,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: [
                  TextFormField(
                    controller: _titleController,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'Title',
                      hintText: 'e.g., Weekend English Conversation Circle',
                      prefixIcon: Icon(
                        Icons.title_rounded,
                        color: AppTheme.primaryBlue,
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().length < 5) {
                        return 'Please enter at least 5 characters.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    initialValue: _selectedCategory,
                    decoration: InputDecoration(
                      labelText: 'Category',
                      prefixIcon: Icon(
                        _iconForCategory(_selectedCategory),
                        color: AppTheme.primaryBlue,
                      ),
                    ),
                    items: _categories
                        .map(
                          (category) => DropdownMenuItem(
                            value: category,
                            child: Text(category),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setState(() => _selectedCategory = value);
                      }
                    },
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _languageController,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'Language',
                      hintText: 'e.g., English, Spanish, Multilingual',
                      prefixIcon: Icon(
                        Icons.translate_rounded,
                        color: AppTheme.primaryBlue,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _locationController,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'Location',
                      hintText: 'Library, community center, or address',
                      prefixIcon: Icon(
                        Icons.location_on_outlined,
                        color: AppTheme.primaryBlue,
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please provide a location.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _descriptionController,
                    maxLines: 4,
                    decoration: const InputDecoration(
                      labelText: 'Description',
                      hintText: 'Describe what participants will practice...',
                      alignLabelWithHint: true,
                      prefixIcon: Padding(
                        padding: EdgeInsets.only(bottom: 62),
                        child: Icon(
                          Icons.notes_rounded,
                          color: AppTheme.primaryBlue,
                        ),
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().length < 10) {
                        return 'Please enter at least 10 characters.';
                      }
                      return null;
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            FilledButton.icon(
              onPressed: _submit,
              icon: const Icon(Icons.publish_rounded),
              label: const Text('Save Opportunity'),
            ),
          ],
        ),
      ),
    );
  }
}
