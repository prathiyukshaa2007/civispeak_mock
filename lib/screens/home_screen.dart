import 'package:material_ui/material_ui.dart';

import '../core/constants/app_constants.dart';
import '../data/sample_issues.dart';
import '../models/civic_issue.dart';
import '../widgets/issue_card.dart';
import 'issue_detail_screen.dart';
import 'report_issue_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final List<CivicIssue> _issues = buildSampleIssues();
  String _selectedCategory = 'All';

  List<CivicIssue> get _filteredIssues {
    if (_selectedCategory == 'All') return _issues;
    return _issues
        .where((issue) => issue.category == _selectedCategory)
        .toList();
  }

  int _countByStatus(IssueStatus status) =>
      _issues.where((issue) => issue.status == status).length;

  void _toggleUpvote(String issueId) {
    setState(() {
      final index = _issues.indexWhere((issue) => issue.id == issueId);
      if (index == -1) return;
      final current = _issues[index];
      _issues[index] = current.copyWith(
        isUpvoted: !current.isUpvoted,
        upvotes: current.isUpvoted ? current.upvotes - 1 : current.upvotes + 1,
      );
    });
  }

  Future<void> _openReportIssue() async {
    final newIssue = await Navigator.of(context).push<CivicIssue>(
      MaterialPageRoute(builder: (_) => const ReportIssueScreen()),
    );

    if (newIssue == null || !mounted) return;

    setState(() {
      _issues.insert(0, newIssue);
      _selectedCategory = 'All';
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Issue submitted to CiviSpeak.')),
    );
  }

  Future<void> _openIssueDetail(CivicIssue issue) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => StatefulBuilder(
          builder: (context, setModalState) {
            final latest = _issues.firstWhere(
              (item) => item.id == issue.id,
              orElse: () => issue,
            );
            return IssueDetailScreen(
              issue: latest,
              onToggleUpvote: () {
                _toggleUpvote(latest.id);
                setModalState(() {});
              },
            );
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final filtered = _filteredIssues;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              AppConstants.appName,
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
            Text(
              AppConstants.appTagline,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Row(
              children: [
                _SummaryMetric(
                  label: 'Open',
                  count: _countByStatus(IssueStatus.open),
                  color: const Color(0xFFE65100),
                ),
                const SizedBox(width: 8),
                _SummaryMetric(
                  label: 'Active',
                  count: _countByStatus(IssueStatus.inProgress),
                  color: const Color(0xFF1565C0),
                ),
                const SizedBox(width: 8),
                _SummaryMetric(
                  label: 'Resolved',
                  count: _countByStatus(IssueStatus.resolved),
                  color: const Color(0xFF2E7D32),
                ),
              ],
            ),
          ),
          SizedBox(
            height: 52,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              scrollDirection: Axis.horizontal,
              itemCount: AppConstants.issueCategories.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final category = AppConstants.issueCategories[index];
                final isSelected = category == _selectedCategory;
                return ChoiceChip(
                  label: Text(category),
                  selected: isSelected,
                  onSelected: (_) {
                    setState(() => _selectedCategory = category);
                  },
                );
              },
            ),
          ),
          Expanded(
            child: filtered.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.forum_outlined,
                            size: 48,
                            color: colorScheme.onSurfaceVariant,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'No reports in $_selectedCategory yet.',
                            style: theme.textTheme.titleMedium,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Tap "Report Issue" to add the first update.',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                    itemCount: filtered.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final issue = filtered[index];
                      return IssueCard(
                        issue: issue,
                        onTap: () => _openIssueDetail(issue),
                        onUpvote: () => _toggleUpvote(issue.id),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openReportIssue,
        icon: const Icon(Icons.add_comment_outlined),
        label: const Text('Report Issue'),
      ),
    );
  }
}

class _SummaryMetric extends StatelessWidget {
  const _SummaryMetric({
    required this.label,
    required this.count,
    required this.color,
  });

  final String label;
  final int count;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '$count',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: color,
                ),
              ),
              Text(
                label,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
