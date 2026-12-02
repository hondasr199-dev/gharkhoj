import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/tokens.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/time_ago.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/empty_state.dart';
import '../application/deals_provider.dart';
import '../domain/deal.dart';

/// Wireframes S20 — Deal detail: stage rail, offer chain with accept /
/// counter / reject, and the commission box (fee + 18% GST, spec §7 India).
class DealDetailScreen extends ConsumerStatefulWidget {
  const DealDetailScreen({required this.dealId, super.key});

  final String dealId;

  @override
  ConsumerState<DealDetailScreen> createState() => _DealDetailScreenState();
}

class _DealDetailScreenState extends ConsumerState<DealDetailScreen> {
  void _snack(String message) => ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          duration: const Duration(seconds: 2),
        ),
      );

  Future<void> _counterOffer(Deal d) async {
    final base = d.agreedPrice ??
        (d.offers.isEmpty ? 0 : d.offers.last.amount);
    final controller = TextEditingController(
      text: base == 0 ? '' : base.round().toString(),
    );
    final input = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Counter-offer'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'Amount (Rs)',
            helperText: 'Sent from the agent side',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(controller.text.trim()),
            child: const Text('Send'),
          ),
        ],
      ),
    );
    final amount = num.tryParse(input ?? '');
    if (amount != null && amount > 0) {
      ref.read(dealsProvider.notifier).addOffer(
            d.id,
            amount: amount,
            fromAgent: true,
            fromName: 'Kunal Mehta (agent)',
          );
      _snack('Counter-offer ${Formatters.inrShort(amount)} sent');
    }
  }

  @override
  Widget build(BuildContext context) {
    Deal? deal;
    for (final d in ref.watch(dealsProvider)) {
      if (d.id == widget.dealId) deal = d;
    }

    if (deal == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.work_off_outlined,
          title: 'Deal not found',
          body: 'Demo data resets on restart.',
        ),
      );
    }

    final d = deal;
    final controller = ref.read(dealsProvider.notifier);
    final stageIdx = DealStage.values.indexOf(d.stage);
    final basePrice = d.agreedPrice ??
        (d.offers.isEmpty ? null : d.offers.last.amount);
    final commission = basePrice == null
        ? null
        : basePrice * d.commissionRatePct / 100;
    final gst = commission == null ? null : commission * 0.18;

    return Scaffold(
      appBar: AppBar(
        title: Text('Deal · ${d.buyerName}'),
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 32),
        children: [
          // Stage rail
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  d.propertyTitle,
                  style: const TextStyle(
                    fontSize: AppText.subtitle,
                    fontWeight: FontWeight.w600,
                    color: AppColors.text,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Buyer ${d.buyerName} · Seller ${d.sellerName} · '
                  'Agent ${d.agentName}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textMuted,
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 36,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: DealStage.values.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 6),
                    itemBuilder: (context, i) {
                      final s = DealStage.values[i];
                      final selected = i == stageIdx;
                      final done = i < stageIdx &&
                          d.stage != DealStage.cancelled;
                      return GestureDetector(
                        onTap: () => controller.setStage(d.id, s),
                        child: Container(
                          alignment: Alignment.center,
                          padding:
                              const EdgeInsets.symmetric(horizontal: 10),
                          decoration: BoxDecoration(
                            color: selected
                                ? AppColors.primary
                                : done
                                    ? AppColors.activeBg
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
                                  : done
                                      ? AppColors.active
                                      : AppColors.textMuted,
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

          // Commission box (spec §7: GST 18% shown separately)
          _commissionBox(d, basePrice, commission, gst),

          // Offers
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
            child: Row(
              children: [
                const Text(
                  'OFFER CHAIN',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textMuted,
                    letterSpacing: 0.6,
                  ),
                ),
                const Spacer(),
                if (d.stage != DealStage.closed &&
                    d.stage != DealStage.cancelled)
                  GestureDetector(
                    onTap: () => _counterOffer(d),
                    child: const Text(
                      '+ Counter',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primary2,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          if (d.offers.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                'No offers yet — use + Counter to open with one.',
                style:
                    TextStyle(fontSize: 13, color: AppColors.textMuted),
              ),
            )
          else
            for (final o in d.offers) _offerRow(d, o),

          // Close deal
          if (d.stage == DealStage.agreement ||
              d.stage == DealStage.negotiation)
            Padding(
              padding: const EdgeInsets.all(16),
              child: AppButton.primary(
                label: d.agreedPrice == null
                    ? 'Close deal (set a price first)'
                    : 'Close deal · ${Formatters.inrShort(d.agreedPrice!)}',
                onPressed: d.agreedPrice == null
                    ? null
                    : () {
                        controller.setStage(d.id, DealStage.closed);
                        _snack('Deal closed 🎉 — mark commission paid below');
                      },
              ),
            ),

          // Activity
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Text(
              'ACTIVITY',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: AppColors.textMuted,
                letterSpacing: 0.6,
              ),
            ),
          ),
          if (d.events.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                'No activity yet.',
                style:
                    TextStyle(fontSize: 13, color: AppColors.textMuted),
              ),
            )
          else
            for (final e in d.events)
              Padding(
                padding:
                    const EdgeInsets.fromLTRB(16, 0, 16, 10),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(top: 5),
                      child: Icon(Icons.circle,
                          size: 7, color: AppColors.primary2),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        e.text,
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.text,
                        ),
                      ),
                    ),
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

  Widget _commissionBox(
    Deal d,
    num? basePrice,
    num? commission,
    num? gst,
  ) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                'Commission (India)',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.text,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.chipBg,
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                ),
                child: Text(
                  '${d.commissionRatePct}% · uncapped',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textMuted,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          _moneyRow('Deal value', basePrice == null ? '—' : Formatters.inr(basePrice)),
          _moneyRow(
            'Brokerage @ ${d.commissionRatePct}%',
            commission == null ? '—' : Formatters.inr(commission),
          ),
          _moneyRow(
            'GST @ 18% (on brokerage)',
            gst == null ? '—' : Formatters.inr(gst.round()),
          ),
          const Divider(height: 16, thickness: 1, color: AppColors.border),
          _moneyRow(
            'Total payable',
            commission == null || gst == null
                ? '—'
                : Formatters.inr((commission + gst).round()),
            bold: true,
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Icon(
                d.commissionPaid
                    ? Icons.verified
                    : Icons.radio_button_unchecked,
                size: 18,
                color: d.commissionPaid
                    ? AppColors.active
                    : AppColors.textMuted,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  d.commissionPaid
                      ? 'Commission marked paid'
                      : 'Commission pending',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: d.commissionPaid
                        ? AppColors.active
                        : AppColors.textMuted,
                  ),
                ),
              ),
              if (d.stage == DealStage.closed)
                FilledButton.tonal(
                  onPressed: () {
                    ref.read(dealsProvider.notifier).togglePaid(d.id);
                    _snack(d.commissionPaid
                        ? 'Payment un-marked'
                        : 'Commission marked paid');
                  },
                  style: FilledButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                  ),
                  child: Text(d.commissionPaid ? 'Undo' : 'Mark paid'),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _moneyRow(String label, String value, {bool bold = false}) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  color: AppColors.textMuted,
                  fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
                ),
              ),
            ),
            Text(
              value,
              style: TextStyle(
                fontSize: bold ? 15 : 13,
                fontWeight: bold ? FontWeight.w700 : FontWeight.w600,
                color: AppColors.text,
              ),
            ),
          ],
        ),
      );

  Widget _offerRow(Deal d, Offer o) {
    final pending = o.status == OfferStatus.pending;
    final (fg, bg, label) = switch (o.status) {
      OfferStatus.pending => (AppColors.underOffer, AppColors.warnBg, 'Pending'),
      OfferStatus.accepted => (AppColors.active, AppColors.activeBg, 'Accepted'),
      OfferStatus.rejected => (AppColors.sold, AppColors.dangerBg, 'Rejected'),
      OfferStatus.countered => (AppColors.textMuted, AppColors.neutralBg, 'Countered'),
      OfferStatus.withdrawn => (AppColors.textMuted, AppColors.neutralBg, 'Withdrawn'),
      OfferStatus.expired => (AppColors.textMuted, AppColors.neutralBg, 'Expired'),
    };

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      padding: EdgeInsets.only(
        left: 12.0 + o.depth * 14, // visual chain indentation
        top: 10,
        right: 12,
        bottom: 10,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(
          color: o.status == OfferStatus.accepted
              ? AppColors.active
              : AppColors.border,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                o.fromAgent ? Icons.work_outline : Icons.person_outline,
                size: 14,
                color: AppColors.textMuted,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  o.fromName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textMuted,
                  ),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: bg,
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                ),
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: fg,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Text(
                Formatters.inr(o.amount),
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.text,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '(${Formatters.inrShort(o.amount)}) · ${timeAgo(o.at)} ago',
                style: const TextStyle(
                  fontSize: 11,
                  color: AppColors.textMuted,
                ),
              ),
            ],
          ),
          if (o.expiresAt != null) ...[
            const SizedBox(height: 2),
            Text(
              'Expires ${o.expiresAt!.day}/${o.expiresAt!.month}',
              style: const TextStyle(
                fontSize: 11,
                color: AppColors.sold,
              ),
            ),
          ],
          if (pending) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      ref
                          .read(dealsProvider.notifier)
                          .rejectOffer(d.id, o.id);
                      _snack('Offer rejected');
                    },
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
                  child: OutlinedButton(
                    onPressed: () => _counterOffer(d),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.primary2,
                      side: const BorderSide(color: AppColors.border),
                      visualDensity: VisualDensity.compact,
                    ),
                    child: const Text('Counter'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: FilledButton(
                    onPressed: () {
                      ref
                          .read(dealsProvider.notifier)
                          .acceptOffer(d.id, o.id);
                      _snack(
                          'Offer accepted — deal moved to Negotiation, price set');
                    },
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.active,
                      visualDensity: VisualDensity.compact,
                    ),
                    child: const Text('Accept'),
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
