import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Favorites live in one place so every heart (home, search, detail gallery,
/// S10 list) stays in sync. Demo: pre-seeded with two saved homes; in
/// sprint 3 this becomes a Drift-backed local-first store with a sync queue
/// (spec §8.3, wireframes S10 note 1).
class FavoritesController extends Notifier<Set<String>> {
  @override
  Set<String> build() => <String>{'p3', 'p5'};

  void toggle(String propertyId) {
    final next = <String>{...state};
    if (!next.remove(propertyId)) next.add(propertyId);
    state = next;
  }

  bool isFavorite(String propertyId) => state.contains(propertyId);
}

final favoritesProvider =
    NotifierProvider<FavoritesController, Set<String>>(FavoritesController.new);
