import 'package:material_ui/material_ui.dart';

import '../core/constants/app_constants.dart';
import '../core/theme/app_theme.dart';
import '../data/sample_language_opportunities.dart';
import '../data/sample_services.dart';
import '../models/civic_issue.dart';
import '../models/language_opportunity.dart';
import '../widgets/issue_card.dart';
import '../widgets/language_opportunity_card.dart';
import '../widgets/service_opportunity_card.dart';
import 'opportunity_details_screen.dart';
import 'project_details_screen.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({
    super.key,
    required this.issues,
    required this.onToggleUpvote,
    required this.onOpenDetail,
    this.opportunities,
    this.onPostOpportunity,
    this.onOpenSearch,
  });

  final List<CivicIssue> issues;
  final ValueChanged<String> onToggleUpvote;
  final ValueChanged<CivicIssue> onOpenDetail;
  final List<LanguageOpportunity>? opportunities;
  final VoidCallback? onPostOpportunity;
  final VoidCallback? onOpenSearch;

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final _searchController = TextEditingController();
  String _query = '';
  String _selectedCategory = 'All';
  String _selectedLanguageCategory = 'All';
  bool _sortByVotes = true;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<String> get _categories =>
      AppConstants.issueCategories.where((c) => c != 'All').toList();

  List<CivicIssue> get _results {
    final normalized = _query.trim().toLowerCase();
    final filtered = widget.issues.where((issue) {
      final matchesCategory =
          _selectedCategory == 'All' || issue.category == _selectedCategory;
      final matchesQuery = normalized.isEmpty ||
          issue.title.toLowerCase().contains(normalized) ||
          issue.description.toLowerCase().contains(normalized) ||
          issue.location.toLowerCase().contains(normalized) ||
          issue.category.toLowerCase().contains(normalized);
      return matchesCategory && matchesQuery;
    }).toList();

    filtered.sort(
      (a, b) => _sortByVotes
          ? b.upvotes.compareTo(a.upvotes)
          : b.createdAt.compareTo(a.createdAt),
    );
    return filtered;
  }

  int _countForCategory(String category) =>
      widget.issues.where((issue) => issue.category == category).length;

  List<LanguageOpportunity> get _languageResults {
    final source = widget.opportunities ?? languagePracticeOpportunities;
    final normalized = _query.trim().toLowerCase();
    return source.where((item) {
      final matchesCategory = _selectedLanguageCategory == 'All' ||
          item.category == _selectedLanguageCategory;
      final matchesQuery = normalized.isEmpty ||
          item.title.toLowerCase().contains(normalized) ||
          item.language.toLowerCase().contains(normalized) ||
          item.category.toLowerCase().contains(normalized) ||
          item.location.toLowerCase().contains(normalized) ||
          item.description.toLowerCase().contains(normalized);
      return matchesCategory && matchesQuery;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final results = _results;
    final languageResults = _languageResults;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        title: const Text(
          'Explore',
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 21),
        ),
        actions: [
          if (widget.onOpenSearch != null)
            IconButton(
              onPressed: widget.onOpenSearch,
              tooltip: 'Search',
              icon: const Icon(
                Icons.search_rounded,
                color: AppTheme.primaryBlue,
              ),
            ),
          if (widget.onPostOpportunity != null)
            Padding(
              padding: const EdgeInsets.only(right: 6),
              child: FilledButton.icon(
                onPressed: widget.onPostOpportunity,
                style: FilledButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                ),
                icon: const Icon(Icons.add_rounded, size: 17),
                label: const Text('Post'),
              ),
            ),
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: ActionChip(
              avatar: Icon(
                _sortByVotes
                    ? Icons.trending_up_rounded
                    : Icons.schedule_rounded,
                size: 16,
                color: AppTheme.primaryBlue,
              ),
              label: Text(_sortByVotes ? 'Top Voted' : 'Newest'),
              backgroundColor: AppTheme.softBlue,
              side: const BorderSide(color: AppTheme.blueTint),
              onPressed: () => setState(() => _sortByVotes = !_sortByVotes),
            ),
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
                onChanged: (value) => setState(() => _query = value),
                decoration: InputDecoration(
                  hintText: 'Search language practice, issues, or topics...',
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
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              child: Row(
                children: [
                  const Icon(
                    Icons.translate_rounded,
                    size: 18,
                    color: AppTheme.primaryBlue,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Language Practice Opportunities',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '${languageResults.length} found',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: AppTheme.primaryBlue,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: SizedBox(
              height: 52,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                scrollDirection: Axis.horizontal,
                itemCount: languagePracticeCategories.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final category = languagePracticeCategories[index];
                  final isSelected = category == _selectedLanguageCategory;
                  return ChoiceChip(
                    label: Text(category),
                    selected: isSelected,
                    showCheckmark: false,
                    onSelected: (_) {
                      setState(() => _selectedLanguageCategory = category);
                    },
                  );
                },
              ),
            ),
          ),
          if (languageResults.isEmpty)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                child: Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: colorScheme.surface,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: colorScheme.outlineVariant),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.search_off_rounded,
                        color: AppTheme.primaryBlue,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'No language practice sessions match your search.',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
              sliver: SliverList.separated(
                itemCount: languageResults.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final item = languageResults[index];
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
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
              child: Row(
                children: [
                  Text(
                    'Topics',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const Spacer(),
                  if (_selectedCategory != 'All')
                    TextButton(
                      onPressed: () =>
                          setState(() => _selectedCategory = 'All'),
                      child: const Text('Show All'),
                    ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            sliver: SliverGrid.count(
              crossAxisCount: 3,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 1.15,
              children: _categories.map((category) {
                final isSelected = _selectedCategory == category;
                final count = _countForCategory(category);
                return Material(
                  color: isSelected ? AppTheme.primaryBlue : colorScheme.surface,
                  borderRadius: BorderRadius.circular(16),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () {
                      setState(() {
                        _selectedCategory = isSelected ? 'All' : category;
                      });
                    },
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: isSelected
                              ? AppTheme.primaryBlue
                              : colorScheme.outlineVariant,
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            AppConstants.iconForCategory(category),
                            size: 22,
                            color: isSelected
                                ? AppTheme.white
                                : AppTheme.primaryBlue,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            category,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: isSelected
                                  ? AppTheme.white
                                  : colorScheme.onSurface,
                            ),
                          ),
                          Text(
                            '$count ${count == 1 ? 'item' : 'items'}',
                            style: TextStyle(
                              fontSize: 11,
                              color: isSelected
                                  ? const Color(0xFFDBEAFE)
                                  : colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 18, 16, 8),
              child: Row(
                children: [
                  Text(
                    _selectedCategory == 'All'
                        ? 'Trending Reports'
                        : '$_selectedCategory Reports',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '${results.length} found',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: AppTheme.primaryBlue,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (results.isEmpty)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: colorScheme.surface,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: colorScheme.outlineVariant),
                  ),
                  child: Column(
                    children: [
                      const Icon(
                        Icons.search_off_rounded,
                        size: 36,
                        color: AppTheme.primaryBlue,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'No matching reports found',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Try a different keyword or clear the category filter.',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 18),
              sliver: SliverList.separated(
                itemCount: results.length,
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final issue = results[index];
                  return IssueCard(
                    issue: issue,
                    onTap: () => widget.onOpenDetail(issue),
                    onUpvote: () => widget.onToggleUpvote(issue.id),
                  );
                },
              ),
            ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 10),
              child: Row(
                children: [
                  const Icon(
                    Icons.account_balance_rounded,
                    size: 18,
                    color: AppTheme.primaryBlue,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Government Service Opportunities',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
            sliver: SliverList.separated(
              itemCount: governmentServiceOpportunities.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                return ServiceOpportunityCard(
                  service: governmentServiceOpportunities[index],
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => ProjectDetailsScreen(
                          service: governmentServiceOpportunities[index],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
