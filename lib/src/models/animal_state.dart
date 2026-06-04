/// An "estado animal" (mood tag). Mirrors the `states` table and the JSON the
/// app's `CatalogModels.stateFromJson` expects.
class AnimalState {
  const AnimalState({
    required this.id,
    required this.name,
    required this.icon,
    required this.sortOrder,
  });

  factory AnimalState.fromRow(Map<String, dynamic> row) => AnimalState(
        id: row['id'] as String,
        name: row['name'] as String,
        icon: row['icon'] as String,
        sortOrder: row['sort_order'] as int,
      );

  final String id;
  final String name;
  final String icon;
  final int sortOrder;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'name': name,
        'icon': icon,
        'sort_order': sortOrder,
      };
}
