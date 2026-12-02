import 'package:flutter/material.dart';

import '../../features/property/domain/property.dart';
import '../theme/tokens.dart';

/// C2 — Status badge (wireframes §2).
///
/// Label is always present — status is never conveyed by color alone
/// (accessibility, wireframes §10.2). Tint backgrounds are pre-computed
/// constants (no runtime opacity blending).
class StatusBadge extends StatelessWidget {
  const StatusBadge({
    required this.status,
    required this.purpose,
    super.key,
  });

  final ListingStatus status;
  final Purpose purpose;

  @override
  Widget build(BuildContext context) {
    final (label, fg, bg) = _look();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: AppText.caption,
          fontWeight: FontWeight.w600,
          color: fg,
        ),
      ),
    );
  }

  (String, Color, Color) _look() {
    if (status == ListingStatus.sold) return ('Sold', AppColors.sold, AppColors.dangerBg);
    if (status == ListingStatus.rented) return ('Rented', AppColors.sold, AppColors.dangerBg);
    if (status == ListingStatus.rejected) return ('Needs changes', AppColors.sold, AppColors.dangerBg);
    if (status == ListingStatus.underOffer) return ('Under Offer', AppColors.underOffer, AppColors.warnBg);
    if (status == ListingStatus.pendingReview) return ('In review', AppColors.underOffer, AppColors.warnBg);
    if (status == ListingStatus.draft) return ('Draft', AppColors.draft, AppColors.neutralBg);
    if (status == ListingStatus.archived) return ('Archived', AppColors.draft, AppColors.neutralBg);
    return purpose == Purpose.rent
        ? ('To Rent', AppColors.active, AppColors.activeBg)
        : ('For Sale', AppColors.active, AppColors.activeBg);
  }
}
