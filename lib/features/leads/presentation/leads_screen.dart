import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/tokens.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/time_ago.dart';
import '../../../core/widgets/empty_state.dart';
import '../application/leads_provider.dart';
import '../domain/lead.dart';

/// Wireframes S17 — Leads list (agent). Filter chips + lead cards.
class LeadsScreen extends ConsumerStatefulWidget {
  const LeadsScreen({super.key});

  @override
  ConsumerState<LeadsScreen> createState() => _LeadsScreenState();
}

class _LeadsScreenState extends ConsumerState<LeadsScreen> {
  _LeadFilter _filter = _LeadFilter.all;

  @override
  Widget build(BuildContext context) {
    final leads = ref.watch(leadsProvider);
    final filtered = switch (_filter) {
      _LeadFilter.all => leads,
      _LeadFilter.newLeads =>
        leads.where((l) => l.status == LeadStatus.incoming).toList(),
      _LeadFilter.active => leads
          .where((l) =>
              l.status == LeadStatus.contacted ||
              l.status == LeadStatus.qualified ||
              l.status == LeadStatus.viewingSet ||
              l.status == LeadStatus.negotiating)
          .toList(),
      _LeadFilter.won => leads.where((l) => l.status == LeadStatus.won).toList(),
      _LeadFilter.lost =>
        leads.where((l) => l.status == LeadStatus.lost).toList(),
    };

    final counts = {
      _LeadFilter.all: leads.length,
      _LeadFilter.newLeads:
          leads.where((l) => l.status == LeadStatus.incoming).length,
      _LeadFilter.active: leads
          .where((l) =>
              l.status == LeadStatus.contacted ||
              l.status == LeadStatus.qualified ||
              l.status == LeadStatus.viewingSet ||
              l.status == LeadStatus.negotiating)
          .length,
      _LeadFilter.won: leads.where((l) => l.status == LeadStatus.won).length,
      _LeadFilter.lost:
          leads.where((l) => l.status == LeadStatus.lost).length,
    };

    return Scaffold(
      appBar: AppBar(
        title: const Text('Leads'),
      ),
      body: Column(
        children: [
          SizedBox(
            height: 52,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md, vertical: 8),
              children: [
                for (final f in _LeadFilter.values)
                  _chip(f, counts[f] ?? 0),
              ],
            ),
          ),
          Expanded(
            child: filtered.isEmpty
                ? EmptyState(
                    icon: Icons.person_search,
                    title: 'No ${_filter.wireframeLabel} leads',
                    body: 'New inquiries from listing pages appear here '
                        'instantly (demo loop).',
                    actionLabel: _filter == _LeadFilter.all ? null : 'Show all',
                    onAction: _filter == _LeadFilter.all
                        ? null
                        : () => setState(() => _filter = _LeadFilter.all),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(
                        AppSpacing.md, 4, AppSpacing.md, 24),
                    itemCount: filtered.length,
                    separatorBuilder: (_, __) =>
                        const SizedBox(height: 8),
                    itemBuilder: (context, i) =>
                        _leadCard(context, filtered[i]),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _chip(_LeadFilter f, int count) {
    final selected = _filter == f;
    return GestureDetector(
      onTap: () => setState(() => _filter = f),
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
          '${f.wireframeLabel} · $count',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: selected ? Colors.white : AppColors.text,
          ),
        ),
      ),
    );
  }

  Widget _leadCard(BuildContext context, Lead l) {
    final budgetLine = _budgetLine(l);
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.border),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.md),
          onTap: () => context.push('/agent/leads/${l.id}'),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 18,
                      backgroundColor: AppColors.primary,
                      child: Text(
                        l.clientName.isEmpty
                            ? '?'
                            : l.clientName[0].toUpperCase(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l.clientName,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: AppColors.text,
                            ),
                          ),
                          Text(
                            '${_sourceIcon(l.source)} ${l.source} · '
                            '${timeAgo(l.lastActivityAt)} ago',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    _statusChip(l.status),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  l.propertyTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.text,
                  ),
                ),
                if (budgetLine != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    budgetLine,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
                if (l.nextFollowUp != null) ...[
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(Icons.alarm,
                          size: 14, color: AppColors.primary2),
                      const SizedBox(width: 4),
                      Text(
                        'Follow-up ${_followUpLabel(l.nextFollowUp!)}',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primary2,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  String? _budgetLine(Lead l) {
    if (l.budgetMin == null && l.budgetMax == null) return null;
    final isRentScale = (l.budgetMax ?? l.budgetMin ?? 0) < 500000;
    String fmt(num v) => isRentScale
        ? '${Formatters.inr(v)}/mo'
        : Formatters.inrShort(v);
    if (l.budgetMin != null && l.budgetMax != null) {
      return 'Budget ${fmt(l.budgetMin!)} – ${fmt(l.budgetMax!)}';
    }
    final v = l.budgetMax ?? l.budgetMin!;
    return 'Budget up to ${fmt(v)}';
  }

  IconData _sourceIcon(String source) => switch (source) {
        'call' => Icons.call,
        'whatsapp' => Icons.chat,
        'referral' => Icons.group_add,
        _ => Icons.phone_android,
      };

  Widget _statusChip(LeadStatus s) {
    final (fg, bg) = switch (s) {
      LeadStatus.incoming => (AppColors.accent, AppColors.dangerBg),
      LeadStatus.won => (AppColors.active, AppColors.activeBg),
      LeadStatus.lost => (AppColors.sold, AppColors.dangerBg),
      _ => (AppColors.primary2, AppColors.chipBg),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Text(
        s.label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: fg,
        ),
      ),
    );
  }

  String _followUpLabel(DateTime at) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final that = DateTime(at.year, at.month, at.day);
    final diff = that.difference(today).inDays;
    final hm =
        '${at.hour.toString().padLeft(2, '0')}:${at.minute.toString().padLeft(2, '0')}';
    if (diff <= 0) return 'today $hm';
    if (diff == 1) return 'tomorrow $hm';
    return '${at.day}/${at.month} $hm';
  }
}

enum _LeadFilter {
  all,
  newLeads,
  active,
  won,
  lost;

  String get wireframeLabel => switch (this) {
        _LeadFilter.all => 'All',
        _LeadFilter.newLeads => 'New',
        _LeadFilter.active => 'Active',
        _LeadFilter.won => 'Won',
        _LeadFilter.lost => 'Lost',
      };
}
