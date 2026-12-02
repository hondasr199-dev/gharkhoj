import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/tokens.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../leads/domain/lead.dart';
import '../../../viewings/application/viewings_provider.dart';
import '../../domain/property.dart';

class _Slot {
  const _Slot(this.hour, this.minute, this.label);
  final int hour;
  final int minute;
  final String label;
}

/// Wireframes S12 — Book viewing bottom sheet.
/// Confirmed bookings show up instantly on the agent Today list + calendar.
class ViewingSheet extends ConsumerStatefulWidget {
  const ViewingSheet({required this.property, required this.agentName, super.key});

  final Property property;
  final String agentName;

  @override
  ConsumerState<ViewingSheet> createState() => _ViewingSheetState();
}

class _ViewingSheetState extends ConsumerState<ViewingSheet> {
  static const _weekdays = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];
  static const _slots = [
    _Slot(10, 0, '10:00 AM'),
    _Slot(11, 0, '11:00 AM'),
    _Slot(12, 0, '12:00 PM'),
    _Slot(16, 0, '04:00 PM'),
    _Slot(17, 30, '05:30 PM'),
    _Slot(18, 0, '06:30 PM'),
  ];

  final _note = TextEditingController();
  int _dayOffset = 0; // 0 = today, strip shows 7 days
  int? _slotIndex;
  bool _confirmed = false;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  DateTime get _selectedDay {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day + _dayOffset);
  }

  void _confirm() {
    final slot = _slots[_slotIndex!];
    final day = _selectedDay;
    ref.read(viewingsProvider.notifier).add(
          Viewing(
            id: 'v${DateTime.now().millisecondsSinceEpoch}',
            propertyId: widget.property.id,
            propertyTitle: widget.property.title,
            clientName: 'Demo User',
            agentName: widget.agentName,
            scheduledAt: DateTime(day.year, day.month, day.day, slot.hour, slot.minute),
            status: ViewingStatus.requested,
            note: _note.text.trim().isEmpty ? null : _note.text.trim(),
          ),
        );
    setState(() => _confirmed = true);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          child: _confirmed ? _confirmation() : _form(),
        ),
      ),
    );
  }

  Widget _confirmation() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.check_circle, color: AppColors.active, size: 48),
        const SizedBox(height: 12),
        const Text(
          'Viewing requested',
          style: TextStyle(
            fontSize: AppText.subtitle,
            fontWeight: FontWeight.w600,
            color: AppColors.text,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Waiting for ${widget.agentName} to confirm.\n'
          'You\'ll get a push when the status changes.',
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 13,
            color: AppColors.textMuted,
            height: 1.4,
          ),
        ),
        const SizedBox(height: 16),
        AppButton.primary(label: 'Done', onPressed: () => Navigator.of(context).pop()),
      ],
    );
  }

  Widget _form() {
    final now = DateTime.now();
    return Column(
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
        const Text(
          'Book viewing',
          style: TextStyle(
            fontSize: AppText.subtitle,
            fontWeight: FontWeight.w600,
            color: AppColors.text,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          widget.property.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 13, color: AppColors.textMuted),
        ),
        const SizedBox(height: 14),
        // 7-day strip
        SizedBox(
          height: 64,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: 7,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, i) {
              final day = DateTime(now.year, now.month, now.day + i);
              final selected = i == _dayOffset;
              return GestureDetector(
                onTap: () => setState(() => _dayOffset = i),
                child: Container(
                  width: 56,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: selected ? AppColors.primary : AppColors.surface,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    border: Border.all(
                      color: selected ? AppColors.primary : AppColors.border,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        _weekdays[day.weekday % 7],
                        style: TextStyle(
                          fontSize: 11,
                          color: selected ? Colors.white70 : AppColors.textMuted,
                        ),
                      ),
                      Text(
                        '${day.day}',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: selected ? Colors.white : AppColors.text,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 14),
        // Slots
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (var i = 0; i < _slots.length; i++)
              GestureDetector(
                onTap: () => setState(() => _slotIndex = i),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 9),
                  decoration: BoxDecoration(
                    color: _slotIndex == i ? AppColors.primary : AppColors.surface,
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                    border: Border.all(
                      color: _slotIndex == i ? AppColors.primary : AppColors.border,
                    ),
                  ),
                  child: Text(
                    _slots[i].label,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: _slotIndex == i ? Colors.white : AppColors.text,
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _note,
          maxLines: 2,
          decoration: const InputDecoration(
            hintText: 'Note for the agent (optional)',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 14),
        AppButton.primary(
          label: 'Confirm request',
          onPressed: _slotIndex == null ? null : _confirm,
        ),
      ],
    );
  }
}
