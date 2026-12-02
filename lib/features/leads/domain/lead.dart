/// Leads + viewings domain (wireframes S17–S18, S12).
///
/// Demo models are MUTABLE on purpose — controllers mutate and re-emit lists.
/// When freezed lands (spec §2), these become immutable with copyWith; field
/// names already match the `leads` / `viewings` columns in spec §4.

enum LeadStatus {
  incoming, // 'New'
  contacted,
  qualified,
  viewingSet,
  negotiating,
  won,
  lost,
}

extension LeadStatusLabel on LeadStatus {
  String get label => switch (this) {
        LeadStatus.incoming => 'New',
        LeadStatus.contacted => 'Contacted',
        LeadStatus.qualified => 'Qualified',
        LeadStatus.viewingSet => 'Viewing set',
        LeadStatus.negotiating => 'Negotiating',
        LeadStatus.won => 'Won',
        LeadStatus.lost => 'Lost',
      };
}

enum TimelineKind { message, viewing, note, status, deal }

class TimelineEvent {
  TimelineEvent({
    required this.kind,
    required this.text,
    required this.at,
  });

  final TimelineKind kind;
  String text;
  DateTime at;
}

class Lead {
  Lead({
    required this.id,
    required this.clientName,
    required this.propertyTitle,
    this.propertyId,
    this.budgetMin,
    this.budgetMax,
    this.source = 'in_app',
    this.status = LeadStatus.incoming,
    List<TimelineEvent>? timeline,
    this.nextFollowUp,
    required this.createdAt,
    required this.lastActivityAt,
    this.phone = '',
  }) : timeline = timeline ?? <TimelineEvent>[];

  final String id;
  String clientName;
  String propertyTitle;
  String? propertyId;
  num? budgetMin;
  num? budgetMax;
  String source; // in_app | call | whatsapp | referral
  LeadStatus status;
  List<TimelineEvent> timeline;
  DateTime? nextFollowUp;
  DateTime createdAt;
  DateTime lastActivityAt;
  String phone;
}

enum ViewingStatus {
  requested,
  confirmed,
  rescheduled,
  completed,
  cancelled,
  noShow,
}

class Viewing {
  Viewing({
    required this.id,
    required this.propertyTitle,
    this.propertyId,
    required this.clientName,
    required this.agentName,
    required this.scheduledAt,
    this.status = ViewingStatus.requested,
    this.note,
  });

  final String id;
  String propertyTitle;
  String? propertyId;
  String clientName;
  String agentName;
  DateTime scheduledAt;
  ViewingStatus status;
  String? note;
}
