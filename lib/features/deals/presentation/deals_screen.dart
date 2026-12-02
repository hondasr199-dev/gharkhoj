import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/tokens.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/empty_state.dart';
import '../application/deals_provider.dart';
import '../domain/deal.dart';

/// Wireframes S19 — Deals pipeline (agent).
/// Stage chips with counts; cards sorted newest first.
class DealsScreen extends ConsumerStatefulWidget {
  const DealsScreen({super.key});

  @override
  ConsumerState<DealsScreen> createState() => _DealsScreenState();
}

class _DealsScreenState extends ConsumerState<DealsScreen> {
  DealStage? _stage; // null = all open deals

  @override
  Widget build(BuildContext context) {
    final deals = ref.watch(dealsProvider);
    final filtered = _stage == null
        ? deals
            .where((d) =>
                d.stage != DealStage.closed && d.stage != DealStage.cancelled)
            .toList()
        : deals.where((d) => d.stage == _stage).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Deals'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Text(
                'Pipeline ${Formatters.inrShort(ref.read(dealsProvider.notifier).pipelineValue())}',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary2,
                ),
              ),
            ),
          ),
        ],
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
                _chip(
                  label: 'Open',
                  count: deals
                      .where((d) =>
                          d.stage != DealStage.closed &&
                          d.stage != DealStage.cancelled)
                      .length,
                  selected: _stage == null,
                  onTap: () => setState(() => _stage = null),
                ),
                for (final s in DealStage.values)
                  _chip(
                    label: s.label,
                    count: deals.where((d) => d.stage == s).length,
                    selected: _stage == s,
                    onTap: () => setState(() => _stage = s),
                  ),
              ],
            ),
          ),
          Expanded(
            child: filtered.isEmpty
                ? EmptyState(
                    icon: Icons.work_outline,
                    title: 'No deals here',
                    body: 'Convert a lead from its detail page (S18) to open '
                        'a deal in this stage.',
                    actionLabel: 'Show open deals',
                    onAction: () => setState(() => _stage = null),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(
                        AppSpacing.md, 4, AppSpacing.md, 24),
                    itemCount: filtered.length,
                    separatorBuilder: (_, __) =>
                        const SizedBox(height: 8),
                    itemBuilder: (context, i) =>
                        _dealCard(context, filtered[i]),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _chip({
    required String label,
    required int count,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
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
          '$label · $count',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: selected ? Colors.white : AppColors.text,
          ),
        ),
      ),
    );
  }

  Widget _dealCard(BuildContext context, Deal d) {
    final pending =
        d.offers.where((o) => o.status == OfferStatus.pending).length;
    final price = d.agreedPrice ??
        (d.offers.isEmpty ? null : d.offers.last.amount);
    final (fg, bg) = switch (d.stage) {
      DealStage.closed => (AppColors.active, AppColors.activeBg),
      DealStage.cancelled => (AppColors.sold, AppColors.dangerBg),
      DealStage.agreement => (AppColors.primary2, AppColors.chipBg),
      _ => (AppColors.underOffer, AppColors.warnBg),
    };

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
          onTap: () => context.push('/agent/deals/${d.id}'),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        d.propertyTitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.text,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: bg,
                        borderRadius:
                            BorderRadius.circular(AppRadius.pill),
                      ),
                      child: Text(
                        d.stage.label,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: fg,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'Buyer: ${d.buyerName} · ${d.daysInStage}d in stage',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textMuted,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Icon(
                      price == null
                          ? Icons.sell_outlined
                          : Icons.currency_rupee,
                      size: 14,
                      color: AppColors.textMuted,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      price == null
                          ? 'No price yet'
                          : '${Formatters.inrShort(price)}${d.agreedPrice != null ? ' agreed' : ' latest offer'}',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.text,
                      ),
                    ),
                    const Spacer(),
                    if (pending > 0)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: AppColors.dangerBg,
                          borderRadius:
                              BorderRadius.circular(AppRadius.pill),
                        ),
                        child: Text(
                          '$pending pending offer${pending == 1 ? '' : 's'}',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: AppColors.sold,
                          ),
                        ),
                      ),
                    if (d.commissionPaid)
                      const Padding(
                        padding: EdgeInsets.only(left: 8),
                        child: Icon(Icons.verified,
                            size: 16, color: AppColors.active),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
