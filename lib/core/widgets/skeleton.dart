import 'package:flutter/material.dart';

import '../theme/tokens.dart';

/// C10 — Skeleton loading (wireframes §2).
///
/// Gentle pulse; matches the geometry of the content it replaces.
class SkeletonBox extends StatefulWidget {
  const SkeletonBox({
    this.width,
    this.height,
    this.radius = AppRadius.sm,
    super.key,
  });

  final double? width;
  final double? height;
  final double radius;

  @override
  State<SkeletonBox> createState() => _SkeletonBoxState();
}

class _SkeletonBoxState extends State<SkeletonBox>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final t = 0.45 + 0.35 * _controller.value;
        return Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            color: Color.lerp(
              AppColors.border,
              AppColors.chipBg,
              t,
            ),
            borderRadius: BorderRadius.circular(widget.radius),
          ),
        );
      },
    );
  }
}

/// Skeleton replacement for a C1 property card / carousel slot.
class SkeletonCard extends StatelessWidget {
  const SkeletonCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          SkeletonBox(height: 150, radius: AppRadius.md),
          SizedBox(height: AppSpacing.sm),
          SkeletonBox(width: 120, height: 18),
          SizedBox(height: AppSpacing.xs + 2),
          SkeletonBox(width: 200, height: 12),
          SizedBox(height: AppSpacing.xs),
          SkeletonBox(width: 150, height: 12),
        ],
      ),
    );
  }
}
