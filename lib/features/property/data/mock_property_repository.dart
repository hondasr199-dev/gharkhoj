import '../domain/property.dart';
import '../domain/property_repository.dart';
import 'mock_properties.dart';

/// In-memory implementation with artificial latency so skeletons, loading
/// states and debouncing are visible while developing UI (spec §8.3 offline
/// strategy lands on Drift in sprint 2–3).
class MockPropertyRepository implements PropertyRepository {
  static const Duration _searchDelay = Duration(milliseconds: 350);
  static const Duration _fetchDelay = Duration(milliseconds: 200);

  List<Property>? _cache;

  List<Property> get _all => _cache ??= buildMockProperties();

  @override
  Future<List<Property>> search(
    SearchFilters filters, {
    int offset = 0,
    int limit = 20,
  }) async {
    await Future<void>.delayed(_searchDelay);
    return _filter(filters).skip(offset).take(limit).toList();
  }

  @override
  Future<int> count(SearchFilters filters) async {
    await Future<void>.delayed(const Duration(milliseconds: 175));
    return _filter(filters).length;
  }

  @override
  Future<Property?> byId(String id) async {
    await Future<void>.delayed(_fetchDelay);
    for (final p in _all) {
      if (p.id == id) return p;
    }
    return null;
  }

  @override
  Future<List<Property>> similar(Property property, {int limit = 6}) async {
    await Future<void>.delayed(_fetchDelay);
    return _all
        .where((p) =>
            p.id != property.id &&
            p.purpose == property.purpose &&
            (p.locality == property.locality || p.type == property.type))
        .take(limit)
        .toList();
  }

  List<Property> _filter(SearchFilters f) {
    var items = _all.where(
      (p) => p.status == ListingStatus.active && p.purpose == f.purpose,
    );

    final q = f.query.trim().toLowerCase();
    if (q.isNotEmpty) {
      // Client-side stand-in for the Postgres FTS index (spec §4).
      items = items.where((p) =>
          p.title.toLowerCase().contains(q) ||
          p.locality.toLowerCase().contains(q) ||
          p.address.toLowerCase().contains(q) ||
          (p.society?.toLowerCase().contains(q) ?? false));
    }

    if (f.priceMin != null) {
      items = items.where((p) => p.price >= f.priceMin!);
    }
    if (f.priceMax != null) {
      items = items.where((p) => p.price <= f.priceMax!);
    }
    if (f.bedsMin != null) {
      items = items.where((p) => (p.bedrooms ?? 0) >= f.bedsMin!);
    }
    if (f.types.isNotEmpty) {
      items = items.where((p) => f.types.contains(p.type));
    }

    final sorted = items.toList()
      ..sort((a, b) => b.postedAt.compareTo(a.postedAt));
    return sorted;
  }
}
