import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/tokens.dart';
import '../../../core/widgets/empty_state.dart';
import '../application/viewings_provider.dart';
import '../../leads/domain/lead.dart';

/// Wireframes S21 — Viewing calendar (agent). Week strip + day agenda with
/// status actions (confirm / complete / no-show / cancel).
class CalendarScreen extends ConsumerStatefulWidget {
  const CalendarScreen({super.key});

  @override
  ConsumerState<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends ConsumerState<CalendarScreen> {
  static const _weekdayNames = [
    'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'
  ];
  static const _monthNames = [
    '', 'January', 'February', 'March', 'April', 'May', 'June', 'July',
    'August', 'September', 'October', 'November', 'December'
  ];

  /// Monday of the currently displayed week.
  DateTime _weekStart = _mondayOf(DateTime.now());
  DateTime _selectedDay = DateTime.now();

  static DateTime _mondayOf(DateTime d) {
    final monday = d.subtract(Duration(days: d.weekday - 1));
    return DateTime(monday.year, monday.month, monday.day);
  }

  @override
  Widget build(BuildContext context) {
    final viewings = ref.watch(viewingsProvider);
    final days = List.generate(7, (i) => _weekStart.add(Duration(days: i)));
    final agenda = ref.read(viewingsProvider.notifier).onDay(_selectedDay);

    final sameMonth = _selectedDay.month == _weekStart.month ||
        _selectedDay.month == days.last.month;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          sameMonth
              ? '${_monthNames[_selectedDay.month]} ${_selectedDay.year}'
              : '${_monthNames[_weekStart.month]} – '
                  '${_monthNames[days.last.month]} ${days.last.year}',
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.chevron_left),
            onPressed: () => setState(() {
              _weekStart = _weekStart.subtract(const Duration(days: 7));
              _selectedDay = _weekStart.add(const Duration(days: 4));
            }),
          ),
          IconButton(
            icon: const Icon(Icons.chevron_right),
            onPressed: () => setState(() {
              _weekStart = _weekStart.add(const Duration(days: 7));
              _selectedDay = _weekStart.add(const Duration(days: 4));
            }),
          ),
        ],
      ),
      body: Column(
        children: [
          // Week strip
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                for (final day in days)
                  Expanded(child: _dayCell(day, viewings)),
              ],
            ),
          ),
          const SizedBox(height: 8),
          // Day agenda
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Text(
                  _dayLabel(_selectedDay),
                  style: const TextStyle(
                    fontSize: AppText.subtitle,
                    fontWeight: FontWeight.w600,
                    color: AppColors.text,
                  ),
                ),
                const Spacer(),
                TextButton(
                  onPressed: () => setState(() {
                    _weekStart = _mondayOf(DateTime.now());
                    _selectedDay = DateTime.now();
                  }),
                  child: const Text('Today'),
                ),
              ],
            ),
          ),
          Expanded(
            child: agenda.isEmpty
                ? const EmptyState(
                    icon: Icons.event_available,
                    title: 'Nothing scheduled',
                    body: 'Bookings made from property pages (S12) show up '
                        'here immediately.',
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                    itemCount: agenda.length,
                    separatorBuilder: (_, __) =>
                        const SizedBox(height: 8),
                    itemBuilder: (context, i) =>
                        _agendaCard(agenda[i]),
                  ),
          ),
        ],
      ),
    );
  }

  String _dayLabel(DateTime d) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final diff = DateTime(d.year, d.month, d.day).difference(today).inDays;
    if (diff == 0) return 'Today · ${d.day} ${_monthNames[d.month]}';
    if (diff == 1) return 'Tomorrow';
    if (diff == -1) return 'Yesterday';
    return '${d.day} ${_monthNames[d.month]}';
  }

  Widget _dayCell(DateTime day, List<Viewing> viewings) {
    final selected = _sameDay(day, _selectedDay);
    final today = _sameDay(day, DateTime.now());
    final count = viewings
        .where((v) =>
            v.scheduledAt.year == day.year &&
            v.scheduledAt.month == day.month &&
            v.scheduledAt.day == day.day)
        .length;

    return GestureDetector(
      onTap: () => setState(() => _selectedDay = day),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 3),
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(
            color: today && !selected
                ? AppColors.primary2
                : selected
                    ? AppColors.primary
                    : AppColors.border,
          ),
        ),
        child: Column(
          children: [
            Text(
              _weekdayNames[day.weekday - 1],
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: selected ? Colors.white70 : AppColors.textMuted,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              '${day.day}',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: selected ? Colors.white : AppColors.text,
              ),
            ),
            const SizedBox(height: 3),
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: count == 0
                    ? Colors.transparent
                    : selected
                        ? Colors.white
                        : AppColors.accent,
              ),
            ),
          ],
        ),
      ),
    );
  }

  bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  Widget _agendaCard(Viewing v) {
    final t = v.scheduledAt;
    final time =
        '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
    final controller = ref.read(viewingsProvider.notifier);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.chipBg,
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                ),
                child: Text(
                  time,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.text,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      v.clientName,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.text,
                      ),
                    ),
                    Text(
                      v.propertyTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              _statusChip(v.status),
            ],
          ),
          if (v.note != null) ...[
            const SizedBox(height: 6),
            Text(
              'Note: ${v.note}',
              style: const TextStyle(
                fontSize: 11,
                color: AppColors.primary2,
              ),
            ),
          ],
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              if (v.status == ViewingStatus.requested)
                _action('Confirm', AppColors.active,
                    () => controller.setStatus(v.id, ViewingStatus.confirmed)),
              if (v.status == ViewingStatus.confirmed) ...[
                _action('Complete', AppColors.primary2,
                    () => controller.setStatus(v.id, ViewingStatus.completed)),
                _action('No-show', AppColors.sold,
                    () => controller.setStatus(v.id, ViewingStatus.noShow)),
              ],
              if (v.status != ViewingStatus.cancelled &&
                  v.status != ViewingStatus.completed)
                _action('Cancel', AppColors.textMuted,
                    () => controller.setStatus(v.id, ViewingStatus.cancelled)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _action(String label, Color color, VoidCallback onTap) =>
      GestureDetector(
        onTap: onTap,
        child: Container(
          padding:
              const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.pill),
            border: Border.all(color: color),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ),
      );

  Widget _statusChip(ViewingStatus s) {
    final (label, fg, bg) = switch (s) {
      ViewingStatus.requested => ('Requested', AppColors.underOffer, AppColors.warnBg),
      ViewingStatus.confirmed => ('Confirmed', AppColors.active, AppColors.activeBg),
      ViewingStatus.rescheduled => ('Rescheduled', AppColors.primary2, AppColors.chipBg),
      ViewingStatus.completed => ('Completed', AppColors.textMuted, AppColors.neutralBg),
      ViewingStatus.cancelled => ('Cancelled', AppColors.sold, AppColors.dangerBg),
      ViewingStatus.noShow => ('No-show', AppColors.sold, AppColors.dangerBg),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: fg,
        ),
      ),
    );
  }
}
