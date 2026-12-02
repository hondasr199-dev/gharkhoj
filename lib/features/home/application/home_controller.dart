import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../property/application/property_providers.dart';
import '../../property/domain/property.dart';
import '../../property/domain/property_repository.dart';

class HomeData {
  const HomeData({
    required this.purpose,
    required this.nearYou,
    required this.newToday,
    this.savedSearchMatches = 0,
  });

  final Purpose purpose;
  final List<Property> nearYou;
  final List<Property> newToday;
  final int savedSearchMatches;
}

/// Feed for wireframes S05: "Near you" + "New today" carousels + saved
/// search matches row. Buy/Rent segment switches [purpose].
class HomeController extends AsyncNotifier<HomeData> {
  @override
  Future<HomeData> build() {
    return _load(ref.watch(propertyRepositoryProvider), Purpose.sale);
  }

  Future<void> setPurpose(Purpose purpose) async {
    // Keep previous content visible while reloading (spec §8.1 pattern).
    state = const AsyncLoading<HomeData>().copyWithPrevious(state);
    state = await AsyncValue.guard(
      () => _load(ref.read(propertyRepositoryProvider), purpose),
    );
  }

  Future<void> refresh() async {
    final current = state.valueOrNull?.purpose ?? Purpose.sale;
    state = await AsyncValue.guard(
      () => _load(ref.read(propertyRepositoryProvider), current),
    );
  }

  Future<HomeData> _load(PropertyRepository repo, Purpose purpose) async {
    final results =
        await repo.search(SearchFilters(purpose: purpose), limit: 20);
    final byNewest = List<Property>.of(results)
      ..sort((a, b) => b.postedAt.compareTo(a.postedAt));
    return HomeData(
      purpose: purpose,
      // TODO: "Near you" should use PostGIS distance once the backend lands
      // (spec §4). Mock: newest-first slice.
      nearYou: results.take(6).toList(),
      newToday: byNewest.take(6).toList(),
      // TODO(sprint 3): count from saved_searches matches (spec §5).
      savedSearchMatches: 2,
    );
  }
}

final homeControllerProvider =
    AsyncNotifierProvider<HomeController, HomeData>(HomeController.new);
