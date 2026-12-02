import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/tokens.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/time_ago.dart';
import '../../deals/application/deals_provider.dart';
import '../../deals/domain/deal.dart';
import '../../leads/application/leads_provider.dart';
import '../../leads/domain/lead.dart';
import '../../viewings/application/viewings_provider.dart';

/// Wireframes S17 — Agent dashboard ("Today").
///
/// Demo loop hub: today's viewings (bookings from S12 land here), KPI row,
/// hot leads and deals waiting on an offer decision.
class TodayScreen extends ConsumerWidget {
  const TodayScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final leads = ref.watch(leadsProvider);
    final viewings = ref.watch(viewingsProvider);
    final deals = ref.watch(dealsProvider);

    final now = DateTime.now();
    final todayViewings =
        viewings.where((v) => _sameDay(v.scheduledAt, now)).toList()
          ..sort((a, b) => a.scheduledAt.compareTo(b.scheduledAt));
    final newLeads =
        leads.where((l) => l.status == LeadStatus.incoming).toList();
    final hotLeads = leads
        .where((l) =>
            l.status == LeadStatus.contacted ||
            l.status == LeadStatus.qualified ||
            l.status == LeadStatus.negotiating)
        .toList()
      ..sort((a, b) => b.lastActivityAt.compareTo(a.lastActivityAt));
    final dealsWaiting = deals.where((d) =>
        d.offers.any((o) => o.status == OfferStatus.pending)).toList();

    final pipeline = ref.read(dealsProvider.notifier).pipelineValue();

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.only(bottom: 32),
          children: [
            _header(context, now),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // KPI row
                  Row(
                    children: [
                      _kpi(context, 'New leads', '${newLeads.length}',
                          Icons.person_add_alt, AppColors.accent),
                      const SizedBox(width: 10),
                      _kpi(context, 'Viewings today', '${todayViewings.length}',
                          Icons.event, AppColors.primary2),
                      const SizedBox(width: 10),
                      _kpi(context, 'Pipeline', Formatters.inrShort(pipeline),
                          Icons.attach_money, AppColors.primary),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  // Today's viewings
                  _sectionHeader(context, "Today's viewings",
                      actionLabel: 'Calendar',
                      onViewAll: () => context.push('/agent/calendar')),
                  if (todayViewings.isEmpty)
                    const _MiniEmpty(
                        text: 'No viewings today — bookings from listing '
                            'pages land here instantly.'),
                  for (final v in todayViewings)
                    _viewingCard(context, ref, v),

                  const SizedBox(height: AppSpacing.lg),
                  _sectionHeader(context, 'Hot leads',
                      actionLabel: 'See all',
                      onViewAll: () => context.go('/search')),
                  if (hotLeads.isEmpty)
                    const _MiniEmpty(text: 'No active leads yet.'),
                  for (final l in hotLeads.take(3)) _leadCard(context, l),

                  const SizedBox(height: AppSpacing.lg),
                  _sectionHeader(context, 'Waiting on your move', onViewAll: null),
                  if (dealsWaiting.isEmpty)
                    const _MiniEmpty(text: 'No pending offers — nice.'),
                  for (final d in dealsWaiting) _dealAlert(context, d),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  Widget _header(BuildContext context, DateTime now) {
    const weekdays = [
      '', 'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday',
      'Sunday'
    ];
    const months = [
      '', 'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep',
      'Oct', 'Nov', 'Dec'
    ];
    final hour = now.hour;
    final greeting = hour < 12
        ? 'Good morning'
        : hour < 17
            ? 'Good afternoon'
            : 'Good evening';
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 8, 0),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Agent workspace',
                  style: TextStyle(
                    fontSize: AppText.caption,
                    color: AppColors.textMuted,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  '$greeting, Kunal',
                  style: TextStyle(
                    fontSize: AppText.title,
                    fontWeight: FontWeight.w700,
                    color: AppColors.text,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  '${weekdays[now.weekday]} · ${now.day} ${months[now.month]}',
                  style: TextStyle(
                    fontSize: AppText.body,
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.notifications_none),
            onPressed: () => context.push('/notifications'),
          ),
        ],
      ),
    );
  }

