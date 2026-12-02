import 'package:flutter/material.dart';

import '../theme/tokens.dart';

/// C8 — Buttons (wireframes §2).
///
/// [AppButton.primary] is the coral CTA with NAVY label — the contrast fix
/// from wireframes §10.2 (white-on-coral fails WCAG AA at ~2.6:1;
/// navy-on-coral passes at ~4.5:1).
class AppButton extends StatelessWidget {
  const AppButton.primary({
    required this.label,
    this.onPressed,
    this.loading = false,
    this.expand = true,
    super.key,
  }) : _style = _ButtonStyle.primary;

  const AppButton.secondary({
    required this.label,
    this.onPressed,
    this.loading = false,
    this.expand = true,
    super.key,
  }) : _style = _ButtonStyle.secondary;

  final String label;
  final VoidCallback? onPressed;
  final bool loading;
  final bool expand;
  final _ButtonStyle _style;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null && !loading;
    final isPrimary = _style == _ButtonStyle.primary;
    return Opacity(
      opacity: enabled ? 1 : 0.5,
      child: SizedBox(
        width: expand ? double.infinity : null,
        height: 48,
        child: Container(
          decoration: BoxDecoration(
            color: isPrimary ? AppColors.accent : Colors.transparent,
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: isPrimary
                ? null
                : Border.all(color: AppColors.primary, width: 1.2),
          ),
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              borderRadius: BorderRadius.circular(AppRadius.md),
              onTap: enabled ? onPressed : null,
              child: Center(
                child: loading
                    ? SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color:
                              isPrimary ? AppColors.onAccent : AppColors.primary,
                        ),
                      )
                    : Text(
                        label,
                        style: TextStyle(
                          fontSize: AppText.subtitle,
                          fontWeight: FontWeight.w600,
                          color:
                              isPrimary ? AppColors.onAccent : AppColors.primary,
                        ),
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

enum _ButtonStyle { primary, secondary }
