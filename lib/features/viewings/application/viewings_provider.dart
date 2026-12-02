import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/data/demo_seeds.dart';
import '../../leads/domain/lead.dart';

/// Viewings store (wireframes S12/S21). Booked viewings appear instantly on
/// the agent dashboard and calendar — that's the demo payoff of the
/// inquiry → viewing loop.
class ViewingsController extends Notifier<List<Viewing>> {
  @override
  List<Viewing> build() => seedViewings();

  void add(Viewing viewing) => state = [viewing, ...state];

  Viewing? byId(String id) {
    for (final v in state) {
      if (v.id == id) return v;
    }
    return null;
  }

  void setStatus(String id, ViewingStatus status) {
    final viewing = byId(id);
    if (viewing == null) return;
    viewing.status = status;
    state = List.of(state);
  }

  /// Viewings scheduled on [day] (calendar agenda + Today list).
  List<Viewing> onDay(DateTime day) => state
      .where((v) =>
          v.scheduledAt.year == day.year &&
          v.scheduledAt.month == day.month &&
          v.scheduledAt.day == day.day)
      .toList()
    ..sort((a, b) => a.scheduledAt.compareTo(b.scheduledAt));
}

final viewingsProvider =
    NotifierProvider<ViewingsController, List<Viewing>>(ViewingsController.new);
