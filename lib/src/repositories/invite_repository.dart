import 'package:animais_api/src/db/database.dart';
import 'package:animais_api/src/models/invite.dart';

/// SQL data access for the `invites` table.
class InviteRepository {
  const InviteRepository();

  Future<Invite?> findByToken(Querier q, String token) async {
    final List<Map<String, dynamic>> rows = await q.query(
      'SELECT * FROM invites WHERE token = @token',
      params: <String, dynamic>{'token': token},
    );
    return rows.isEmpty ? null : Invite.fromRow(rows.first);
  }

  Future<List<Invite>> listByInviter(Querier q, String inviterId) async {
    final List<Map<String, dynamic>> rows = await q.query(
      'SELECT * FROM invites WHERE inviter_id = @id ORDER BY created_at DESC',
      params: <String, dynamic>{'id': inviterId},
    );
    return rows.map(Invite.fromRow).toList();
  }

  /// Count invites that count against [inviterId]'s quota. Generating consumes
  /// a slot; accepting (used) keeps it spent; expiring returns it — so expired
  /// invites are excluded here.
  Future<int> countActiveByInviter(Querier q, String inviterId) async {
    final List<Map<String, dynamic>> rows = await q.query(
      '''
      SELECT COUNT(*)::int AS n FROM invites
      WHERE inviter_id = @id
        AND (status = 'used' OR (status = 'pending' AND expires_at > now()))
      ''',
      params: <String, dynamic>{'id': inviterId},
    );
    return rows.first['n'] as int;
  }

  Future<Invite> create(
    Querier q, {
    required String token,
    required String inviterId,
    required String betAnimalId,
    required String betAnimalName,
    required String justification,
    required DateTime expiresAt,
  }) async {
    final List<Map<String, dynamic>> rows = await q.query(
      '''
      INSERT INTO invites (
        token, inviter_id, bet_animal_id, bet_animal_name, justification,
        status, expires_at
      ) VALUES (
        @token, @inviter_id, @bet_animal_id, @bet_animal_name, @justification,
        'pending', @expires_at
      ) RETURNING *
      ''',
      params: <String, dynamic>{
        'token': token,
        'inviter_id': inviterId,
        'bet_animal_id': betAnimalId,
        'bet_animal_name': betAnimalName,
        'justification': justification,
        'expires_at': expiresAt.toUtc(),
      },
    );
    return Invite.fromRow(rows.first);
  }

  /// Mark an invite consumed by [usedBy]. Guarded on `status = 'pending'` so a
  /// concurrent join can't double-spend; returns null if nothing was updated.
  Future<Invite?> markUsed(
    Querier q, {
    required String token,
    required String usedBy,
  }) async {
    final List<Map<String, dynamic>> rows = await q.query(
      '''
      UPDATE invites
      SET status = 'used', used_by = @used_by, used_at = now()
      WHERE token = @token AND status = 'pending' AND expires_at > now()
      RETURNING *
      ''',
      params: <String, dynamic>{'token': token, 'used_by': usedBy},
    );
    return rows.isEmpty ? null : Invite.fromRow(rows.first);
  }

  /// Flip any pending-but-past-due invites to `expired`. Returns the count.
  Future<int> expireStale(Querier q) async {
    final List<Map<String, dynamic>> rows = await q.query(
      '''
      UPDATE invites SET status = 'expired'
      WHERE status = 'pending' AND expires_at <= now()
      RETURNING id
      ''',
    );
    return rows.length;
  }
}
