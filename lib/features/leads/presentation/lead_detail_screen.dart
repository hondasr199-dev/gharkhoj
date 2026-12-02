import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/tokens.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/time_ago.dart';
import '../../../core/widgets/empty_state.dart';
import '../../deals/application/deals_provider.dart';
import '../../deals/domain/deal.dart';
import '../application/leads_provider.dart';
import '../domain/lead.dart';

/// Wireframes S18 — Lead detail: status pipeline, contact actions,
/// follow-up, note/message timeline and Convert-to-deal.
class LeadDetailScreen extends ConsumerStatefulWidget {
  const LeadDetailScreen({required this.leadId, super.key});

  final String leadId;

  @override
  ConsumerState<LeadDetailScreen> createState() => _LeadDetailScreenState();
}

class _LeadDetailScreenState extends ConsumerState<LeadDetailScreen> {
  final _note = TextEditingController();

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  void _snack(String message) => ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          duration: const Duration(seconds: 2),
        ),
      );

  static Lead? _findById(List<Lead> leads, String id) {
    for (final l in leads) {
      if (l.id == id) return l;
    }
    return null;
  }

  void _convertToDeal(Lead l) {
    final id = 'd${DateTime.now().millisecondsSinceEpoch}';
    ref.read(dealsProvider.notifier).add(
          Deal(
            id: id,
            propertyTitle: l.propertyTitle,
            propertyId: l.propertyId,
            buyerName: l.clientName,
            sellerName: 'Owner — TBD',
            agentName: 'Kunal Mehta',
            stage: DealStage.lead,
            openedAt: DateTime.now(),
          ),
        );
    ref.read(leadsProvider.notifier).addNote(
          l.id,
          'Converted to deal',
        );
    _snack('Deal created — opening deal detail');
    context.push('/agent/deals/$id');
  }

  @override
  Widget build(BuildContext context) {
    final lead = _findById(ref.watch(leadsProvider), widget.leadId);

    if (lead == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.person_off,
          title: 'Lead not found',
          body: 'Demo data resets on restart.',
        ),
      );
    }

    final l = lead;
    final timeline = l.timeline.reversed.toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(l.clientName),
        actions: [
          IconButton(
            icon: const Icon(Icons.call_outlined),
            onPressed: () => _snack('Call ${l.clientName} — telephony, sprint 6'),
          ),
          IconButton(
            icon: const Icon(Icons.chat_outlined),
            onPressed: () => _snack('WhatsApp deep-link — sprint 6 (wa.me)'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 96),
        children: [
          // Status pipeline
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'STATUS',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textMuted,
                    letterSpacing: 0.6,
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: 40,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: LeadStatus.values.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (context, i) {
                      final s = LeadStatus.values[i];
                      final selected = s == l.status;
                      final passed = LeadStatus.values.indexOf(s) <
                          LeadStatus.values.indexOf(l.status);
                      final (fg, bg) = switch (s) {
                        LeadStatus.won => (AppColors.active, AppColors.activeBg),
                        LeadStatus.lost => (AppColors.sold, AppColors.dangerBg),
                        _ => (AppColors.primary2, AppColors.chipBg),
                      };
                      return GestureDetector(
                        onTap: () =>
                            ref.read(leadsProvider.notifier).setStatus(l.id, s),
                        child: Container(
                          alignment: Alignment.center,
                          padding:
                              const EdgeInsets.symmetric(horizontal: 12),
                          decoration: BoxDecoration(
                            color: selected
                                ? AppColors.primary
                                : passed
                                    ? bg
                                    : AppColors.surface,
                            borderRadius:
                                BorderRadius.circular(AppRadius.pill),
                            border: Border.all(
                              color: selected
                                  ? AppColors.primary
                                  : AppColors.border,
                            ),
                          ),
                          child: Text(
                            s.label,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: selected
                                  ? Colors.white
                                  : fg,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),

          // Contact + budget card
          _card([
            _infoRow(Icons.person_outline, 'Client',
                '${l.clientName} · ${l.phone.isEmpty ? '—' : l.phone}'),
            _divider(),
            _infoRow(Icons.home_work_outlined, 'Property', l.propertyTitle,
                onTap: l.propertyId == null
                    ? null
                    : () => context.push('/property/${l.propertyId}')),
            if (l.budgetMin != null || l.budgetMax != null) ...[
              _divider(),
              _infoRow(
                Icons.currency_rupee,
                'Budget',
                _budgetText(l),
              ),
            ],
            _divider(),
            _infoRow(
              Icons.source_outlined,
              'Source',
              '${l.source} · created ${timeAgo(l.createdAt)} ago',
            ),
          ]),

          // Follow-up
          _card([
            Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  const Icon(Icons.alarm, size: 20, color: AppColors.primary2),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Follow-up',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.text,
                          ),
                        ),
                        Text(
                          l.nextFollowUp == null
                              ? 'Not scheduled'
                              : _followUpText(l.nextFollowUp!),
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (l.nextFollowUp != null)
                    TextButton(
                      onPressed: () => ref
                          .read(leadsProvider.notifier)
                          .setFollowUp(l.id, null),
                      child: const Text('Clear'),
                    )
                  else
                    FilledButton.tonal(
                      onPressed: () {
                        final now = DateTime.now();
                        final tomorrow = DateTime(
                            now.year, now.month, now.day + 1, 10, 0);
                        ref
                            .read(leadsProvider.notifier)
                            .setFollowUp(l.id, tomorrow);
                        _snack('Follow-up set — tomorrow 10:00 AM');
                      },
                      style: FilledButton.styleFrom(
                        visualDensity: VisualDensity.compact,
                      ),
                      child: const Text('Tomorrow 10 AM'),
                    ),
                ],
              ),
            ),
          ]),

          // Timeline
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 20, 16, 8),
            child: Text(
              'TIMELINE',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: AppColors.textMuted,
                letterSpacing: 0.6,
              ),
            ),
          ),
          if (timeline.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                'No activity yet — add the first note below.',
                style: TextStyle(fontSize: 13, color: AppColors.textMuted),
              ),
            )
          else
            for (final e in timeline) _timelineRow(e),

          const SizedBox(height: 12),
          // Add note
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _note,
                    decoration: const InputDecoration(
                      hintText: 'Add a call note…',
                      isDense: true,
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filled(
                  onPressed: () {
                    ref
                        .read(leadsProvider.notifier)
                        .addNote(l.id, _note.text);
                    _note.clear();
                    setState(() {});
                  },
                  icon: const Icon(Icons.north_east, size: 18),
                  style: IconButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: l.status != LeadStatus.won &&
              l.status != LeadStatus.lost
          ? FloatingActionButton.extended(
              onPressed: () => _convertToDeal(l),
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              icon: const Icon(Icons.handshake_outlined),
              label: const Text('Convert to deal'),
            )
          : null,
    );
  }

  String _budgetText(Lead l) {
    final isRentScale = (l.budgetMax ?? l.budgetMin ?? 0) < 500000;
    String fmt(num v) =>
        isRentScale ? '${Formatters.inr(v)}/mo' : Formatters.inrShort(v);
    if (l.budgetMin != null && l.budgetMax != null) {
      return '${fmt(l.budgetMin!)} – ${fmt(l.budgetMax!)}';
    }
    final v = l.budgetMax ?? l.budgetMin;
    return v == null ? '—' : 'up to ${fmt(v)}';
  }

  String _followUpText(DateTime at) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final diff = DateTime(at.year, at.month, at.day).difference(today).inDays;
    final hm =
        '${at.hour.toString().padLeft(2, '0')}:${at.minute.toString().padLeft(2, '0')}';
    if (diff <= 0) return 'Today $hm';
    if (diff == 1) return 'Tomorrow $hm';
    return '${at.day}/${at.month} $hm';
  }

  Widget _card(List<Widget> children) => Container(
        margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(children: children),
      );

  Widget _divider() => const Divider(
      height: 1, thickness: 1, indent: 12, endIndent: 12,
      color: AppColors.border);

  Widget _infoRow(IconData icon, String label, String value,
          {VoidCallback? onTap}) =>
      ListTile(
        dense: true,
        onTap: onTap,
        leading: Icon(icon, size: 20, color: AppColors.textMuted),
        title: Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            color: AppColors.textMuted,
          ),
        ),
        subtitle: Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: AppColors.text,
          ),
        ),
        trailing: onTap == null
            ? null
            : const Icon(Icons.chevron_right,
                size: 18, color: AppColors.textMuted),
      );

  Widget _timelineRow(TimelineEvent e) {
    final (icon, tint) = switch (e.kind) {
      TimelineKind.message => (Icons.chat_bubble_outline, AppColors.primary2),
      TimelineKind.viewing => (Icons.event, AppColors.primary),
      TimelineKind.note => (Icons.sticky_note_2_outlined, AppColors.textMuted),
      TimelineKind.status => (Icons.flag, AppColors.underOffer),
      TimelineKind.deal => (Icons.handshake_outlined, AppColors.active),
    };
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: AppColors.chipBg,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 14, color: tint),
              ),
              Container(
                width: 1.5,
                height: 26,
                color: AppColors.border,
              ),
            ],
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  e.text,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.text,
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  timeAgo(e.at),
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
