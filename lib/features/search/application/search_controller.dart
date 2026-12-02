import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../property/application/property_providers.dart';
import '../../property/domain/property.dart';
import '../../property/domain/property_repository.dart';

class SearchState {
  const SearchState({
    required this.results,
    required this.total,
    required this.filters,
  });

  final List<Property> results;
  final int total;
  final SearchFilters filters;
}

/// Wireframes S06/S07/S08 — live search with debounced text queries.
///
/// [SearchFilters] is kept as a synchronous field so rapid interactions
/// (type + chip taps in the same second) can never race each other; only the
/// network/cache call is debounced (350 ms, spec §8.1 pattern).
class SearchController extends AsyncNotifier<SearchState> {
  Timer? _debounce;
  SearchFilters _filters = const SearchFilters();

  @override
  Future<SearchState> build() async {
    ref.onDispose(() => _debounce?.cancel());
    return _query(_filters);
  }

  void setQuery(String query) {
    _debounce?.cancel();
    _filters = _filters.withQuery(query);
    _debounce = Timer(const Duration(milliseconds: 300), _apply);
  }

  void setPurpose(Purpose purpose) {
    _debounce?.cancel();
    _filters = _filters.withPurpose(purpose);
    _apply();
  }

  void setPrice(num? min, num? max) {
    _debounce?.cancel();
    _filters = _filters.withPrice(min, max);
    _apply();
  }

  void setBeds(int? beds) {
    _debounce?.cancel();
    _filters = _filters.withBeds(beds);
    _apply();
  }

  void setTypes(Set<PropertyType> types) {
    _debounce?.cancel();
    _filters = _filters.withTypes(types);
    _apply();
  }

  Future<void> _apply() async {
    final filters = _filters;
    // Keep previous results visible while loading (spec §8.1).
    state = const AsyncLoading<SearchState>().copyWithPrevious(state);
    state = await AsyncValue.guard(() => _query(filters));
  }

  Future<SearchState> _query(SearchFilters filters) async {
    final repo = ref.read(propertyRepositoryProvider);
    final results = await repo.search(filters);
    final total = await repo.count(filters);
    return SearchState(results: results, total: total, filters: filters);
  }
}

final searchControllerProvider =
    AsyncNotifierProvider<SearchController, SearchState>(SearchController.new);
