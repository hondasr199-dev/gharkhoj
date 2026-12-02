import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/property/domain/property.dart';
import '../data/favorites_provider.dart';
import '../theme/tokens.dart';
import '../utils/formatters.dart';
import 'status_badge.dart';

/// C1 — Property card (wireframes §2), sale + rent variants.
///
/// The heart writes to the GLOBAL favorites store, so home, search,
/// detail and the S10 favorites tab all stay in sync.
///
/// Performance notes honored (spec §9 / wireframes §10):
/// - no `ClipRRect`/`Opacity` in lists — rounded media via [BoxDecoration]
///   and pre-computed tint constants only.
class PropertyCard extends ConsumerStatefulWidget {
  const PropertyCard({
    required this.property,
    this.onTap,
    this.showHeart = true,
    this.onFavoriteChanged,
    super.key,
  });

  final Property property;
  final VoidCallback? onTap;
  final bool showHeart;
  final ValueChanged<bool>? onFavoriteChanged;

  @override
  ConsumerState<PropertyCard> createState() => _PropertyCardState();
}

class _PropertyCardState extends ConsumerState<PropertyCard> {
  @override
  Widget build(BuildContext context) {
    final p = widget.property;
    final isRent = p.purpose == Purpose.rent;
    final liked = ref.watch(favoritesProvider).contains(p.id);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.border),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: widget.onTap,
          borderRadius: BorderRadius.circular(AppRadius.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(
                children: [
                  _media(p),
                  if (widget.showHeart)
                    Positioned(
                      top: 8,
                      right: 8,
                      child: GestureDetector(
                        onTap: () {
                          ref
                              .read(favoritesProvider.notifier)
                              .toggle(p.id);
                          widget.onFavoriteChanged
                              ?.call(!liked);
                        },
                        child: Container(
                          width: 32,
                          height: 32,
                          decoration: const BoxDecoration(
                            color: Color(0x66000000),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            liked ? Icons.favorite : Icons.favorite_border,
                            size: 18,
                            color: liked ? AppColors.accent : Colors.white,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            isRent
                                ? Formatters.rent(p.price)
                                : Formatters.inrShort(p.price),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: isRent ? 16 : 18,
                              fontWeight: FontWeight.w700,
                              color: AppColors.text,
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        StatusBadge(status: p.status, purpose: p.purpose),
                      ],
                    ),
                    if (isRent &&
                        (p.depositMonths != null || p.maintenance != null))
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Text(
                          [
                            if (p.depositMonths != null)
                              'Deposit ${p.depositMonths} mo',
                            if (p.maintenance != null)
                              'Maint ${Formatters.inr(p.maintenance!)}',
                          ].join(' · '),
                          style: const TextStyle(
                            fontSize: AppText.caption,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ),
                    const SizedBox(height: 6),
                    Text(
                      p.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: AppText.body,
                        fontWeight: FontWeight.w600,
                        color: AppColors.text,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${p.locality}, ${p.city}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.textMuted,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _factLine(p),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: AppText.caption,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _media(Property p) {
    if (p.imageUrl != null && p.imageUrl!.isNotEmpty) {
      return Image.network(
        p.imageUrl!,
        height: 180,
        width: double.infinity,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _placeholder(p),
      );
    }
    return _placeholder(p);
  }

  Widget _placeholder(Property p) {
    return Container(
      height: 180,
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: _gradient(p.id),
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(AppRadius.md - 1),
        ),
      ),
      child: const Center(
        child: Icon(Icons.home_outlined, color: Colors.white70, size: 40),
      ),
    );
  }

  static const List<List<Color>> _palettes = [
    [Color(0xFF2C5F7C), Color(0xFF8FB8C9)],
    [Color(0xFF3E6B52), Color(0xFFA9C6A1)],
    [Color(0xFF7C5F3E), Color(0xFFD9C3A1)],
    [Color(0xFF5D4E7C), Color(0xFFB3A7D1)],
    [Color(0xFF7C4E4E), Color(0xFFD1A7A7)],
  ];

  LinearGradient _gradient(String id) {
    final colors = _palettes[id.hashCode.abs() % _palettes.length];
    return LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: colors,
    );
  }

  String _factLine(Property p) {
    final parts = <String>[
      if (p.bedrooms != null && p.bedrooms! > 0) '${p.bedrooms} bed',
      if (p.bathrooms != null && p.bathrooms! > 0) '${p.bathrooms} bath',
      if (p.parking != null && p.parking! > 0) '${p.parking} car',
      if (p.purpose == Purpose.sale && p.yearBuilt != null)
        '${p.yearBuilt} built',
    ];
    return parts.join(' · ');
  }
}
