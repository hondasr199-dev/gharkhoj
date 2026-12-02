/// Domain model — mirrors the `properties` table in spec §4.
///
/// Starter note: plain immutable class on purpose so the app runs with zero
/// codegen. When the team adopts `freezed` + `json_serializable` (spec §2),
/// this file is replaced 1:1 — field names already match the DB columns.
enum Purpose { sale, rent }

enum ListingStatus {
  draft,
  pendingReview,
  active,
  underOffer,
  sold,
  rented,
  archived,
  rejected,
}

enum PropertyType {
  apartment,
  house,
  villa,
  townhouse,
  land,
  office,
  shop,
  warehouse,
}

enum Furnishing { none, semi, full }

class Property {
  const Property({
    required this.id,
    required this.purpose,
    required this.type,
    required this.status,
    required this.title,
    required this.description,
    required this.price,
    required this.postedAt,
    this.ownerId = '',
    this.agentId,
    this.rentPeriod,
    this.depositMonths,
    this.maintenance,
    this.furnishing,
    this.areaSqft,
    this.bedrooms,
    this.bathrooms,
    this.parking,
    this.yearBuilt,
    this.facing,
    this.amenities = const <String>[],
    this.society,
    this.address = '',
    this.locality = '',
    this.city = 'Ahmedabad',
    this.reraId,
    this.viewCount = 0,
    this.saveCount = 0,
    this.imageUrl,
  });

  final String id;
  final String ownerId;
  final String? agentId;
  final Purpose purpose;
  final PropertyType type;
  final ListingStatus status;
  final String title;
  final String description;

  /// Sale: total price. Rent: monthly rent. Indian grouping/shorthand lives
  /// in [Formatters] (core/utils/formatters.dart).
  final num price;

  final String? rentPeriod; // monthly | yearly
  final num? depositMonths; // rent: security deposit in months
  final num? maintenance; // rent: monthly maintenance
  final Furnishing? furnishing;

  /// Carpet area in sq ft — mandatory RERA disclosure (wireframes §1.3).
  final num? areaSqft;
  final int? bedrooms;
  final int? bathrooms;
  final int? parking;
  final int? yearBuilt;
  final String? facing;
  final List<String> amenities;
  final String? society;
  final String address;
  final String locality;
  final String city;

  /// Project RERA registration id (new projects) — shown verified on S09.
  final String? reraId;

  final DateTime postedAt;
  final int viewCount;
  final int saveCount;
  final String? imageUrl;
}
