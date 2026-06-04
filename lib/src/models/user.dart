/// A member of the club. Mirrors the `users` table.
///
/// [toMemberJson] produces the roster shape the Flutter `Member` entity reads;
/// [currentUserId] flips `is_current_user` for the authenticated viewer.
class User {
  const User({
    required this.id,
    required this.memberNumber,
    required this.realName,
    required this.hasName,
    required this.animalId,
    required this.animalName,
    required this.stateId,
    required this.avatarColorValue,
    required this.pawCount,
    required this.role,
    this.phone,
    this.currentPhrase,
    this.invitedBy,
  });

  factory User.fromRow(Map<String, dynamic> row) => User(
        id: row['id'] as String,
        memberNumber: row['member_number'] as int,
        realName: row['real_name'] as String,
        hasName: row['has_name'] as bool,
        animalId: row['animal_id'] as String,
        animalName: row['animal_name'] as String,
        stateId: row['state_id'] as String,
        avatarColorValue: (row['avatar_color_value'] as int),
        pawCount: row['paw_count'] as int,
        role: row['role'] as String,
        phone: row['phone'] as String?,
        currentPhrase: row['current_phrase'] as String?,
        invitedBy: row['invited_by'] as String?,
      );

  final String id;
  final int memberNumber;
  final String realName;
  final bool hasName;
  final String animalId;
  final String animalName;
  final String stateId;
  final int avatarColorValue;
  final int pawCount;
  final String role;
  final String? phone;
  final String? currentPhrase;
  final String? invitedBy;

  bool get isFounder => role == 'founder';

  /// Roster JSON for the app's `Member` entity. [currentUserId] marks the
  /// viewer's own row so the UI can highlight it.
  Map<String, dynamic> toMemberJson({String? currentUserId}) =>
      <String, dynamic>{
        'id': id,
        'member_number': memberNumber,
        'real_name': realName,
        'has_name': hasName,
        'animal_id': animalId,
        'animal_name': animalName,
        'state_id': stateId,
        'current_phrase': currentPhrase,
        'avatar_color_value': avatarColorValue,
        'paw_count': pawCount,
        'is_current_user': currentUserId != null && currentUserId == id,
        'is_founder': isFounder,
      };
}
