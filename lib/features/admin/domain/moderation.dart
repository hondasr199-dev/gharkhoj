/// Admin console domain (wireframes S26, spec §4 `reports`, `audit_log`).

enum QueueStatus { pending, approved, rejected }

class PendingListing {
  PendingListing({
    required this.id,
    required this.title,
    required this.ownerName,
    required this.priceLabel,
    required this.submittedAt,
    this.flags = const <String>[],
    this.status = QueueStatus.pending,
  });

  final String id;
  String title;
  String ownerName;
  String priceLabel;
  DateTime submittedAt;
  List<String> flags;
  QueueStatus status;
}

class VerificationRequest {
  VerificationRequest({
    required this.id,
    required this.agentName,
    required this.reraNo,
    required this.docName,
    required this.submittedAt,
    this.status = QueueStatus.pending,
  });

  final String id;
  String agentName;
  String reraNo;
  String docName;
  DateTime submittedAt;
  QueueStatus status;
}

class ReportItem {
  ReportItem({
    required this.id,
    required this.targetLabel,
    required this.reason,
    required this.reporter,
    this.status = 'open',
  });

  final String id;
  String targetLabel;
  String reason;
  String reporter;
  String status; // open | dismissed | hidden | suspended
}

class DemoUserRow {
  DemoUserRow({
    required this.id,
    required this.name,
    required this.phone,
    required this.roleLabel,
    this.active = true,
  });

  final String id;
  String name;
  String phone;
  String roleLabel;
  bool active;
}

class AuditEntry {
  AuditEntry({required this.text, required this.at});

  String text;
  DateTime at;
}
