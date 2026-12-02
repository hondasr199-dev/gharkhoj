import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/tokens.dart';
import '../../../core/widgets/property_card.dart';
import '../../../core/widgets/section_header.dart';
import '../../../core/widgets/segmented_pill.dart';
import '../../../core/widgets/skeleton.dart';
import '../../notifications/application/notifications_provider.dart';
import '../../property/domain/property.dart';
import '../application/home_controller.dart';

/// Wireframes S05 — Home feed (buyer).
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final homeAsync = ref.watch(homeControllerProvider);
    final purpose = homeAsync.valueOrNull?.purpose ?? Purpose.sale;

    final sections = homeAsync.when<List<Widget>>(
      loading: () => const [
        SliverToBoxAdapter(child: _LoadingSections()),
      ],
      error: (error, stack) => [
        SliverToBoxAdapter(
          child: _ErrorBox(
            onRetry: () => ref.invalidate(homeControllerProvider),
          ),
        ),
      ],
      data: (data) => [
        SliverToBoxAdapter(
          child: _CarouselSection(title: 'Near you', items: data.nearYou),
        ),
        SliverToBoxAdapter(
          child: _CarouselSection(title: 'New today', items: data.newToday),
        ),
        SliverToBoxAdapter(
          child: _SavedSearchRow(
            matches: data.savedSearchMatches,
            onView: () => context.go('/search'),
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.lg)),
      ],
    );

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          onRefresh: () =>
              ref.read(homeControllerProvider.notifier).refresh(),
          child: CustomScrollView(
            slivers: [
              const SliverToBoxAdapter(child: _HomeHeader()),
              SliverToBoxAdapter(
                child: _SearchBar(onTap: () => context.go('/search')),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                      AppSpacing.md, AppSpacing.sm, AppSpacing.sm, 0),
                  child: Row(
                    children: [
                      SegmentedPill<Purpose>(
                        values: const [Purpose.sale, Purpose.rent],
                        labels: const ['Buy', 'Rent'],
                        selected: purpose,
                        onChanged: (p) => ref
                            .read(homeControllerProvider.notifier)
                            .setPurpose(p),
                      ),
                      const Spacer(),
                      TextButton(
                        onPressed: () => context.push('/saved'),
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: const Text(
                          'Saved',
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
              ),
              const SliverToBoxAdapter(child: _RecentChips()),
              ...sections,
            ],
          ),
        ),
      ),
    );
  }
}

class _HomeHeader extends ConsumerWidget {
  const _HomeHeader();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unreadCount =
        ref.watch(notificationsProvider).where((n) => !n.read).length;
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.md, 8, 8, 4),
      child: Row(
        children: [
          CircleAvatar(
            radius: 14,
            backgroundColor: AppColors.primary,
            child: const Text(
              'K',
              style: TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 8),
          const Text(
            'Ahmedabad',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: AppColors.text,
            ),
          ),
          const Icon(Icons.keyboard_arrow_down,
              color: AppColors.textMuted, size: 20),
          const Spacer(),
          Stack(
            children: [
              IconButton(
                icon: const Icon(Icons.notifications_none,
                    color: AppColors.text),
                onPressed: () => context.push('/notifications'),
              ),
              if (unreadCount > 0)
                Positioned(
                  right: 6,
                  top: 4,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 5, vertical: 1),
                    decoration: BoxDecoration(
                      color: AppColors.accent,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      unreadCount > 9 ? '9+' : '$unreadCount',
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: AppColors.onAccent,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SearchBar extends StatelessWidget {
  const _SearchBar({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
          AppSpacing.md, 4, AppSpacing.md, AppSpacing.sm),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          height: 48,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadius.pill),
            border: Border.all(color: AppColors.border),
          ),
          child: const Row(
            children: [
              Icon(Icons.search, size: 20, color: AppColors.textMuted),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Search area, project, landmark...',
                  style: TextStyle(fontSize: AppText.body, color: AppColors.textMuted),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RecentChips extends StatelessWidget {
  const _RecentChips();

  static const _localities = [
    'Bodakdev',
    'SG Highway',
    'Bopal',
    'Thaltej',
  ];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        itemCount: _localities.length,
        separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.sm),
        itemBuilder: (context, i) => GestureDetector(
          onTap: () => context.go('/search'),
          child: Container(
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppRadius.pill),
              border: Border.all(color: AppColors.border),
            ),
            child: Text(
              _localities[i],
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.text,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CarouselSection extends StatelessWidget {
  const _CarouselSection({required this.title, required this.items});

  final String title;
  final List<Property> items;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: title,
          onSeeAll: () => context.go('/search'),
        ),
        if (items.isEmpty)
          const SizedBox(
            height: 96,
            child: Center(
              child: Text(
                'Nothing here yet',
                style: TextStyle(fontSize: 13, color: AppColors.textMuted),
              ),
            ),
          )
        else
          SizedBox(
            height: 320,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding:
                  const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              itemCount: items.length,
              separatorBuilder: (_, __) =>
                  const SizedBox(width: AppSpacing.sm + 4),
              itemBuilder: (context, i) {
                final p = items[i];
                return SizedBox(
                  width: 300,
                  child: PropertyCard(
                    property: p,
                    onTap: () => context.push('/property/${p.id}'),
                  ),
                );
              },
            ),
          ),
      ],
    );
  }
}

class _SavedSearchRow extends StatelessWidget {
  const _SavedSearchRow({required this.matches, required this.onView});

  final int matches;
  final VoidCallback onView;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
          AppSpacing.md, AppSpacing.sm, AppSpacing.md, 4),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            const Icon(Icons.notifications_none,
                color: AppColors.primary2, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '$matches new match${matches == 1 ? '' : 'es'}',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.text,
                    ),
                  ),
                  const Text(
                    '"3 BHK < ₹2 Cr, Bodakdev"',
                    style: TextStyle(
                      fontSize: AppText.caption,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            TextButton(
              onPressed: onView,
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: const Text(
                'View',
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
    );
  }
}

class _LoadingSections extends StatelessWidget {
  const _LoadingSections();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(
              AppSpacing.md, AppSpacing.md, AppSpacing.md, AppSpacing.sm),
          child: SkeletonBox(width: 120, height: 16),
        ),
        SizedBox(
          height: 320,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding:
                const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            itemCount: 3,
            separatorBuilder: (_, __) =>
                const SizedBox(width: AppSpacing.sm + 4),
            itemBuilder: (context, i) =>
                const SizedBox(width: 300, child: SkeletonCard()),
          ),
        ),
      ],
    );
  }
}

class _ErrorBox extends StatelessWidget {
  const _ErrorBox({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          children: [
            const Text(
              "Couldn't load listings",
              style: TextStyle(
                fontSize: AppText.body,
                fontWeight: FontWeight.w600,
                color: AppColors.text,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            TextButton(onPressed: onRetry, child: const Text('Retry')),
          ],
        ),
      ),
    );
  }
}
