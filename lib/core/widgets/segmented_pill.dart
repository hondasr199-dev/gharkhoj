import 'package:flutter/material.dart';

import '../theme/tokens.dart';

/// Small reusable Buy|Rent style segmented pill (wireframes §6.2).
///
/// Deliberately not `SegmentedButton` so the look matches the design tokens
/// exactly and stays identical across platforms at MVP size.
class SegmentedPill<T> extends StatelessWidget {
  const SegmentedPill({
    required this.values,
    required this.labels,
    required this.selected,
    required this.onChanged,
    this.compact = false,
    super.key,
  });

  final List<T> values;
  final List<String> labels;
  final T selected;
  final ValueChanged<T> onChanged;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: AppColors.chipBg,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < values.length; i++)
            GestureDetector(
              onTap: () => onChanged(values[i]),
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: compact ? 14 : 22,
                  vertical: compact ? 6 : 9,
                ),
                decoration: BoxDecoration(
                  color: values[i] == selected
                      ? AppColors.primary
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                ),
                child: Text(
                  labels[i],
                  style: TextStyle(
                    fontSize: compact ? 13 : AppText.body,
                    fontWeight: FontWeight.w600,
                    color:
                        values[i] == selected ? Colors.white : AppColors.textMuted,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
