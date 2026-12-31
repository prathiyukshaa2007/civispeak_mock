import 'package:material_ui/material_ui.dart';

import '../core/theme/app_theme.dart';
import '../data/sample_services.dart';
import '../models/civic_issue.dart';
import '../models/government_service.dart';
import '../models/language_opportunity.dart';
import '../widgets/issue_card.dart';
import '../widgets/language_opportunity_card.dart';
import '../widgets/service_opportunity_card.dart';
import 'opportunity_details_screen.dart';
import 'project_details_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({
    super.key,
    required this.opportunities,
    required this.issues,
    required this.onToggleUpvote,
    required this.onOpenIssueDetail,
  });

  final List<LanguageOpportunity> opportunities;
  final List<CivicIssue> issues;
  final ValueChanged<String> onToggleUpvote;
  final ValueChanged<CivicIssue> onOpenIssueDetail;

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _searchController = TextEditingController();
  String _query = '';
  String _selectedLanguage = 'All';
  String _selectedLocation = 'All';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<String> get _languageOptions {
    final values = <String>{'All'};
    for (final item in widget.opportunities) {
      values.add(item.language);
    }
    return values.toList();
  }

  List<String> get _locationOptions {
    final values = <String>{'All'};
    for (final item in widget.opportunities) {
      values.add(item.location);
    }
    for (final issue in widget.issues) {
      values.add(issue.location);
    }
    return values.toList();
  }

  List<LanguageOpportunity> get _matchingOpportunities {
    final q = _query.trim().toLowerCase();
    return widget.opportunities.where((item) {
      final matchesTitle = q.isEmpty || item.title.toLowerCase().contains(q);
      final matchesLanguage =
          _selectedLanguage == 'All' || item.language == _selectedLanguage;
      final matchesLocation =
          _selectedLocation == 'All' || item.location == _selectedLocation;
      return matchesTitle && matchesLanguage && matchesLocation;
    }).toList();
  }

  List<GovernmentServiceOpportunity> get _matchingServices {
    if (_selectedLanguage != 'All' || _selectedLocation != 'All') {
      return const [];
    }
    final q = _query.trim().toLowerCase();
    return governmentServiceOpportunities.where((service) {
      if (q.isEmpty) return true;
      return service.title.toLowerCase().contains(q) ||
          service.domain.toLowerCase().contains(q);
    }).toList();
  }

  List<CivicIssue> get _matchingIssues {
    if (_selectedLanguage != 'All') return const [];
    final q = _query.trim().toLowerCase();
    return widget.issues.where((issue) {
      final matchesTitle = q.isEmpty || issue.title.toLowerCase().contains(q);
      final matchesLocation =
          _selectedLocation == 'All' || issue.location == _selectedLocation;
      return matchesTitle && matchesLocation;
    }).toList();
  }

  bool get _hasActiveFilters =>
      _query.trim().isNotEmpty ||
      _selectedLanguage != 'All' ||
      _selectedLocation != 'All';

  void _clearFilters() {
    _searchController.clear();
    setState(() {
      _query = '';
      _selectedLanguage = 'All';
      _selectedLocation = 'All';
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final opportunities = _matchingOpportunities;
    final services = _matchingServices;
    final issues = _matchingIssues;
    final totalResults = opportunities.length + services.length + issues.length;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Search CiviSpeak',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        actions: [
          if (_hasActiveFilters)
            TextButton(
              onPressed: _clearFilters,
              child: const Text('Clear'),
            ),
        ],
      ),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
              child: TextField(
                controller: _searchController,
                autofocus: false,
                onChanged: (value) => setState(() => _query = value),
                decoration: InputDecoration(
                  hintText: 'Search opportunities by title...',
                  prefixIcon: const Icon(
                    Icons.search_rounded,
                    color: AppTheme.primaryBlue,
                  ),
                  suffixIcon: _query.isEmpty
                      ? null
                      : IconButton(
                          icon: const Icon(Icons.close_rounded),
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _query = '');
                          },
                        ),
                  fillColor: AppTheme.white,
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
              child: Row(
                children: [
                  const Icon(
                    Icons.translate_rounded,
                    size: 16,
                    color: AppTheme.primaryBlue,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Language',
                    style: theme.textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: SizedBox(
              height: 48,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 6,
                ),
                scrollDirection: Axis.horizontal,
                itemCount: _languageOptions.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final language = _languageOptions[index];
                  return ChoiceChip(
                    label: Text(language),
                    selected: _selectedLanguage == language,
                    showCheckmark: false,
                    onSelected: (_) =>
                        setState(() => _selectedLanguage = language),
                  );
                },
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
              child: Row(
                children: [
                  const Icon(
                    Icons.location_on_rounded,
                    size: 16,
                    color: AppTheme.primaryBlue,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Location',
                    style: theme.textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: SizedBox(
              height: 48,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 6,
                ),
                scrollDirection: Axis.horizontal,
                itemCount: _locationOptions.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final location = _locationOptions[index];
                  return ChoiceChip(
                    label: Text(location),
                    selected: _selectedLocation == location,
                    showCheckmark: false,
                    onSelected: (_) =>
                        setState(() => _selectedLocation = location),
                  );
                },
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Row(
                children: [
                  Text(
                    'Search Results',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.softBlue,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppTheme.blueTint),
                    ),
                    child: Text(
                      '$totalResults ${totalResults == 1 ? 'match' : 'matches'}',
                      style: const TextStyle(
                        color: AppTheme.primaryBlue,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (totalResults == 0)
            SliverFillRemaining(
              hasScrollBody: false,
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(28),
                    decoration: BoxDecoration(
                      color: colorScheme.surface,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: colorScheme.outlineVariant),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                            color: AppTheme.softBlue,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: const Icon(
                            Icons.search_off_rounded,
                            size: 28,
                            color: AppTheme.primaryBlue,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'No matching results found',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Try another title keyword or adjust the language and location filters.',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            )
          else ...[
            if (opportunities.isNotEmpty) ...[
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                  child: Text(
                    'Language Practice Opportunities (${opportunities.length})',
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: AppTheme.primaryBlue,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                sliver: SliverList.separated(
                  itemCount: opportunities.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final item = opportunities[index];
                    return LanguageOpportunityCard(
                      opportunity: item,
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) =>
                                OpportunityDetailsScreen(opportunity: item),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
            if (services.isNotEmpty) ...[
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                  child: Text(
                    'Government Services (${services.length})',
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: AppTheme.primaryBlue,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                sliver: SliverList.separated(
                  itemCount: services.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final service = services[index];
                    return ServiceOpportunityCard(
                      service: service,
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) =>
                                ProjectDetailsScreen(service: service),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
            if (issues.isNotEmpty) ...[
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                  child: Text(
                    'Civic Reports (${issues.length})',
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: AppTheme.primaryBlue,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
                sliver: SliverList.separated(
                  itemCount: issues.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final issue = issues[index];
                    return IssueCard(
                      issue: issue,
                      onTap: () => widget.onOpenIssueDetail(issue),
                      onUpvote: () => widget.onToggleUpvote(issue.id),
                    );
                  },
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }
}
