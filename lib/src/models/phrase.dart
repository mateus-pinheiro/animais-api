/// A reusable phrase a member can carry (`users.current_phrase`).
class Phrase {
  const Phrase({
    required this.id,
    required this.text,
    required this.sortOrder,
  });

  factory Phrase.fromRow(Map<String, dynamic> row) => Phrase(
        id: row['id'] as String,
        text: row['text'] as String,
        sortOrder: row['sort_order'] as int,
      );

  final String id;
  final String text;
  final int sortOrder;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'text': text,
        'sort_order': sortOrder,
      };
}
