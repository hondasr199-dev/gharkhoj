import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/data/favorites_provider.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/utils/time_ago.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/property_card.dart';
import '../../property/data/mock_properties.dart';
import '../application/saved_providers.dart';
import '../domain/saved_search.dart';

/// Wireframes S10 — Favorites & saved searches (two tabs).
class SavedScreen extends ConsumerWidget {
  const SavedScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Saved'),
          bottom: const TabBar(
            labelColor: AppColors.primary,
            unselectedLabelColor: AppColors.textMuted,
            indicatorColor: AppColors.primary,
            tabs: [Tab(text: 'Favorites'), Tab(text: 'Searches')],
          ),
        ),
        body: const TabBarView(
          children: [_FavoritesTab(), _SearchesTab()],
        ),
      ),
    );
  }
}

class _FavoritesTab extends ConsumerWidget {
  const _FavoritesTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favorites = ref.watch(favoritesProvider);
    final props = buildMockProperties()
        .where((p) => favorites.contains(p.id))
        .toList();

    if (props.isEmpty) {
      return const EmptyState(
        icon: Icons.favorite_border,
        title: 'No favorites yet',
        body: 'Tap the heart on any listing to save it here. Favorites work '
            'offline and sync later (S10).',
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(AppSpacing.md),
      itemCount: props.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, i) {
        final p = props[i];
        return PropertyCard(
          property: p,
          onTap: () => context.push('/property/${p.id}'),
        );
      },
    );
  }
}

class _SearchesTab extends ConsumerWidget {
  const _SearchesTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final searches = ref.watch(savedSearchesProvider);
    final controller = ref.read(savedSearchesProvider.notifier);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            children: [
              const Expanded(
                child: Text(
                  'Alerts run when new listings match. "New matches" counts '
                  'come from match_saved_searches (spec §5) — demo values here.',
                  style: TextStyle(fontSize: 12, color: AppColors.textMuted),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 88),
            itemCount: searches.length + 1,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, i) {
              if (i == searches.length) {
                return OutlinedButton.icon(
                  onPressed: () => _newSearchDialog(context, controller),
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('New saved search'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primary,
                    side: const BorderSide(color: AppColors.border),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                );
              }
              final s = searches[i];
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
                        Expanded(
                          child: Text(
                            '"${s.name}"',
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: AppColors.text,
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: () => controller.toggleNotify(s.id),
                          icon: Icon(
                            s.notify
                                ? Icons.notifications_active
                                : Icons.notifications_off_outlined,
                            size: 20,
                            color: s.notify
                                ? AppColors.primary2
                                : AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      '${s.newMatches} new match${s.newMatches == 1 ? '' : 'es'}'
                      ' · updated ${timeAgo(s.updatedAt)}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textMuted,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        TextButton(
                          onPressed: () => context.go('/search'),
                          style: TextButton.styleFrom(
                            padding: EdgeInsets.zero,
                            minimumSize: Size.zero,
                            tapTargetSize:
                                MaterialTapTargetSize.shrinkWrap,
                          ),
                          child: const Text(
                            'View results',
                            style: TextStyle(
                              fontSize: 13,
                              color: AppColors.primary2,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Future<void> _newSearchDialog(
    BuildContext context,
    SavedSearchesController controller,
  ) async {
    final nameController = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('New saved search'),
        content: TextField(
          controller: nameController,
          decoration: const InputDecoration(
            hintText: 'e.g. 2 BHK rent, Thaltej < Rs 30k',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () =>
                Navigator.of(ctx).pop(nameController.text.trim()),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (name != null && name.isNotEmpty) {
      controller.add(SavedSearch(
        id: 'ss${DateTime.now().millisecondsSinceEpoch}',
        name: name,
        notify: true,
        newMatches: 0,
        updatedAt: DateTime.now(),
      ));
    }
  }
}
