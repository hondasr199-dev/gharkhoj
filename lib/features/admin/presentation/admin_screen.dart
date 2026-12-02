import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/tokens.dart';
import '../../../core/utils/time_ago.dart';
import '../../../core/widgets/empty_state.dart';
import '../application/moderation_provider.dart';
import '../domain/moderation.dart';

/// Wireframes S26 — Admin console (demo). Listing queue, agent
/// verifications, reports, users, and an in-memory audit trail.
class AdminScreen extends ConsumerWidget {
  const AdminScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(moderationProvider);

    return DefaultTabController(
      length: 5,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Admin console'),
          bottom: TabBar(
            isScrollable: true,
            labelColor: AppColors.primary,
            unselectedLabelColor: AppColors.textMuted,
            indicatorColor: AppColors.primary,
            tabAlignment: TabAlignment.start,
            tabs: [
              Tab(text: 'Listings · ${data.pendingListings.where((p) => p.status == QueueStatus.pending).length}'),
              Tab(text: 'Agents · ${data.verifications.where((v) => v.status == QueueStatus.pending).length}'),
              Tab(text: 'Reports · ${data.reports.where((r) => r.status == 'open').length}'),
              const Tab(text: 'Users'),
              const Tab(text: 'Audit'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            _ListingsTab(),
            _VerificationsTab(),
            _ReportsTab(),
            _UsersTab(),
            _AuditTab(),
          ],
        ),
      ),
    );
  }
}

class _ListingsTab extends ConsumerWidget {
  const _ListingsTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(moderationProvider);
    final controller = ref.read(moderationProvider.notifier);

    if (data.pendingListings.isEmpty) {
      return const EmptyState(
        icon: Icons.inbox,
        title: 'Queue is clear',
        body: 'New listings from owners land here for review.',
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(AppSpacing.md),
      itemCount: data.pendingListings.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (context, i) {
        final p = data.pendingListings[i];
        final pending = p.status == QueueStatus.pending;
        return Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      p.title,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.text,
                      ),
                    ),
                  ),
                  _queueChip(p.status),
                ],
              ),
              const SizedBox(height: 2),
              Text(
                '${p.ownerName} · ${p.priceLabel} · ${timeAgo(p.submittedAt)} ago',
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textMuted,
                ),
              ),
              if (p.flags.isNotEmpty) ...[
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final f in p.flags)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: AppColors.warnBg,
                          borderRadius:
                              BorderRadius.circular(AppRadius.pill),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.warning_amber_rounded,
                                size: 12, color: AppColors.underOffer),
                            const SizedBox(width: 4),
                            Text(
                              f,
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: AppColors.underOffer,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ],
              if (pending) ...[
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => _reject(context, controller, p.id),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.sold,
                          side: const BorderSide(color: AppColors.border),
                          visualDensity: VisualDensity.compact,
                        ),
                        child: const Text('Reject'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: FilledButton(
                        onPressed: () => controller.approveListing(p.id),
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.active,
                          visualDensity: VisualDensity.compact,
                        ),
                        child: const Text('Approve'),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Future<void> _reject(
    BuildContext context,
    ModerationController controller,
    String id,
  ) async {
    final reasonController = TextEditingController();
    final reason = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Reject listing'),
        content: TextField(
          controller: reasonController,
          decoration: const InputDecoration(
            hintText: 'Reason (sent to owner)',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () =>
                Navigator.of(ctx).pop(reasonController.text.trim()),
            child: const Text('Reject'),
          ),
        ],
      ),
    );
    if (reason != null && reason.isNotEmpty) {
      controller.rejectListing(id, reason);
    }
  }

  Widget _queueChip(QueueStatus s) {
    final (label, fg, bg) = switch (s) {
      QueueStatus.pending => ('Pending', AppColors.underOffer, AppColors.warnBg),
      QueueStatus.approved => ('Approved', AppColors.active, AppColors.activeBg),
      QueueStatus.rejected => ('Rejected', AppColors.sold, AppColors.dangerBg),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: fg,
        ),
      ),
    );
  }
}

class _VerificationsTab extends ConsumerWidget {
  const _VerificationsTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(moderationProvider);
    final controller = ref.read(moderationProvider.notifier);

