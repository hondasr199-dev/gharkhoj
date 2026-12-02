/// Deals + offers domain (wireframes S19–S20, spec §4 `deals`/`offers`).
/// Demo models are mutable; controllers re-emit lists.

enum DealStage {
  lead,
  viewing,
  offer,
  negotiation,
  agreement,
  closed,
  cancelled,
}

extension DealStageLabel on DealStage {
  String get label => switch (this) {
        DealStage.lead => 'Lead',
        DealStage.viewing => 'Viewing',
        DealStage.offer => 'Offer',
        DealStage.negotiation => 'Negotiation',
        DealStage.agreement => 'Agreement',
        DealStage.closed => 'Closed',
        DealStage.cancelled => 'Cancelled',
      };
}

enum OfferStatus { pending, countered, accepted, rejected, withdrawn, expired }

class Offer {
  Offer({
    required this.id,
    required this.fromName,
    required this.fromAgent, // true = offered by agent side, false = buyer
    required this.amount,
    this.status = OfferStatus.pending,
    required this.at,
    this.depth = 0,
    this.expiresAt,
  });

  final String id;
  String fromName;
  bool fromAgent;
  num amount;
  OfferStatus status;
  DateTime at;
  int depth; // render indentation for the counter-offer chain
  DateTime? expiresAt;
}

class DealEvent {
  DealEvent({required this.text, required this.at});

  String text;
  DateTime at;
}

class Deal {
  Deal({
    required this.id,
    required this.propertyTitle,
    this.propertyId,
    required this.buyerName,
    required this.sellerName,
    required this.agentName,
    this.stage = DealStage.lead,
    this.agreedPrice,
    this.commissionRatePct = 1.0,
    this.commissionPaid = false,
    required this.openedAt,
    List<Offer>? offers,
    List<DealEvent>? events,
  })  : offers = offers ?? <Offer>[],
        events = events ?? <DealEvent>[];

  final String id;
  String propertyTitle;
  String? propertyId;
  String buyerName;
  String sellerName;
  String agentName;
  DealStage stage;
  num? agreedPrice;
  num commissionRatePct;
  bool commissionPaid;
  DateTime openedAt;
  List<Offer> offers;
  List<DealEvent> events;

  int get daysInStage => DateTime.now().difference(openedAt).inDays;
}
