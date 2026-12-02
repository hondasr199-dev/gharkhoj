import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/mock_property_repository.dart';
import '../domain/property.dart';
import '../domain/property_repository.dart';

/// Single seam where the backend plugs in.
///
/// TODO(sprint 2): replace with `SupabasePropertyRepository` backed by the
/// `search_map` RPC + FTS query from spec §4. Nothing else in the app talks
/// to a datasource directly.
final propertyRepositoryProvider = Provider<PropertyRepository>((ref) {
  return MockPropertyRepository();
});

final propertyDetailProvider =
    FutureProvider.family<Property, String>((ref, id) async {
  final property = await ref.watch(propertyRepositoryProvider).byId(id);
  if (property == null) {
    throw StateError('Property $id not found');
  }
  return property;
});

final similarPropertiesProvider =
    FutureProvider.family<List<Property>, String>((ref, id) async {
  final repo = ref.watch(propertyRepositoryProvider);
  final base = await repo.byId(id);
  if (base == null) return const <Property>[];
  return repo.similar(base);
});
