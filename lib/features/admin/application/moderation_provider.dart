import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/data/demo_seeds.dart';
import '../domain/moderation.dart';

/// Admin console state (wireframes S26). Every action appends to an in-memory
/// audit trail — the real `audit_log` table + Edge Function checks land with
/// the backend (spec §4/§5).
class AdminData {
  const AdminData({
    required this.pendingListings,
    required this.verifications,
    required this.reports,
    required this.users,
    required this.audit,
  });

  final List<PendingListing> pendingListings;
  final List<VerificationRequest> verifications;
  final List<ReportItem> reports;
  final List<DemoUserRow> users;
  final List<AuditEntry> audit;
}

class ModerationController extends Notifier<AdminData> {
  @override
  AdminData build() => AdminData(
        pendingListings: seedPendingListings(),
        verifications: seedVerifications(),
        reports: seedReports(),
        users: seedUsers(),
        audit: const [],
      );

  int get pendingQueueCount =>
      state.pendingListings.where((p) => p.status == QueueStatus.pending).length;

  int get pendingVerifications =>
      state.verifications.where((v) => v.status == QueueStatus.pending).length;

  int get openReports => state.reports.where((r) => r.status == 'open').length;

  void approveListing(String id) => _withAudit(id, 'Listing approved',
      (item) => item.status = QueueStatus.approved);

  void rejectListing(String id, String reason) => _withAudit(id, 'Listing rejected — $reason',
      (item) => item.status = QueueStatus.rejected);

  void approveVerification(String id) => _withAuditV(id, 'Agent verification approved',
      (item) => item.status = QueueStatus.approved);

  void rejectVerification(String id, String reason) =>
      _withAuditV(id, 'Agent verification rejected — $reason',
          (item) => item.status = QueueStatus.rejected);

  void resolveReport(String id, String status) => _withReport(id, 'Report → $status',
      (item) => item.status = status);

  void toggleUserActive(String id) {
    DemoUserRow? target;
    for (final u in state.users) {
      if (u.id == id) target = u;
    }
    if (target == null) return;
    target.active = !target.active;
    _audit('User ${target.name} ${target.active ? 'reinstated' : 'suspended'}');
    _emit();
  }

  void _withAudit(
    String id,
    String auditText,
    void Function(PendingListing item) apply,
  ) {
    PendingListing? target;
    for (final p in state.pendingListings) {
      if (p.id == id) target = p;
    }
    if (target == null) return;
    apply(target);
    _audit(auditText);
    _emit();
  }

  void _withAuditV(
    String id,
    String auditText,
    void Function(VerificationRequest item) apply,
  ) {
    VerificationRequest? target;
    for (final v in state.verifications) {
      if (v.id == id) target = v;
    }
    if (target == null) return;
    apply(target);
    _audit(auditText);
    _emit();
  }

  void _withReport(
    String id,
    String auditText,
    void Function(ReportItem item) apply,
  ) {
    ReportItem? target;
    for (final r in state.reports) {
      if (r.id == id) target = r;
    }
    if (target == null) return;
    apply(target);
    _audit(auditText);
    _emit();
  }

  void _audit(String text) {
    state.audit.insert(0, AuditEntry(text: text, at: DateTime.now()));
  }

  void _emit() {
    state = AdminData(
      pendingListings: List.of(state.pendingListings),
      verifications: List.of(state.verifications),
      reports: List.of(state.reports),
      users: List.of(state.users),
      audit: List.of(state.audit),
    );
  }
}

final moderationProvider =
    NotifierProvider<ModerationController, AdminData>(ModerationController.new);
