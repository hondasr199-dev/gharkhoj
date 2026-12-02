import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/data/demo_seeds.dart';
import '../domain/saved_search.dart';

/// Saved searches (wireframes S10). "New matches" counts stand in for the
/// `match_saved_searches` job until the backend lands (spec §5).
class SavedSearchesController extends Notifier<List<SavedSearch>> {
  @override
  List<SavedSearch> build() => seedSavedSearches();

  void toggleNotify(String id) {
    for (final s in state) {
      if (s.id == id) s.notify = !s.notify;
    }
    state = List.of(state);
  }

  void add(SavedSearch search) => state = [search, ...state];

  int get totalMatches =>
      state.fold<int>(0, (sum, s) => sum + s.newMatches);
}

final savedSearchesProvider =
    NotifierProvider<SavedSearchesController, List<SavedSearch>>(
        SavedSearchesController.new);