  Widget _kpi(BuildContext context, String label, String value, IconData icon,
          Color tint) =>
      Expanded(
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, size: 18, color: tint),
              const SizedBox(height: 8),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.text,
                ),
              ),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 11,
                  color: AppColors.textMuted,
                ),
              ),
            ],
          ),
        ),
      );

  Widget _sectionHeader(BuildContext context, String title,
          {String actionLabel = 'See all', VoidCallback? onViewAll}) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Row(
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: AppText.subtitle,
                fontWeight: FontWeight.w600,
                color: AppColors.text,
              ),
            ),
            const Spacer(),
            if (onViewAll != null)
              GestureDetector(
                onTap: onViewAll,
                child: Text(
                  actionLabel,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary2,
                  ),
                ),
              ),
          ],
        ),
      );

  Widget _viewingCard(BuildContext context, WidgetRef ref, Viewing v) {
    final pending = v.status == ViewingStatus.requested;
    final t = v.scheduledAt;
    final timeLabel = '${t.hour.toString().padLeft(2, '0')}:'
        '${t.minute.toString().padLeft(2, '0')}';
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(
          color: pending ? AppColors.underOffer : AppColors.border,
        ),
      ),
      child: Row(
        children: [
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.chipBg,
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: Column(
              children: [
                Text(
                  timeLabel,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.text,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  v.clientName,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.text,
                  ),
                ),
                Text(
                  v.propertyTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textMuted,
                  ),
                ),
                if (v.note != null)
                  Text(
                    'Note: ${v.note}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.primary2,
                    ),
                  ),
              ],
            ),
          ),
          if (pending)
            FilledButton(
              onPressed: () =>
                  ref.read(viewingsProvider.notifier).setStatus(v.id,
                      ViewingStatus.confirmed),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.active,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                visualDensity: VisualDensity.compact,
              ),
              child: const Text('Confirm'),
            )
          else
            _statusPill(v.status),
        ],
      ),
    );
  }

  Widget _statusPill(ViewingStatus s) {
    final (label, fg, bg) = switch (s) {
      ViewingStatus.requested => ('Requested', AppColors.underOffer, AppColors.warnBg),
      ViewingStatus.confirmed => ('Confirmed', AppColors.active, AppColors.activeBg),
      ViewingStatus.rescheduled => ('Rescheduled', AppColors.primary2, AppColors.chipBg),
      ViewingStatus.completed => ('Completed', AppColors.textMuted, AppColors.neutralBg),
      ViewingStatus.cancelled => ('Cancelled', AppColors.sold, AppColors.dangerBg),
      ViewingStatus.noShow => ('No-show', AppColors.sold, AppColors.dangerBg),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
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

  Widget _leadCard(BuildContext context, Lead l) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.border),
      ),
      child: ListTile(
        dense: true,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
        leading: CircleAvatar(
          radius: 18,
          backgroundColor: AppColors.primary,
          child: Text(
            l.clientName.isEmpty ? '?' : l.clientName[0].toUpperCase(),
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
              fontSize: 13,
            ),
          ),
        ),
        title: Text(
          l.clientName,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.text,
          ),
        ),
        subtitle: Text(
          '${l.propertyTitle} · ${l.status.label} · ${timeAgo(l.lastActivityAt)}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
        ),
        trailing: const Icon(Icons.chevron_right,
            size: 20, color: AppColors.textMuted),
        onTap: () => context.push('/agent/leads/${l.id}'),
      ),
    );
  }

  Widget _dealAlert(BuildContext context, Deal d) {
    final pending =
        d.offers.where((o) => o.status == OfferStatus.pending).toList();
    final latest = pending.isEmpty ? null : pending.last;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.warnBg),
      ),
      child: ListTile(
        dense: true,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
        leading: const Icon(Icons.sell_outlined,
            color: AppColors.underOffer, size: 22),
        title: Text(
          d.propertyTitle,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.text,
          ),
        ),
        subtitle: Text(
          latest == null
              ? '${d.stage.label}'
              : 'Offer ${Formatters.inrShort(latest.amount)} from ${latest.fromName} — pending',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
        ),
        trailing: const Icon(Icons.chevron_right,
            size: 20, color: AppColors.textMuted),
        onTap: () => context.push('/agent/deals/${d.id}'),
      ),
    );
  }
}

class _MiniEmpty extends StatelessWidget {
  const _MiniEmpty({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.neutralBg,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 12,
          color: AppColors.textMuted,
          height: 1.4,
        ),
      ),
    );
  }
}