    return ListView.separated(
      padding: const EdgeInsets.all(AppSpacing.md),
      itemCount: data.verifications.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (context, i) {
        final v = data.verifications[i];
        final pending = v.status == QueueStatus.pending;
        return Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const CircleAvatar(
                    radius: 16,
                    backgroundColor: AppColors.chipBg,
                    child: Icon(Icons.badge_outlined,
                        size: 18, color: AppColors.textMuted),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          v.agentName,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: AppColors.text,
                          ),
                        ),
                        Text(
                          'RERA ${v.reraNo} · ${v.docName}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    timeAgo(v.submittedAt),
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
              if (pending) ...[
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => controller
                            .rejectVerification(v.id, 'document unreadable'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.sold,
                          side: const BorderSide(color: AppColors.border),
                          visualDensity: VisualDensity.compact,
                        ),
                        child: const Text('Reject'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: FilledButton(
                        onPressed: () => controller.approveVerification(v.id),
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.active,
                          visualDensity: VisualDensity.compact,
                        ),
                        child: const Text('Approve · grant verified badge'),
                      ),
                    ),
                  ],
                ),
              ] else
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    v.status == QueueStatus.approved
                        ? 'Approved — verified badge granted'
                        : 'Rejected',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: v.status == QueueStatus.approved
                          ? AppColors.active
                          : AppColors.sold,
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _ReportsTab extends ConsumerWidget {
  const _ReportsTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(moderationProvider);
    final controller = ref.read(moderationProvider.notifier);

    if (data.reports.isEmpty) {
      return const EmptyState(
        icon: Icons.flag_outlined,
        title: 'No reports',
        body: 'User reports (S27) arrive here.',
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(AppSpacing.md),
      itemCount: data.reports.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (context, i) {
        final r = data.reports[i];
        final open = r.status == 'open';
        return Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                r.targetLabel,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.text,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '"${r.reason}" · by ${r.reporter}',
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textMuted,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: open
                          ? AppColors.dangerBg
                          : AppColors.neutralBg,
                      borderRadius:
                          BorderRadius.circular(AppRadius.pill),
                    ),
                    child: Text(
                      r.status,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: open
                            ? AppColors.sold
                            : AppColors.textMuted,
                      ),
                    ),
                  ),
                  const Spacer(),
                  if (open) ...[
                    TextButton(
                      onPressed: () =>
                          controller.resolveReport(r.id, 'dismissed'),
                      child: const Text('Dismiss'),
                    ),
                    const SizedBox(width: 4),
                    FilledButton.tonal(
                      onPressed: () => controller
                          .resolveReport(r.id, 'hidden'),
                      style: FilledButton.styleFrom(
                        visualDensity: VisualDensity.compact,
                      ),
                      child: const Text('Hide target'),
                    ),
                  ],
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _UsersTab extends ConsumerWidget {
  const _UsersTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(moderationProvider);
    final controller = ref.read(moderationProvider.notifier);

    return ListView.separated(
      padding: const EdgeInsets.all(AppSpacing.md),
      itemCount: data.users.length,
      separatorBuilder: (_, __) =>
          const Divider(height: 1, thickness: 1, color: AppColors.border),
      itemBuilder: (context, i) {
        final u = data.users[i];
        return SwitchListTile.adaptive(
          value: u.active,
          onChanged: (_) => controller.toggleUserActive(u.id),
          contentPadding: EdgeInsets.zero,
          title: Text(
            u.name,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.text,
            ),
          ),
          subtitle: Text(
            '${u.phone} · ${u.roleLabel}',
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textMuted,
            ),
          ),
        );
      },
    );
  }
}

class _AuditTab extends ConsumerWidget {
  const _AuditTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final audit = ref.watch(moderationProvider).audit;

    if (audit.isEmpty) {
      return const EmptyState(
        icon: Icons.history,
        title: 'No admin actions yet',
        body: 'Approvals, rejections and suspensions are recorded here '
            '(in-memory demo — real audit_log table lands with the backend).',
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(AppSpacing.md),
      itemCount: audit.length,
      separatorBuilder: (_, __) =>
          const Divider(height: 1, thickness: 1, color: AppColors.border),
      itemBuilder: (context, i) {
        final e = audit[i];
        return ListTile(
          dense: true,
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.gavel_outlined,
              size: 18, color: AppColors.textMuted),
          title: Text(
            e.text,
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.text,
            ),
          ),
          trailing: Text(
            timeAgo(e.at),
            style: const TextStyle(
              fontSize: 11,
              color: AppColors.textMuted,
            ),
          ),
        );
      },
    );
  }
}
