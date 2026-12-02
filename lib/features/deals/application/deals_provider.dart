import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/data/demo_seeds.dart';
import '../domain/deal.dart';

/// Deals + offer-chain store (wireframes S19–S20).
/// Mirrors the server rules from spec §5 (`offer_flow`, `commission_calc`)
/// in demo form: accepting an offer sets the agreed price and advances the
/// stage; closing requires a final price.
class DealsController extends Notifier<List<Deal>> {
  @override
  List<Deal> build() => seedDeals();

  void add(Deal deal) => state = [deal, ...state];

  Deal? byId(String id) {
    for (final d in state) {
      if (d.id == id) return d;
    }
    return null;
  }

  int countInStage(DealStage stage) =>
      state.where((d) => d.stage == stage).length;

  double pipelineValue() => state
      .where((d) => d.stage != DealStage.closed && d.stage != DealStage.cancelled)
      .fold<double>(0, (sum, d) => sum + (d.agreedPrice ?? 0));

  void setStage(String id, DealStage stage) {
    final deal = byId(id);
    if (deal == null || deal.stage == stage) return;
    deal.stage = stage;
    deal.events.insert(0, DealEvent(text: 'Stage → ${stage.label}', at: DateTime.now()));
    state = List.of(state);
  }

  void addOffer(
    String id, {
    required num amount,
    required bool fromAgent,
    required String fromName,
    DateTime? expiresAt,
  }) {
    final deal = byId(id);
    if (deal == null) return;
    deal.offers.add(
      Offer(
        id: '${id}o${deal.offers.length + 1}',
        fromName: fromName,
        fromAgent: fromAgent,
        amount: amount,
        at: DateTime.now(),
        depth: deal.offers.length,
        expiresAt: expiresAt,
      ),
    );
    deal.events
        .insert(0, DealEvent(text: 'Offer $amount from $fromName', at: DateTime.now()));
    state = List.of(state);
  }

  void acceptOffer(String dealId, String offerId) {
    final deal = byId(dealId);
    if (deal == null) return;
    for (final o in deal.offers) {
      if (o.id == offerId) {
        o.status = OfferStatus.accepted;
        deal.agreedPrice = o.amount;
      } else if (o.status == OfferStatus.pending) {
        o.status = OfferStatus.countered;
      }
    }
    final idx = DealStage.values.indexOf(deal.stage);
    if (idx < DealStage.values.indexOf(DealStage.negotiation)) {
      deal.stage = DealStage.negotiation;
    }
    deal.events.insert(
      0,
      DealEvent(text: 'Offer accepted at ${o(deal, offerId)}', at: DateTime.now()),
    );
    state = List.of(state);
  }

  void rejectOffer(String dealId, String offerId) {
    final deal = byId(dealId);
    if (deal == null) return;
    for (final o in deal.offers) {
      if (o.id == offerId) o.status = OfferStatus.rejected;
    }
    deal.events.insert(0, DealEvent(text: 'Offer rejected', at: DateTime.now()));
    state = List.of(state);
  }

  void togglePaid(String id) {
    final deal = byId(id);
    if (deal == null) return;
    deal.commissionPaid = !deal.commissionPaid;
    deal.events.insert(
      0,
      DealEvent(
        text: deal.commissionPaid ? 'Commission marked paid' : 'Payment un-marked',
        at: DateTime.now(),
      ),
    );
    state = List.of(state);
  }

  String o(Deal deal, String offerId) {
    for (final offer in deal.offers) {
      if (offer.id == offerId) return 'Rs ${offer.amount}';
    }
    return '';
  }
}

final dealsProvider =
    NotifierProvider<DealsController, List<Deal>>(DealsController.new);
