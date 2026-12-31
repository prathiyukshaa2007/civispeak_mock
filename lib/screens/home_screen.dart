import 'package:material_ui/material_ui.dart';

import '../core/constants/app_constants.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/app_animations.dart';
import '../data/sample_services.dart';
import '../models/civic_issue.dart';
import '../services/notification_service.dart';
import '../widgets/issue_card.dart';
import '../widgets/service_opportunity_card.dart';
import 'project_details_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.issues,
    required this.onToggleUpvote,
    required this.onOpenDetail,
    required this.onReportIssue,
    this.onNavigateTab,
    this.onOpenSearch,
    this.onOpenNotifications,
  });

  final List<CivicIssue> issues;
  final ValueChanged<String> onToggleUpvote;
  final ValueChanged<CivicIssue> onOpenDetail;
  final VoidCallback onReportIssue;
  final ValueChanged<int>? onNavigateTab;
  final VoidCallback? onOpenSearch;
  final VoidCallback? onOpenNotifications;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _selectedCategory = 'All';

  List<CivicIssue> get _filteredIssues {
    if (_selectedCategory == 'All') return widget.issues;
    return widget.issues
        .where((issue) => issue.category == _selectedCategory)
        .toList();
  }

  int _countByStatus(IssueStatus status) =>
      widget.issues.where((issue) => issue.status == status).length;

  int get _totalUpvotes =>
      widget.issues.fold(0, (sum, issue) => sum + issue.upvotes);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final filtered = _filteredIssues;
    final unreadCount = NotificationScope.of(context).unreadCount;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        title: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppTheme.deepBlue, AppTheme.skyBlue],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.record_voice_over_rounded,
                color: AppTheme.white,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  AppConstants.appName,
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 19,
                    letterSpacing: -0.3,
                  ),
                ),
                Text(
                  AppConstants.appTagline,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          if (widget.onOpenNotifications != null)
            IconButton(
              onPressed: widget.onOpenNotifications,
              tooltip: 'Notifications',
              icon: Badge(
                isLabelVisible: unreadCount > 0,
                label: Text('$unreadCount'),
                backgroundColor: AppTheme.primaryBlue,
                child: const Icon(
                  Icons.notifications_outlined,
                  color: AppTheme.primaryBlue,
                ),
              ),
            ),
          if (widget.onOpenSearch != null)
            IconButton(
              onPressed: widget.onOpenSearch,
              tooltip: 'Search',
              icon: const Icon(
                Icons.search_rounded,
                color: AppTheme.primaryBlue,
              ),
            ),
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: IconButton.filledTonal(
              onPressed: widget.onReportIssue,
              tooltip: 'New Report',
              style: IconButton.styleFrom(
                backgroundColor: AppTheme.softBlue,
                foregroundColor: AppTheme.primaryBlue,
              ),
              icon: const Icon(Icons.add_rounded),
            ),
          ),
        ],
      ),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: FadeSlideIn(
                child: _CivicHeroCard(
                  openCount: _countByStatus(IssueStatus.open),
                  activeCount: _countByStatus(IssueStatus.inProgress),
                  resolvedCount: _countByStatus(IssueStatus.resolved),
                  totalUpvotes: _totalUpvotes,
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
              child: Row(
                children: [
                  const Icon(
                    Icons.bolt_rounded,
                    size: 18,
                    color: AppTheme.primaryBlue,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Quick Access',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: colorScheme.onSurface,
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            sliver: SliverGrid.count(
              crossAxisCount: 2,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 2.05,
              children: [
                _QuickAccessCard(
                  icon: Icons.campaign_rounded,
                  title: 'Submit Report',
                  subtitle: 'Raise an issue',
                  highlighted: true,
                  onTap: widget.onReportIssue,
                ),
                _QuickAccessCard(
                  icon: Icons.explore_rounded,
                  title: 'Explore Services',
                  subtitle: 'Browse opportunities',
                  onTap: () => widget.onNavigateTab?.call(1),
                ),
                _QuickAccessCard(
                  icon: Icons.assignment_rounded,
                  title: 'My Requests',
                  subtitle: 'Track live status',
                  onTap: () => widget.onNavigateTab?.call(2),
                ),
                _QuickAccessCard(
                  icon: Icons.person_rounded,
                  title: 'My Profile',
                  subtitle: 'Stats & alerts',
                  onTap: () => widget.onNavigateTab?.call(3),
                ),
              ],
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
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
                      color: colorScheme.onSurface,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '${governmentServiceOpportunities.length} active',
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
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
              scrollDirection: Axis.horizontal,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (
                    int i = 0;
                    i < governmentServiceOpportunities.length;
                    i++
                  ) ...[
                    ServiceOpportunityCard(
                      width: 286,
                      service: governmentServiceOpportunities[i],
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => ProjectDetailsScreen(
                              service: governmentServiceOpportunities[i],
                            ),
                          ),
                        );
                      },
                    ),
                    if (i < governmentServiceOpportunities.length - 1)
                      const SizedBox(width: 12),
                  ],
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              child: Row(
                children: [
                  Text(
                    'Service Categories',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: colorScheme.onSurface,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '${filtered.length} ${filtered.length == 1 ? 'report' : 'reports'}',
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
              height: 54,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                scrollDirection: Axis.horizontal,
                itemCount: AppConstants.issueCategories.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final category = AppConstants.issueCategories[index];
                  final isSelected = category == _selectedCategory;
                  return ChoiceChip(
                    avatar: Icon(
                      AppConstants.iconForCategory(category),
                      size: 16,
                      color: isSelected
                          ? AppTheme.white
                          : AppTheme.primaryBlue,
                    ),
                    label: Text(category),
                    selected: isSelected,
                    showCheckmark: false,
                    onSelected: (_) {
                      setState(() => _selectedCategory = category);
                    },
                  );
                },
              ),
            ),
          ),
          if (filtered.isEmpty)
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
                            Icons.forum_outlined,
                            size: 28,
                            color: AppTheme.primaryBlue,
                          ),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          'No reports in $_selectedCategory yet.',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Tap "Report Issue" to add the first update.',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
              sliver: SliverList.separated(
                itemCount: filtered.length,
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final issue = filtered[index];
                  return IssueCard(
                    issue: issue,
                    onTap: () => widget.onOpenDetail(issue),
                    onUpvote: () => widget.onToggleUpvote(issue.id),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}

class _CivicHeroCard extends StatelessWidget {
  const _CivicHeroCard({
    required this.openCount,
    required this.activeCount,
    required this.resolvedCount,
    required this.totalUpvotes,
  });

  final int openCount;
  final int activeCount;
  final int resolvedCount;
  final int totalUpvotes;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppTheme.deepBlue, AppTheme.primaryBlue, AppTheme.skyBlue],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
        boxShadow: const [
          BoxShadow(
            color: Color(0x281D4ED8),
            blurRadius: 18,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Welcome back, Civic Member',
                      style: TextStyle(
                        color: Color(0xFFDBEAFE),
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.2,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Community Pulse',
                      style: TextStyle(
                        color: AppTheme.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        height: 1.15,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Shape your neighborhood together',
                      style: TextStyle(
                        color: Color(0xFFEFF6FF),
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: const Color(0x26FFFFFF),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0x33FFFFFF)),
                ),
                child: Column(
                  children: [
                    const Icon(
                      Icons.thumb_up_rounded,
                      color: AppTheme.white,
                      size: 16,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$totalUpvotes',
                      style: const TextStyle(
                        color: AppTheme.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _HeroMetricTile(
                icon: Icons.radio_button_checked_rounded,
                label: 'Open',
                count: openCount,
              ),
              const SizedBox(width: 10),
              _HeroMetricTile(
                icon: Icons.timelapse_rounded,
                label: 'Active',
                count: activeCount,
              ),
              const SizedBox(width: 10),
              _HeroMetricTile(
                icon: Icons.check_circle_rounded,
                label: 'Resolved',
                count: resolvedCount,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _QuickAccessCard extends StatelessWidget {
  const _QuickAccessCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.highlighted = false,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Material(
      color: highlighted ? AppTheme.softBlue : colorScheme.surface,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: highlighted
                  ? AppTheme.blueTint
                  : colorScheme.outlineVariant,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: highlighted ? AppTheme.primaryBlue : AppTheme.softBlue,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  icon,
                  size: 19,
                  color: highlighted ? AppTheme.white : AppTheme.primaryBlue,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: colorScheme.onSurface,
                        fontSize: 13,
                      ),
                    ),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeroMetricTile extends StatelessWidget {
  const _HeroMetricTile({
    required this.icon,
    required this.label,
    required this.count,
  });

  final IconData icon;
  final String label;
  final int count;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
        decoration: BoxDecoration(
          color: const Color(0x22FFFFFF),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0x2BFFFFFF)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 15, color: const Color(0xFFDBEAFE)),
                const Spacer(),
                Text(
                  '$count',
                  style: const TextStyle(
                    color: AppTheme.white,
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: const TextStyle(
                color: Color(0xFFDBEAFE),
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
