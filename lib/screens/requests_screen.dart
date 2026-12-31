import 'package:material_ui/material_ui.dart';

import '../core/theme/app_theme.dart';
import '../models/civic_issue.dart';
import '../models/connection_request.dart';
import '../services/connection_service.dart';
import '../widgets/issue_card.dart';

class RequestsScreen extends StatefulWidget {
  const RequestsScreen({
    super.key,
    required this.issues,
    required this.onToggleUpvote,
    required this.onOpenDetail,
    required this.onReportIssue,
  });

  final List<CivicIssue> issues;
  final ValueChanged<String> onToggleUpvote;
  final ValueChanged<CivicIssue> onOpenDetail;
  final VoidCallback onReportIssue;

  @override
  State<RequestsScreen> createState() => _RequestsScreenState();
}

class _RequestsScreenState extends State<RequestsScreen> {
  IssueStatus? _statusFilter;

  List<CivicIssue> get _filteredRequests {
    if (_statusFilter == null) return widget.issues;
    return widget.issues
        .where((issue) => issue.status == _statusFilter)
        .toList();
  }

  int _countForStatus(IssueStatus status) =>
      widget.issues.where((issue) => issue.status == status).length;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final filtered = _filteredRequests;
    final connectionService = ConnectionScope.of(context);
    final incoming = connectionService.incomingRequests;
    final outgoing = connectionService.outgoingRequests;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        title: const Text(
          'Requests',
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 21),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: FilledButton.icon(
              onPressed: widget.onReportIssue,
              style: FilledButton.styleFrom(
                visualDensity: VisualDensity.compact,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
              ),
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text('New'),
            ),
          ),
        ],
      ),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
              child: Row(
                children: [
                  const Icon(
                    Icons.groups_rounded,
                    size: 18,
                    color: AppTheme.primaryBlue,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Participant Connections',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '${connectionService.pendingIncomingCount} pending',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: AppTheme.primaryBlue,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
            sliver: SliverList.separated(
              itemCount: incoming.length + outgoing.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final request = index < incoming.length
                    ? incoming[index]
                    : outgoing[index - incoming.length];
                return _ConnectionRequestCard(
                  request: request,
                  onAccept: () => connectionService.acceptRequest(request.id),
                  onReject: () => connectionService.rejectRequest(request.id),
                );
              },
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
              child: Text(
                'Civic Issue Reports',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 10),
              child: Row(
                children: [
                  _StatusSummaryCard(
                    label: 'Open',
                    count: _countForStatus(IssueStatus.open),
                    icon: Icons.radio_button_checked_rounded,
                    tint: const Color(0xFFF1F5F9),
                    accent: const Color(0xFF475569),
                  ),
                  const SizedBox(width: 10),
                  _StatusSummaryCard(
                    label: 'In Progress',
                    count: _countForStatus(IssueStatus.inProgress),
                    icon: Icons.timelapse_rounded,
                    tint: AppTheme.blueTint,
                    accent: AppTheme.primaryBlue,
                  ),
                  const SizedBox(width: 10),
                  _StatusSummaryCard(
                    label: 'Resolved',
                    count: _countForStatus(IssueStatus.resolved),
                    icon: Icons.check_circle_rounded,
                    tint: AppTheme.deepBlue,
                    accent: AppTheme.white,
                    dark: true,
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: SizedBox(
              height: 50,
              child: ListView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 6,
                ),
                scrollDirection: Axis.horizontal,
                children: [
                  ChoiceChip(
                    label: const Text('All'),
                    selected: _statusFilter == null,
                    showCheckmark: false,
                    onSelected: (_) => setState(() => _statusFilter = null),
                  ),
                  const SizedBox(width: 8),
                  for (final status in IssueStatus.values) ...[
                    ChoiceChip(
                      label: Text(status.label),
                      selected: _statusFilter == status,
                      showCheckmark: false,
                      onSelected: (_) =>
                          setState(() => _statusFilter = status),
                    ),
                    const SizedBox(width: 8),
                  ],
                ],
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
                        const Icon(
                          Icons.assignment_outlined,
                          size: 36,
                          color: AppTheme.primaryBlue,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'No requests with this status',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Submit a new civic request to start tracking progress.',
                          style: theme.textTheme.bodySmall?.copyWith(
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
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 100),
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

class _ConnectionRequestCard extends StatelessWidget {
  const _ConnectionRequestCard({
    required this.request,
    required this.onAccept,
    required this.onReject,
  });

  final ConnectionRequest request;
  final VoidCallback onAccept;
  final VoidCallback onReject;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isPendingIncoming =
        request.direction == ConnectionDirection.incoming &&
        request.status == ConnectionStatus.pending;

    final (badgeBg, badgeFg) = switch (request.status) {
      ConnectionStatus.pending => (AppTheme.softBlue, AppTheme.primaryBlue),
      ConnectionStatus.accepted => (AppTheme.deepBlue, AppTheme.white),
      ConnectionStatus.rejected => (
        const Color(0xFFF1F5F9),
        const Color(0xFF475569),
      ),
    };

    return Container(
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
              CircleAvatar(
                radius: 18,
                backgroundColor: AppTheme.softBlue,
                child: Icon(
                  request.direction == ConnectionDirection.incoming
                      ? Icons.call_received_rounded
                      : Icons.call_made_rounded,
                  size: 18,
                  color: AppTheme.primaryBlue,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      request.participantName,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      '${request.direction.label} • ${request.opportunityTitle}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 9,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: badgeBg,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  request.status.label,
                  style: TextStyle(
                    color: badgeFg,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            request.message,
            style: theme.textTheme.bodySmall?.copyWith(
              color: colorScheme.onSurfaceVariant,
              height: 1.35,
            ),
          ),
          if (isPendingIncoming) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: onReject,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFF475569),
                      side: BorderSide(color: colorScheme.outlineVariant),
                      visualDensity: VisualDensity.compact,
                    ),
                    icon: const Icon(Icons.close_rounded, size: 16),
                    label: const Text('Reject'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: onAccept,
                    style: FilledButton.styleFrom(
                      visualDensity: VisualDensity.compact,
                    ),
                    icon: const Icon(Icons.check_rounded, size: 16),
                    label: const Text('Accept'),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _StatusSummaryCard extends StatelessWidget {
  const _StatusSummaryCard({
    required this.label,
    required this.count,
    required this.icon,
    required this.tint,
    required this.accent,
    this.dark = false,
  });

  final String label;
  final int count;
  final IconData icon;
  final Color tint;
  final Color accent;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: dark ? tint : colorScheme.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: dark ? tint : colorScheme.outlineVariant,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: dark ? const Color(0x26FFFFFF) : tint,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, size: 16, color: accent),
            ),
            const SizedBox(height: 10),
            Text(
              '$count',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: dark ? AppTheme.white : colorScheme.onSurface,
              ),
            ),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: dark
                    ? const Color(0xFFDBEAFE)
                    : colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
