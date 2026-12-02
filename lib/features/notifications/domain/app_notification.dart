/// Notifications domain (wireframes S24, spec §8.5 channel mapping).

enum NotificationType { lead, message, viewing, alert, deal }

extension NotificationTypeLabel on NotificationType {
  String get channel => switch (this) {
        NotificationType.lead => 'Leads',
        NotificationType.message => 'Messages',
        NotificationType.viewing => 'Viewings',
        NotificationType.alert => 'Alerts',
        NotificationType.deal => 'Deals',
      };
}

class AppNotification {
  AppNotification({
    required this.id,
    required this.type,
    required this.title,
    required this.body,
    required this.at,
    this.read = false,
    this.route,
  });

  final String id;
  final NotificationType type;
  String title;
  String body;
  DateTime at;
  bool read;

  /// Best-effort deep-link route (F4). Null = no navigation.
  final String? route;
}
