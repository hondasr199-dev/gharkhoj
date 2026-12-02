import 'package:flutter/material.dart' hide SearchController;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/tokens.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/property_card.dart';
import '../../../core/widgets/segmented_pill.dart';
import '../../../core/widgets/skeleton.dart';
import '../../property/domain/property.dart';
import '../../property/domain/property_repository.dart';
import '../application/search_controller.dart';

/// Wireframes S06 — Search (list mode) with S08 filter sheets.
/// Map mode (S07) is a labeled placeholder until sprint 4.
class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _queryController = TextEditingController();
  bool _mapMode = false;

  @override
  void dispose() {
    _queryController.dispose();
    super.dispose();
  }

  SearchController get _notifier =>
      ref.read(searchControllerProvider.notifier);

  @override
  Widget build(BuildContext context) {
    final searchAsync = ref.watch(searchControllerProvider);
    final filters =
        searchAsync.valueOrNull?.filters ?? const SearchFilters();
    final total = searchAsync.valueOrNull?.total;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Stack(
          children: [
            Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                  child: TextField(
                    controller: _queryController,
                    textInputAction: TextInputAction.search,
                    decoration: InputDecoration(
                      hintText: 'Search area, project, landmark...',
                      prefixIcon: const Icon(Icons.search,
                          color: AppColors.textMuted, size: 20),
                      filled: true,
                      fillColor: AppColors.surface,
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 14),
                      border: _pillBorder(AppColors.border),
                      enabledBorder: _pillBorder(AppColors.border),
                      focusedBorder: _pillBorder(AppColors.primary),
                    ),
                    onChanged: _notifier.setQuery,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      SegmentedPill<Purpose>(
                        values: const [Purpose.sale, Purpose.rent],
                        labels: const ['Buy', 'Rent'],
                        selected: filters.purpose,
                        onChanged: _notifier.setPurpose,
                        compact: true,
                      ),
                    ],
                  ),
                ),
                _chipRow(filters),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 8, 4),
                  child: Row(
                    children: [
                      Text(
                        total == null ? '—' : '$total home${total == 1 ? '' : 's'}',
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.textMuted,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const Spacer(),
                      TextButton(
                        onPressed: () => _snack(
                            context, 'Sort sheet — sprint 3 (wireframes S06)'),
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: const Text(
                          'Sort: Newest',
                          style: TextStyle(
                            fontSize: 13,
                            color: AppColors.primary2,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: _mapMode
                      ? const _MapPlaceholder()
                      : searchAsync.when(
                          loading: () => const _SearchSkeleton(),
                          error: (error, stack) => EmptyState(
                            icon: Icons.wifi_off,
                            title: 'Something went wrong',
                            actionLabel: 'Retry',
                            onAction: () =>
                                ref.invalidate(searchControllerProvider),
                          ),
                          data: (data) => data.results.isEmpty
                              ? EmptyState(
                                  icon: Icons.search_off,
                                  title: 'No homes match',
                                  body:
                                      'Try relaxing filters or a different locality.',
                                  actionLabel: 'Reset filters',
                                  onAction: _resetAll,
                                )
                              : ListView.separated(
                                  padding: const EdgeInsets.fromLTRB(
                                      16, 4, 16, 88),
                                  itemCount: data.results.length,
                                  separatorBuilder: (_, __) =>
                                      const SizedBox(height: 12),
                                  itemBuilder: (context, i) {
                                    final p = data.results[i];
                                    return PropertyCard(
                                      property: p,
                                      onTap: () =>
                                          context.push('/property/${p.id}'),
                                    );
                                  },
                                ),
                        ),
                ),
              ],
            ),
            Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _ModePill(
                  mapMode: _mapMode,
                  onChanged: (v) => setState(() => _mapMode = v),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _resetAll() {
    _queryController.clear();
    _notifier.setQuery('');
    _notifier.setPrice(null, null);
    _notifier.setBeds(null);
    _notifier.setTypes(const <PropertyType>{});
  }

  OutlineInputBorder _pillBorder(Color color) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.pill),
        borderSide: BorderSide(color: color),
      );

  // ---------------------------------------------------------------- chips

  Widget _chipRow(SearchFilters filters) {
    return SizedBox(
      height: 44,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md, vertical: 4),
        children: [
          _chip(filters.priceLabel(),
              () => _openPriceSheet(filters.purpose)),
          const SizedBox(width: 8),
          _chip(
            filters.bedsMin != null ? '${filters.bedsMin}+ beds' : 'Beds',
            () => _openBedsSheet(filters.bedsMin),
          ),
          const SizedBox(width: 8),
          _chip(
            filters.types.isEmpty ? 'Type' : 'Type (${filters.types.length})',
            () => _openTypesSheet(filters.types),
          ),
          const SizedBox(width: 8),
          _chip('More', _openMoreSheet),
        ],
      ),
    );
  }

  Widget _chip(String label, VoidCallback onTap) => GestureDetector(
        onTap: onTap,
        child: Container(
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadius.pill),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.text,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const Icon(Icons.expand_more,
                  size: 16, color: AppColors.textMuted),
            ],
          ),
        ),
      );

  // ---------------------------------------------------------------- sheets

  void _openPriceSheet(Purpose purpose) {
    final isRent = purpose == Purpose.rent;
    final ranges = isRent
        ? const [
            _Range('Any', null, null),
            _Range('Under ₹20k', null, 20000),
            _Range('₹20k–40k', 20000, 40000),
            _Range('₹40k+', 40000, null),
          ]
        : const [
            _Range('Any', null, null),
            _Range('Under ₹1 Cr', null, 10000000),
            _Range('₹1–2 Cr', 10000000, 20000000),
            _Range('₹2–5 Cr', 20000000, 50000000),
            _Range('Over ₹5 Cr', 50000000, null),
          ];
    final current =
        ref.read(searchControllerProvider).valueOrNull?.filters;
    var initial = 0;
    if (current != null) {
      for (var i = 0; i < ranges.length; i++) {
        if (ranges[i].min == current.priceMin &&
            ranges[i].max == current.priceMax) {
          initial = i;
          break;
        }
      }
    }
    _showRadioSheet(
      title: isRent ? 'Budget / month' : 'Price range',
      options: [for (final r in ranges) r.label],
      initialIndex: initial,
      onPick: (index) {
        final r = ranges[index];
        _notifier.setPrice(r.min, r.max);
        Navigator.of(context).pop();
      },
    );
  }

  void _openBedsSheet(int? current) {
    const options = ['Any', '1+', '2+', '3+', '4+'];
    const values = <int?>[null, 1, 2, 3, 4];
    var initial = current == null ? 0 : values.indexOf(current);
    if (initial < 0) initial = 0;
    _showRadioSheet(
      title: 'Bedrooms (BHK)',
      options: options,
      initialIndex: initial,
      onPick: (index) {
        _notifier.setBeds(values[index]);
        Navigator.of(context).pop();
      },
    );
  }

  void _openTypesSheet(Set<PropertyType> current) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius:
            BorderRadius.vertical(top: Radius.circular(AppRadius.lg)),
      ),
      builder: (ctx) {
        final selected = <PropertyType>{...current};
        return StatefulBuilder(
          builder: (ctx2, setSheetState) => SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _grabber(),
                  const SizedBox(height: 14),
                  const Text(
                    'Property type',
                    style: TextStyle(
                      fontSize: AppText.subtitle,
                      fontWeight: FontWeight.w600,
                      color: AppColors.text,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final t in PropertyType.values)
                        GestureDetector(
                          onTap: () => setSheetState(() {
                            if (selected.contains(t)) {
                              selected.remove(t);
                            } else {
                              selected.add(t);
                            }
                          }),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 8),
                            decoration: BoxDecoration(
                              color: selected.contains(t)
                                  ? AppColors.primary
                                  : AppColors.surface,
                              borderRadius:
                                  BorderRadius.circular(AppRadius.pill),
                              border: Border.all(
                                color: selected.contains(t)
                                    ? AppColors.primary
                                    : AppColors.border,
                              ),
                            ),
                            child: Text(
                              _typeLabel(t),
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                                color: selected.contains(t)
                                    ? Colors.white
                                    : AppColors.text,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  AppButton.primary(
                    label: 'Apply',
                    onPressed: () {
                      _notifier.setTypes(selected);
                      Navigator.of(context).pop();
                    },
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _openMoreSheet() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius:
            BorderRadius.vertical(top: Radius.circular(AppRadius.lg)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _grabber(),
              const SizedBox(height: 14),
              const Text(
                'More filters',
                style: TextStyle(
                  fontSize: AppText.subtitle,
                  fontWeight: FontWeight.w600,
                  color: AppColors.text,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Carpet area, facing, furnishing, age of construction, '
                'deposit, maintenance — wireframes S08, sprint 4.',
                style: TextStyle(
                  fontSize: AppText.body,
                  color: AppColors.textMuted,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 14),
              AppButton.primary(
                label: 'Close',
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showRadioSheet({
    required String title,
    required List<String> options,
    required int initialIndex,
    required void Function(int index) onPick,
  }) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius:
            BorderRadius.vertical(top: Radius.circular(AppRadius.lg)),
      ),
      builder: (ctx) {
        var selected = initialIndex;
        return StatefulBuilder(
          builder: (ctx2, setSheetState) => SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _grabber(),
                  const SizedBox(height: 14),
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: AppText.subtitle,
                      fontWeight: FontWeight.w600,
                      color: AppColors.text,
                    ),
                  ),
                  const SizedBox(height: 6),
                  for (var i = 0; i < options.length; i++)
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => setSheetState(() => selected = i),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        child: Row(
                          children: [
                            Icon(
                              selected == i
                                  ? Icons.radio_button_checked
                                  : Icons.radio_button_unchecked,
                              size: 20,
                              color: selected == i
                                  ? AppColors.primary
                                  : AppColors.textMuted,
                            ),
                            const SizedBox(width: 10),
                            Text(
                              options[i],
                              style: const TextStyle(
                                fontSize: AppText.body,
                                color: AppColors.text,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  const SizedBox(height: 10),
                  AppButton.primary(label: 'Apply', onPressed: () => onPick(selected)),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _grabber() => Center(
        child: Container(
          width: 40,
          height: 4,
          decoration: BoxDecoration(
            color: AppColors.border,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
      );
}

String _typeLabel(PropertyType t) => switch (t) {
      PropertyType.apartment => 'Apartment',
      PropertyType.house => 'House',
      PropertyType.villa => 'Villa',
      PropertyType.townhouse => 'Townhouse',
      PropertyType.land => 'Plot',
      PropertyType.office => 'Office',
      PropertyType.shop => 'Shop',
      PropertyType.warehouse => 'Warehouse',
    };

class _Range {
  const _Range(this.label, this.min, this.max);

  final String label;
  final num? min;
  final num? max;
}

class _ModePill extends StatelessWidget {
  const _ModePill({required this.mapMode, required this.onChanged});

  final bool mapMode;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: AppColors.chipBg,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        border: Border.all(color: AppColors.border),
        boxShadow: const [
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _seg('Map', mapMode, () => onChanged(true)),
          _seg('List', !mapMode, () => onChanged(false)),
        ],
      ),
    );
  }

  Widget _seg(String label, bool selected, VoidCallback onTap) =>
      GestureDetector(
        onTap: onTap,
        child: Container(
          padding:
              const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
          decoration: BoxDecoration(
            color: selected ? AppColors.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(AppRadius.pill),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: selected ? Colors.white : AppColors.textMuted,
            ),
          ),
        ),
      );
}

class _MapPlaceholder extends StatelessWidget {
  const _MapPlaceholder();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFE8EEF2),
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.map, size: 44, color: AppColors.textMuted),
            SizedBox(height: 10),
            Text(
              'Map + clustering — sprint 4',
              style: TextStyle(
                fontSize: 13,
                color: AppColors.textMuted,
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: 2),
            Text(
              '(wireframes S07, search_map RPC)',
              style: TextStyle(fontSize: 12, color: AppColors.textMuted),
            ),
          ],
        ),
      ),
    );
  }
}

class _SearchSkeleton extends StatelessWidget {
  const _SearchSkeleton();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
      children: const [
        SkeletonCard(),
        SizedBox(height: 12),
        SkeletonCard(),
        SizedBox(height: 12),
        SkeletonCard(),
      ],
    );
  }
}

void _snack(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(message), duration: const Duration(seconds: 2)),
  );
}
