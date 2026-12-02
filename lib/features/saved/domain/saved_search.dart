/// Saved searches (wireframes S10, spec §4 `saved_searches`).

class SavedSearch {
  SavedSearch({
    required this.id,
    required this.name,
    required this.notify,
    required this.newMatches,
    required this.updatedAt,
  });

  final String id;
  String name;
  bool notify;
  int newMatches;
  DateTime updatedAt;
}
