import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/data/demo_seeds.dart';
import '../domain/lead.dart';

/// Leads CRM store (wireframes S17–S18). Mutations re-emit the list so every
/// dependent screen (dashboard KPIs, tabs, timelines) updates live.
class LeadsController extends Notifier<List<Lead>> {
  @override
  List<Lead> build() => seedLeads();

  void add(Lead lead) => state = [lead, ...state];

  Lead? byId(String id) {
    for (final l in state) {
      if (l.id == id) return l;
    }
    return null;
  }

  void setStatus(String id, LeadStatus status) {
    final lead = byId(id);
    if (lead == null || lead.status == status) return;
    lead.status = status;
    lead.lastActivityAt = DateTime.now();
    lead.timeline.insert(
      0,
      TimelineEvent(
        kind: TimelineKind.status,
        text: 'Status → ${status.label}',
        at: DateTime.now(),
      ),
    );
    state = List.of(state);
  }

  void addNote(String id, String text) {
    final lead = byId(id);
    if (lead == null || text.trim().isEmpty) return;
    lead.timeline.insert(
      0,
      TimelineEvent(kind: TimelineKind.note, text: text.trim(), at: DateTime.now()),
    );
    lead.lastActivityAt = DateTime.now();
    state = List.of(state);
  }

  void addMessage(String id, String text) {
    final lead = byId(id);
    if (lead == null || text.trim().isEmpty) return;
    lead.timeline.insert(
      0,
      TimelineEvent(kind: TimelineKind.message, text: '"${text.trim()}"', at: DateTime.now()),
    );
    lead.lastActivityAt = DateTime.now();
    state = List.of(state);
  }

  void setFollowUp(String id, DateTime? at) {
    final lead = byId(id);
    if (lead == null) return;
    lead.nextFollowUp = at;
    if (at != null) {
      lead.timeline.insert(
        0,
        TimelineEvent(kind: TimelineKind.note, text: 'Follow-up set', at: DateTime.now()),
      );
    }
    state = List.of(state);
  }

  int get newCount =>
      state.where((l) => l.status == LeadStatus.incoming).length;

  int get activeCount => state
      .where((l) =>
          l.status == LeadStatus.contacted ||
          l.status == LeadStatus.qualified ||
          l.status == LeadStatus.viewingSet ||
          l.status == LeadStatus.negotiating)
      .length;
}

final leadsProvider =
    NotifierProvider<LeadsController, List<Lead>>(LeadsController.new);
