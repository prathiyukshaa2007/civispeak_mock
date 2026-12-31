import 'package:material_ui/material_ui.dart';

import '../core/theme/app_theme.dart';
import '../core/utils/app_animations.dart';
import '../data/sample_issues.dart';
import '../data/sample_language_opportunities.dart';
import '../models/civic_issue.dart';
import '../models/language_opportunity.dart';
import '../services/firestore_service.dart';
import '../services/notification_service.dart';
import 'admin_dashboard_screen.dart';
import 'explore_screen.dart';
import 'home_screen.dart';
import 'issue_detail_screen.dart';
import 'notifications_screen.dart';
import 'post_opportunity_screen.dart';
import 'profile_screen.dart';
import 'report_issue_screen.dart';
import 'requests_screen.dart';
import 'search_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  final List<CivicIssue> _issues = buildSampleIssues();
  final List<LanguageOpportunity> _opportunities = List.of(
    languagePracticeOpportunities,
  );
  final FirestoreService _firestoreService = FirestoreService();
  int _selectedIndex = 0;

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
      AppPageRoute(builder: (_) => const ReportIssueScreen()),
    );

    if (newIssue == null || !mounted) return;

    setState(() {
      _issues.insert(0, newIssue);
      _selectedIndex = 0;
    });

    _firestoreService.saveCivicIssue(newIssue);

    NotificationScope.of(context).notifyNewRequest(
      title: 'New civic request submitted',
      message: '"${newIssue.title}" has been added to tracking.',
    );

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Row(
          children: [
            Icon(Icons.check_circle_rounded, color: AppTheme.skyBlue, size: 18),
            SizedBox(width: 8),
            Text('Issue submitted to CiviSpeak.'),
          ],
        ),
      ),
    );
  }

  Future<void> _openPostOpportunity() async {
    final created = await Navigator.of(context).push<LanguageOpportunity>(
      AppPageRoute(builder: (_) => const PostOpportunityScreen()),
    );

    if (created == null || !mounted) return;

    setState(() {
      _opportunities.insert(0, created);
      _selectedIndex = 1;
    });

    _firestoreService.saveOpportunity(created);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Row(
          children: [
            Icon(Icons.check_circle_rounded, color: AppTheme.skyBlue, size: 18),
            SizedBox(width: 8),
            Text('Opportunity posted and saved.'),
          ],
        ),
      ),
    );
  }

  void _removeOpportunity(String id) {
    setState(() {
      _opportunities.removeWhere((item) => item.id == id);
    });
    _firestoreService.deleteOpportunity(id);
  }

  void _openAdminDashboard() {
    Navigator.of(context).push(
      AppPageRoute<void>(
        builder: (_) => StatefulBuilder(
          builder: (context, setRouteState) => AdminDashboardScreen(
            opportunities: _opportunities,
            issues: _issues,
            onRemoveOpportunity: (id) {
              _removeOpportunity(id);
              setRouteState(() {});
            },
          ),
        ),
      ),
    );
  }

  void _openNotifications() {
    Navigator.of(context).push(
      AppPageRoute<void>(
        builder: (_) => const NotificationsScreen(),
      ),
    );
  }

  void _openSearch() {
    Navigator.of(context).push(
      AppPageRoute<void>(
        builder: (_) => SearchScreen(
          opportunities: _opportunities,
          issues: _issues,
          onToggleUpvote: _toggleUpvote,
          onOpenIssueDetail: _openIssueDetail,
        ),
      ),
    );
  }

  Future<void> _openIssueDetail(CivicIssue issue) async {
    await Navigator.of(context).push<void>(
      AppPageRoute(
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
    final colorScheme = Theme.of(context).colorScheme;

    final screens = [
      HomeScreen(
        issues: _issues,
        onToggleUpvote: _toggleUpvote,
        onOpenDetail: _openIssueDetail,
        onReportIssue: _openReportIssue,
        onNavigateTab: (index) => setState(() => _selectedIndex = index),
        onOpenSearch: _openSearch,
        onOpenNotifications: _openNotifications,
      ),
      ExploreScreen(
        issues: _issues,
        opportunities: _opportunities,
        onToggleUpvote: _toggleUpvote,
        onOpenDetail: _openIssueDetail,
        onPostOpportunity: _openPostOpportunity,
        onOpenSearch: _openSearch,
      ),
      RequestsScreen(
        issues: _issues,
        onToggleUpvote: _toggleUpvote,
        onOpenDetail: _openIssueDetail,
        onReportIssue: _openReportIssue,
        onOpenSearch: _openSearch,
      ),
      ProfileScreen(
        issues: _issues,
        onOpenRequests: () => setState(() => _selectedIndex = 2),
        onReportIssue: _openReportIssue,
        onOpenSearch: _openSearch,
        onOpenAdminDashboard: _openAdminDashboard,
      ),
    ];

    return Scaffold(
      body: AnimatedSwitcher(
        duration: AppTheme.animFast,
        switchInCurve: AppTheme.animCurve,
        child: KeyedSubtree(
          key: ValueKey<int>(_selectedIndex),
          child: IndexedStack(
            index: _selectedIndex,
            children: screens,
          ),
        ),
      ),
      floatingActionButton: AnimatedSwitcher(
        duration: AppTheme.animFast,
        transitionBuilder: (child, animation) => ScaleTransition(
          scale: animation,
          child: FadeTransition(opacity: animation, child: child),
        ),
        child: _selectedIndex == 0
            ? FloatingActionButton.extended(
                key: const ValueKey('report_fab'),
                onPressed: _openReportIssue,
                icon: const Icon(Icons.campaign_rounded),
                label: const Text(
                  'Report Issue',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              )
            : const SizedBox.shrink(key: ValueKey('empty_fab')),
      ),
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          color: colorScheme.surface,
          border: Border(
            top: BorderSide(color: colorScheme.outlineVariant),
          ),
        ),
        child: NavigationBar(
          animationDuration: AppTheme.animNormal,
          selectedIndex: _selectedIndex,
          backgroundColor: colorScheme.surface,
          indicatorColor: AppTheme.blueTint,
          labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
          onDestinationSelected: (index) {
            setState(() => _selectedIndex = index);
          },
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(
                Icons.home_rounded,
                color: AppTheme.primaryBlue,
              ),
              label: 'Home',
            ),
            NavigationDestination(
              icon: Icon(Icons.explore_outlined),
              selectedIcon: Icon(
                Icons.explore_rounded,
                color: AppTheme.primaryBlue,
              ),
              label: 'Explore',
            ),
            NavigationDestination(
              icon: Icon(Icons.assignment_outlined),
              selectedIcon: Icon(
                Icons.assignment_rounded,
                color: AppTheme.primaryBlue,
              ),
              label: 'Requests',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline_rounded),
              selectedIcon: Icon(
                Icons.person_rounded,
                color: AppTheme.primaryBlue,
              ),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}
