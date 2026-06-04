/// An invite link and the "bet" the inviter placed on which animal you are.
/// Mirrors the `invites` table.
class Invite {
  const Invite({
    required this.id,
    required this.token,
    required this.inviterId,
    required this.betAnimalId,
    required this.betAnimalName,
    required this.justification,
    required this.status,
    required this.expiresAt,
    this.usedBy,
    this.usedAt,
  });

  factory Invite.fromRow(Map<String, dynamic> row) => Invite(
        id: row['id'] as String,
        token: row['token'] as String,
        inviterId: row['inviter_id'] as String,
        betAnimalId: row['bet_animal_id'] as String,
        betAnimalName: row['bet_animal_name'] as String,
        justification: row['justification'] as String,
        status: row['status'] as String,
        expiresAt: row['expires_at'] as DateTime,
        usedBy: row['used_by'] as String?,
        usedAt: row['used_at'] as DateTime?,
      );

  final String id;
  final String token;
  final String inviterId;
  final String betAnimalId;
  final String betAnimalName;
  final String justification;
  final String status; // pending | used | expired
  final DateTime expiresAt;
  final String? usedBy;
  final DateTime? usedAt;

  bool get isExpired =>
      status == 'expired' || DateTime.now().toUtc().isAfter(expiresAt.toUtc());

  /// The effective status, accounting for time-based expiry of pending invites.
  String get effectiveStatus {
    if (status == 'used') return 'used';
    if (isExpired) return 'expired';
    return 'pending';
  }

  /// JSON for listing a user's own invites (`GET /me/invites`).
  Map<String, dynamic> toJson() => <String, dynamic>{
        'token': token,
        'status': effectiveStatus,
        'bet_animal_id': betAnimalId,
        'bet_animal_name': betAnimalName,
        'justification': justification,
        'expires_at': expiresAt.toUtc().toIso8601String(),
        'used_by': usedBy,
        'used_at': usedAt?.toUtc().toIso8601String(),
      };
}
