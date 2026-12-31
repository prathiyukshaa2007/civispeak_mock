import 'package:material_ui/material_ui.dart';

import '../core/constants/app_constants.dart';
import '../core/theme/app_theme.dart';
import '../models/civic_issue.dart';
import '../services/auth_service.dart';
import 'auth/login_screen.dart';
import 'edit_profile_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({
    super.key,
    required this.issues,
    required this.onOpenRequests,
    required this.onReportIssue,
    this.onOpenSearch,
    this.onOpenAdminDashboard,
  });

  final List<CivicIssue> issues;
  final VoidCallback onOpenRequests;
  final VoidCallback onReportIssue;
  final VoidCallback? onOpenSearch;
  final VoidCallback? onOpenAdminDashboard;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _notificationsEnabled = true;
  bool _statusAlertsEnabled = true;

  int get _supportedCount =>
      widget.issues.where((issue) => issue.isUpvoted).length;

  int get _resolvedCount => widget.issues
      .where((issue) => issue.status == IssueStatus.resolved)
      .length;

  Future<void> _confirmLogout(BuildContext context) async {
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Log Out'),
        content: const Text(
          'Are you sure you want to sign out of your CiviSpeak account?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Log Out'),
          ),
        ],
      ),
    );

    if (shouldLogout != true || !context.mounted) return;

    AuthScope.of(context).signOut();
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => const LoginScreen()),
      (_) => false,
    );
  }

  Future<void> _openEditProfile(BuildContext context) async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(builder: (_) => const EditProfileScreen()),
    );

    if (saved != true || !context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Row(
          children: [
            Icon(Icons.check_circle_rounded, color: AppTheme.skyBlue, size: 18),
            SizedBox(width: 8),
            Text('Profile updated successfully.'),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final user = AuthScope.of(context).currentUser;
    final displayName = user?.name ?? 'Civic Member';
    final displayDistrict = user?.district ?? 'Downtown District';
    final displayEmail = user?.email ?? 'citizen@civispeak.org';
    final avatarPreset = ProfileAvatarPresets.at(user?.avatarIndex ?? 0);

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        title: const Text(
          'Profile',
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
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: IconButton.filledTonal(
              tooltip: 'Edit Profile',
              onPressed: () => _openEditProfile(context),
              style: IconButton.styleFrom(
                backgroundColor: AppTheme.softBlue,
                foregroundColor: AppTheme.primaryBlue,
              ),
              icon: const Icon(Icons.edit_rounded, size: 20),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [
                  AppTheme.deepBlue,
                  AppTheme.primaryBlue,
                  AppTheme.skyBlue,
                ],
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
              children: [
                Row(
                  children: [
                    GestureDetector(
                      onTap: () => _openEditProfile(context),
                      child: Stack(
                        children: [
                          Container(
                            width: 64,
                            height: 64,
                            decoration: BoxDecoration(
                              color: avatarPreset.background,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: const Color(0xAAFFFFFF),
                                width: 2.5,
                              ),
                            ),
                            child: Icon(
                              avatarPreset.icon,
                              size: 32,
                              color: AppTheme.white,
                            ),
                          ),
                          Positioned(
                            right: 0,
                            bottom: 0,
                            child: Container(
                              width: 22,
                              height: 22,
                              decoration: BoxDecoration(
                                color: AppTheme.white,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: AppTheme.deepBlue,
                                  width: 1.5,
                                ),
                              ),
                              child: const Icon(
                                Icons.camera_alt_rounded,
                                size: 12,
                                color: AppTheme.primaryBlue,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            displayName,
                            style: const TextStyle(
                              color: AppTheme.white,
                              fontSize: 19,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            displayEmail,
                            style: const TextStyle(
                              color: Color(0xFFEFF6FF),
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Row(
                            children: [
                              const Icon(
                                Icons.location_on_rounded,
                                size: 14,
                                color: Color(0xFFDBEAFE),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                displayDistrict,
                                style: const TextStyle(
                                  color: Color(0xFFDBEAFE),
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    _ProfileStat(
                      label: 'Reports',
                      value: '${widget.issues.length}',
                    ),
                    const SizedBox(width: 10),
                    _ProfileStat(
                      label: 'Supported',
                      value: '$_supportedCount',
                    ),
                    const SizedBox(width: 10),
                    _ProfileStat(
                      label: 'Resolved',
                      value: '$_resolvedCount',
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Text(
            'Quick Actions',
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 10),
          Material(
            color: colorScheme.surface,
            clipBehavior: Clip.antiAlias,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
              side: BorderSide(color: colorScheme.outlineVariant),
            ),
            child: Column(
              children: [
                _ActionTile(
                  icon: Icons.edit_outlined,
                  title: 'Edit Account Details',
                  subtitle: 'Update your name, email, and profile image',
                  onTap: () => _openEditProfile(context),
                ),
                Divider(height: 1, color: colorScheme.outlineVariant),
                _ActionTile(
                  icon: Icons.assignment_rounded,
                  title: 'View My Requests',
                  subtitle: 'Track open, active, and resolved reports',
                  onTap: widget.onOpenRequests,
                ),
                Divider(height: 1, color: colorScheme.outlineVariant),
                _ActionTile(
                  icon: Icons.campaign_rounded,
                  title: 'Report a New Issue',
                  subtitle: 'Help improve your neighborhood',
                  onTap: widget.onReportIssue,
                ),
                if (user?.isAdmin == true &&
                    widget.onOpenAdminDashboard != null) ...[
                  Divider(height: 1, color: colorScheme.outlineVariant),
                  _ActionTile(
                    icon: Icons.admin_panel_settings_rounded,
                    title: 'Admin Dashboard',
                    subtitle: 'Manage users, statistics, and moderation',
                    onTap: widget.onOpenAdminDashboard!,
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 18),
          Text(
            'Preferences',
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 10),
          Material(
            color: colorScheme.surface,
            clipBehavior: Clip.antiAlias,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
              side: BorderSide(color: colorScheme.outlineVariant),
            ),
            child: Column(
              children: [
                SwitchListTile(
                  secondary: const _IconBox(
                    icon: Icons.notifications_active_outlined,
                  ),
                  title: const Text(
                    'Push Notifications',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: const Text('Get updates from local civic teams'),
                  value: _notificationsEnabled,
                  onChanged: (value) =>
                      setState(() => _notificationsEnabled = value),
                ),
                Divider(height: 1, color: colorScheme.outlineVariant),
                SwitchListTile(
                  secondary: const _IconBox(icon: Icons.track_changes_rounded),
                  title: const Text(
                    'Status Change Alerts',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: const Text('Notify when supported issues resolve'),
                  value: _statusAlertsEnabled,
                  onChanged: (value) =>
                      setState(() => _statusAlertsEnabled = value),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.softBlue,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppTheme.blueTint),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.info_outline_rounded,
                  color: AppTheme.primaryBlue,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    '${AppConstants.appName} v${AppConstants.appVersion} — '
                    '${AppConstants.appTagline}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: AppTheme.deepBlue,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: () => _confirmLogout(context),
            style: OutlinedButton.styleFrom(
              foregroundColor: const Color(0xFFB91C1C),
              side: const BorderSide(color: Color(0xFFFECACA)),
              backgroundColor: const Color(0xFFFEF2F2),
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            icon: const Icon(Icons.logout_rounded),
            label: const Text(
              'Log Out',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileStat extends StatelessWidget {
  const _ProfileStat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: const Color(0x22FFFFFF),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0x2BFFFFFF)),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: const TextStyle(
                color: AppTheme.white,
                fontSize: 20,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 2),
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

class _ActionTile extends StatelessWidget {
  const _ActionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: _IconBox(icon: icon),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text(subtitle),
      trailing: const Icon(
        Icons.chevron_right_rounded,
        color: AppTheme.mutedGrey,
      ),
      onTap: onTap,
    );
  }
}

class _IconBox extends StatelessWidget {
  const _IconBox({required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: AppTheme.softBlue,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.blueTint),
      ),
      child: Icon(icon, size: 20, color: AppTheme.primaryBlue),
    );
  }
}
