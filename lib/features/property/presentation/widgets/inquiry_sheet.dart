import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/tokens.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../leads/application/leads_provider.dart';
import '../../../leads/domain/lead.dart';
import '../../../chat/application/chat_provider.dart';
import '../../../notifications/application/notifications_provider.dart';
import '../../../notifications/domain/app_notification.dart';
import '../../domain/property.dart';

/// Wireframes S11 — Inquiry bottom sheet.
///
/// Sends the demo loop: creates a LEAD (agent CRM), opens a CHAT thread and
/// drops a notification — all visible immediately after closing the sheet.
class InquirySheet extends ConsumerStatefulWidget {
  const InquirySheet({
    required this.property,
    required this.contactName,
    super.key,
  });

  final Property property;
  final String contactName;

  @override
  ConsumerState<InquirySheet> createState() => _InquirySheetState();
}

class _InquirySheetState extends ConsumerState<InquirySheet> {
  final _message = TextEditingController();
  final _budgetMin = TextEditingController();
  final _budgetMax = TextEditingController();
  String _contact = 'in_app';
  String _timing = 'anytime';

  static const _templates = [
    'Is this available?',
    'Is the price negotiable?',
    'Can I visit this weekend?',
  ];

  @override
  void dispose() {
    _message.dispose();
    _budgetMin.dispose();
    _budgetMax.dispose();
    super.dispose();
  }

  void _send() {
    final body = _message.text.trim();
    final now = DateTime.now();
    final p = widget.property;

    ref.read(leadsProvider.notifier).add(
          Lead(
            id: 'l${now.millisecondsSinceEpoch}',
            clientName: 'Demo User',
            phone: '',
            propertyId: p.id,
            propertyTitle: p.title,
            budgetMin: num.tryParse(_budgetMin.text.trim()),
            budgetMax: num.tryParse(_budgetMax.text.trim()),
            source: _contact,
            status: LeadStatus.incoming,
            timeline: [
              TimelineEvent(
                kind: body.isEmpty ? TimelineKind.note : TimelineKind.message,
                text: body.isEmpty ? 'Inquiry sent' : '"$body"',
                at: now,
              ),
            ],
            createdAt: now,
            lastActivityAt: now,
          ),
        );

    ref.read(chatsProvider.notifier).startConversation(
          propertyId: p.id,
          propertyTitle: p.title,
          counterpartName: widget.contactName,
        );

    ref.read(notificationsProvider.notifier).add(
          AppNotification(
            id: 'n${now.millisecondsSinceEpoch}',
            type: NotificationType.lead,
            title: 'New lead: Demo User',
            body: p.title,
            at: now,
          ),
        );

    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _contact == 'in_app'
              ? 'Inquiry sent — $contactReply'
              : 'Inquiry sent — ${widget.contactName} will call/WhatsApp you',
        ),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  static const contactReply = '~1 hour';

  @override
  Widget build(BuildContext context) {
    final p = widget.property;
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'Inquire',
                style: const TextStyle(
                  fontSize: AppText.subtitle,
                  fontWeight: FontWeight.w600,
                  color: AppColors.text,
                ),
              ),
              const SizedBox(height: 8),
              // Property mini row
              Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: AppColors.chipBg,
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                    ),
                    child: const Icon(Icons.home_outlined,
                        size: 22, color: AppColors.textMuted),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          p.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.text,
                          ),
                        ),
                        Text(
                          '${p.locality}, ${p.city}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              // Template chips
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final t in _templates)
                    GestureDetector(
                      onTap: () {
                        _message.text = t;
                        setState(() {});
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: _message.text == t
                              ? AppColors.primary
                              : AppColors.surface,
                          borderRadius:
                              BorderRadius.circular(AppRadius.pill),
                          border: Border.all(
                            color: _message.text == t
                                ? AppColors.primary
                                : AppColors.border,
                          ),
                        ),
                        child: Text(
                          t,
                          style: TextStyle(
                            fontSize: 12,
                            color: _message.text == t
                                ? Colors.white
                                : AppColors.text,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _message,
                maxLines: 2,
                decoration: const InputDecoration(
                  hintText: 'Message (optional)',
                  border: OutlineInputBorder(),
                ),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _budgetMin,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Budget min (Rs)',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _budgetMax,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Budget max (Rs)',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const Text('Preferred contact',
                  style: TextStyle(fontSize: 12, color: AppColors.textMuted)),
              const SizedBox(height: 6),
              _choiceRow(
                values: const ['in_app', 'call', 'whatsapp'],
                labels: const ['In-app', 'Call', 'WhatsApp'],
                selected: _contact,
                onChanged: (v) => setState(() => _contact = v),
              ),
              const SizedBox(height: 10),
              const Text('Visit timing',
                  style: TextStyle(fontSize: 12, color: AppColors.textMuted)),
              const SizedBox(height: 6),
              _choiceRow(
                values: const ['anytime', 'weekdays', 'weekends'],
                labels: const ['Anytime', 'Weekdays', 'Weekends'],
                selected: _timing,
                onChanged: (v) => setState(() => _timing = v),
                compact: true,
              ),
              const SizedBox(height: 14),
              AppButton.primary(
                label: 'Send inquiry',
                onPressed: _send,
              ),
              const SizedBox(height: 6),
              const Center(
                child: Text(
                  'Creates a lead + chat thread. Phone reveals after sending.',
                  style: TextStyle(fontSize: 11, color: AppColors.textMuted),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _choiceRow({
    required List<String> values,
    required List<String> labels,
    required String selected,
    required ValueChanged<String> onChanged,
    bool compact = false,
  }) {
    return Wrap(
      spacing: 8,
      children: [
        for (var i = 0; i < values.length; i++)
          GestureDetector(
            onTap: () => onChanged(values[i]),
            child: Container(
              padding: EdgeInsets.symmetric(
                horizontal: compact ? 10 : 14,
                vertical: compact ? 6 : 8,
              ),
              decoration: BoxDecoration(
                color: values[i] == selected
                    ? AppColors.primary
                    : AppColors.surface,
                borderRadius: BorderRadius.circular(AppRadius.pill),
                border: Border.all(
                  color: values[i] == selected
                      ? AppColors.primary
                      : AppColors.border,
                ),
              ),
              child: Text(
                labels[i],
                style: TextStyle(
                  fontSize: compact ? 12 : 13,
                  fontWeight: FontWeight.w500,
                  color: values[i] == selected
                      ? Colors.white
                      : AppColors.text,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
