/// An animal/codename available in the club. Mirrors the `animals` table and
/// the JSON shape the Flutter app's `CatalogModels.animalFromJson` expects.
class Animal {
  const Animal({
    required this.id,
    required this.name,
    this.icon,
    this.maxCapacity,
  });

  factory Animal.fromRow(Map<String, dynamic> row) => Animal(
        id: row['id'] as String,
        name: row['name'] as String,
        icon: row['icon'] as String?,
        maxCapacity: row['max_capacity'] as int?,
      );

  final String id;
  final String name;
  final String? icon;
  final int? maxCapacity;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'name': name,
        'icon': icon,
        'max_capacity': maxCapacity,
      };
}
