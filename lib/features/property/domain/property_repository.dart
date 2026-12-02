import 'property.dart';

/// Filter set shared by live search and (later) saved searches —
/// serializes 1:1 to the `saved_searches.filters` jsonb column (spec §4,
/// wireframes S08 note 3).
///
/// No `copyWith`: every mutation builds a fresh instance so a filter can
/// always be *cleared* back to null (copyWith sentinel bugs avoided).
class SearchFilters {
  const SearchFilters({
    this.purpose = Purpose.sale,
    this.query = '',
    this.priceMin,
    this.priceMax,
    this.bedsMin,
    this.types = const <PropertyType>{},
  });

  final Purpose purpose;
  final String query;
  final num? priceMin;
  final num? priceMax;
  final int? bedsMin;
  final Set<PropertyType> types;

  SearchFilters withQuery(String q) => SearchFilters(
        purpose: purpose,
        query: q,
        priceMin: priceMin,
        priceMax: priceMax,
        bedsMin: bedsMin,
        types: types,
      );

  SearchFilters withPurpose(Purpose p) => SearchFilters(
        purpose: p,
        query: query,
        priceMin: priceMin,
        priceMax: priceMax,
        bedsMin: bedsMin,
        types: types,
      );

  SearchFilters withPrice(num? min, num? max) => SearchFilters(
        purpose: purpose,
        query: query,
        priceMin: min,
        priceMax: max,
        bedsMin: bedsMin,
        types: types,
      );

  SearchFilters withBeds(int? beds) => SearchFilters(
        purpose: purpose,
        query: query,
        priceMin: priceMin,
        priceMax: priceMax,
        bedsMin: beds,
        types: types,
      );

  SearchFilters withTypes(Set<PropertyType> t) => SearchFilters(
        purpose: purpose,
        query: query,
        priceMin: priceMin,
        priceMax: priceMax,
        bedsMin: bedsMin,
        types: t,
      );

  /// Human-readable summary for filter chips (wireframes S06 note 2).
  String priceLabel() {
    if (priceMin == null && priceMax == null) return 'Price';
    String fmt(num v) =>
        purpose == Purpose.rent ? '₹${v.round()}' : _short(v);
    if (priceMin != null && priceMax != null) {
      return '${fmt(priceMin!)}–${fmt(priceMax!)}';
    }
    if (priceMin != null) return '≥ ${fmt(priceMin!)}';
    return '≤ ${fmt(priceMax!)}';
  }

  static String _short(num v) {
    if (v >= 10000000) {
      final cr = (v / 10000000).toStringAsFixed(2).replaceFirst(RegExp(r'\.?0+$'), '');
      return '₹$cr Cr';
    }
    if (v >= 100000) {
      final l = (v / 100000).toStringAsFixed(1).replaceFirst(RegExp(r'\.?0+$'), '');
      return '₹$l L';
    }
    return '₹$v';
  }
}

abstract class PropertyRepository {
  Future<List<Property>> search(SearchFilters filters,
      {int offset = 0, int limit = 20});

  Future<int> count(SearchFilters filters);

  Future<Property?> byId(String id);

  Future<List<Property>> similar(Property property, {int limit = 6});
}
