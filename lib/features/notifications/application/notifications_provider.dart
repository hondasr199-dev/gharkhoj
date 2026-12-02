import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/data/demo_seeds.dart';
import '../domain/app_notification.dart';

/// Notifications inbox (wireframes S24). Type ↔ channel mapping mirrors the
/// Android notification channels from spec §8.5.
class NotificationsController extends Notifier<List<AppNotification>> {
  @override
  List<AppNotification> build() => seedNotifications();

  void add(AppNotification notification) =>
      state = [notification, ...state];

  void markRead(String id) {
    final n = _find(id);
    if (n == null || n.read) return;
    n.read = true;
    state = List.of(state);
  }

  void markAllRead() {
    for (final n in state) {
      n.read = true;
    }
    state = List.of(state);
  }

  AppNotification? _find(String id) {
    for (final n in state) {
      if (n.id == id) return n;
    }
    return null;
  }
}

final notificationsProvider =
    NotifierProvider<NotificationsController, List<AppNotification>>(
        NotificationsController.new);
