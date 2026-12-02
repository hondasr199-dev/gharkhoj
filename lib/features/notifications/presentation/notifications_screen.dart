import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/tokens.dart';
import '../../../core/utils/time_ago.dart';
import '../../../core/widgets/empty_state.dart';
import '../application/notifications_provider.dart';
import '../domain/app_notification.dart';

/// Wireframes S24 — Notifications inbox with channel filter chips.
class NotificationsScreen extends ConsumerStatefulWidget {
  const NotificationsScreen({super.key});

  @override
  ConsumerState<NotificationsScreen> createState() =>
      _NotificationsScreenState();
}

class _NotificationsScreenState extends ConsumerState<NotificationsScreen> {
  NotificationType? _filter;

  IconData _icon(NotificationType t) => switch (t) {
        NotificationType.lead => Icons.person_outline,
        NotificationType.message => Icons.chat_bubble_outline,
        NotificationType.viewing => Icons.event,
        NotificationType.alert => Icons.notifications_none,
        NotificationType.deal => Icons.attach_money,
      };

  @override
  Widget build(BuildContext context) {
    final all = ref.watch(notificationsProvider);
    final controller = ref.read(notificationsProvider.notifier);
    final items = _filter == null
        ? all
        : all.where((n) => n.type == _filter).toList();

    // Group by day bucket, preserving order.
    final groups = <String, List<AppNotification>>{};
    for (final n in items) {
      groups.putIfAbsent(dayBucket(n.at), () => []).add(n);
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          TextButton(
            onPressed: controller.markAllRead,
            child: const Text(
              'Mark all read',
              style: TextStyle(fontSize: 13, color: AppColors.primary2),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          SizedBox(
            height: 48,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md, vertical: 6),
              children: [
                _chip('All', _filter == null, () => setState(() => _filter = null)),
                for (final t in NotificationType.values)
                  _chip(
                    t.channel,
                    _filter == t,
                    () => setState(() => _filter = t),
                  ),
              ],
            ),
          ),
          Expanded(
            child: items.isEmpty
                ? const EmptyState(
                    icon: Icons.notifications_none,
                    title: "You're all caught up",
                    body: 'New leads, messages and viewing updates land here.',
                  )
                : ListView(
                    padding: const EdgeInsets.only(bottom: 24),
                    children: [
                      for (final entry in groups.entries) ...[
                        Padding(
                          padding: const EdgeInsets.fromLTRB(
                              AppSpacing.md, 12, AppSpacing.md, 6),
                          child: Text(
                            entry.key,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textMuted,
                            ),
                          ),
                        ),
                        for (final n in entry.value) _row(context, n, controller),
                      ],
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  Widget _chip(String label, bool selected, VoidCallback onTap) =>
      GestureDetector(
        onTap: onTap,
        child: Container(
          alignment: Alignment.center,
          margin: const EdgeInsets.only(right: 8),
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: selected ? AppColors.primary : AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadius.pill),
            border: Border.all(
              color: selected ? AppColors.primary : AppColors.border,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: selected ? Colors.white : AppColors.text,
            ),
          ),
        ),
      );

  Widget _row(
    BuildContext context,
    AppNotification n,
    NotificationsController controller,
  ) {
    return GestureDetector(
      onTap: () {
        controller.markRead(n.id);
        final route = n.route;
        if (route != null) context.push(route);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md, vertical: 12),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: AppColors.border)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: n.read ? AppColors.neutralBg : AppColors.chipBg,
                shape: BoxShape.circle,
              ),
              child: Icon(_icon(n.type),
                  size: 18, color: AppColors.primary),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    n.title,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: n.read ? FontWeight.w500 : FontWeight.w600,
                      color: AppColors.text,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    n.body,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  timeAgo(n.at),
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textMuted,
                  ),
                ),
                if (!n.read) ...[
                  const SizedBox(height: 6),
                  Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: AppColors.accent,
                      shape: BoxShape.circle,
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
