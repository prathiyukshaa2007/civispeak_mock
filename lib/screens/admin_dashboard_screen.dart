import 'package:material_ui/material_ui.dart';

import '../core/theme/app_theme.dart';
import '../models/civic_issue.dart';
import '../models/language_opportunity.dart';
import '../services/auth_service.dart';
import '../services/connection_service.dart';
import '../services/notification_service.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({
    super.key,
    required this.opportunities,
    required this.issues,
    required this.onRemoveOpportunity,
  });

  final List<LanguageOpportunity> opportunities;
  final List<CivicIssue> issues;
  final ValueChanged<String> onRemoveOpportunity;

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  final Set<String> _approvedOpportunityIds = {};

  @override
  Widget build(BuildContext context) {
    final auth = AuthScope.of(context);

    if (!auth.isAdmin) {
      return Scaffold(
        appBar: AppBar(title: const Text('Admin Dashboard')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                color: AppTheme.white,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: AppTheme.borderGrey),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      color: const Color(0xFFFEF2F2),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: const Icon(
                      Icons.admin_panel_settings_outlined,
                      size: 30,
                      color: Color(0xFFB91C1C),
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Access Restricted',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.charcoal,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Only administrators can view user records, activity '
                    'statistics, and moderation controls.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppTheme.mutedGrey,
                      fontSize: 13,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 20),
                  FilledButton.icon(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.arrow_back_rounded),
                    label: const Text('Go Back'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final users = auth.users;
    final pendingRequests = ConnectionScope.of(context).pendingIncomingCount;
    final unreadAlerts = NotificationScope.of(context).unreadCount;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Admin Dashboard',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppTheme.deepBlue, AppTheme.primaryBlue],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(22),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(
                      Icons.analytics_rounded,
                      color: Color(0xFFDBEAFE),
                      size: 18,
                    ),
                    SizedBox(width: 6),
                    Text(
                      'Activity Statistics',
                      style: TextStyle(
                        color: AppTheme.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    _AdminStatTile(
                      label: 'Users',
                      value: '${users.length}',
                      icon: Icons.people_rounded,
                    ),
                    const SizedBox(width: 8),
                    _AdminStatTile(
                      label: 'Opportunities',
                      value: '${widget.opportunities.length}',
                      icon: Icons.explore_rounded,
                    ),
                    const SizedBox(width: 8),
                    _AdminStatTile(
                      label: 'Pending',
                      value: '$pendingRequests',
                      icon: Icons.hourglass_top_rounded,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    _AdminStatTile(
                      label: 'Civic Issues',
                      value: '${widget.issues.length}',
                      icon: Icons.report_outlined,
                    ),
                    const SizedBox(width: 8),
                    _AdminStatTile(
                      label: 'Unread Alerts',
                      value: '$unreadAlerts',
                      icon: Icons.notifications_active_outlined,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              const Icon(
                Icons.people_outline_rounded,
                size: 18,
                color: AppTheme.primaryBlue,
              ),
              const SizedBox(width: 6),
              Text(
                'Users (${users.length})',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          for (final user in users) ...[
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: colorScheme.surface,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: colorScheme.outlineVariant),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: ProfileAvatarPresets.at(
                      user.avatarIndex,
                    ).background,
                    child: Icon(
                      ProfileAvatarPresets.at(user.avatarIndex).icon,
                      size: 20,
                      color: AppTheme.white,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                user.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: user.isAdmin
                                    ? AppTheme.deepBlue
                                    : AppTheme.softBlue,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                user.isAdmin ? 'Admin' : 'Citizen',
                                style: TextStyle(
                                  color: user.isAdmin
                                      ? AppTheme.white
                                      : AppTheme.primaryBlue,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                        Text(
                          '${user.email} • ${user.district}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (!user.isAdmin)
                    IconButton(
                      tooltip: 'Remove user',
                      icon: const Icon(
                        Icons.person_remove_outlined,
                        color: Color(0xFFB91C1C),
                        size: 20,
                      ),
                      onPressed: () {
                        auth.removeUser(user.email);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Removed user ${user.email}.'),
                          ),
                        );
                      },
                    ),
                ],
              ),
            ),
            const SizedBox(height: 10),
          ],
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(
                Icons.shield_outlined,
                size: 18,
                color: AppTheme.primaryBlue,
              ),
              const SizedBox(width: 6),
              Text(
                'Opportunities Moderation (${widget.opportunities.length})',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (widget.opportunities.isEmpty)
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: colorScheme.surface,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: colorScheme.outlineVariant),
              ),
              child: const Text(
                'No opportunities left to moderate.',
                textAlign: TextAlign.center,
              ),
            )
          else
            for (final opportunity in widget.opportunities) ...[
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: colorScheme.surface,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: colorScheme.outlineVariant),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          opportunity.icon,
                          size: 18,
                          color: AppTheme.primaryBlue,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            opportunity.title,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        if (_approvedOpportunityIds.contains(opportunity.id))
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: AppTheme.blueTint,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Text(
                              'Approved',
                              style: TextStyle(
                                color: AppTheme.deepBlue,
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${opportunity.category} • ${opportunity.language} • ${opportunity.location}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () {
                              setState(
                                () => _approvedOpportunityIds.add(
                                  opportunity.id,
                                ),
                              );
                            },
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppTheme.primaryBlue,
                              side: const BorderSide(color: AppTheme.blueTint),
                              visualDensity: VisualDensity.compact,
                            ),
                            icon: const Icon(Icons.verified_outlined, size: 16),
                            label: const Text('Approve'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () {
                              widget.onRemoveOpportunity(opportunity.id);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'Removed "${opportunity.title}".',
                                  ),
                                ),
                              );
                            },
                            style: OutlinedButton.styleFrom(
                              foregroundColor: const Color(0xFFB91C1C),
                              side: const BorderSide(color: Color(0xFFFECACA)),
                              backgroundColor: const Color(0xFFFEF2F2),
                              visualDensity: VisualDensity.compact,
                            ),
                            icon: const Icon(Icons.delete_outline, size: 16),
                            label: const Text('Remove'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
            ],
        ],
      ),
    );
  }
}

class _AdminStatTile extends StatelessWidget {
  const _AdminStatTile({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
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
                  value,
                  style: const TextStyle(
                    color: AppTheme.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 3),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Color(0xFFDBEAFE),
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
