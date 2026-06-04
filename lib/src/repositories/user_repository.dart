import 'package:animais_api/src/db/database.dart';
import 'package:animais_api/src/models/user.dart';

/// SQL data access for the `users` table.
class UserRepository {
  const UserRepository();

  Future<User?> findById(Querier q, String id) async {
    final List<Map<String, dynamic>> rows = await q.query(
      'SELECT * FROM users WHERE id = @id',
      params: <String, dynamic>{'id': id},
    );
    return rows.isEmpty ? null : User.fromRow(rows.first);
  }

  Future<User?> findByPhone(Querier q, String phone) async {
    final List<Map<String, dynamic>> rows = await q.query(
      'SELECT * FROM users WHERE phone = @phone',
      params: <String, dynamic>{'phone': phone},
    );
    return rows.isEmpty ? null : User.fromRow(rows.first);
  }

  Future<List<User>> listAll(Querier q) async {
    final List<Map<String, dynamic>> rows =
        await q.query('SELECT * FROM users ORDER BY member_number');
    return rows.map(User.fromRow).toList();
  }

  /// Next free member number (max + 1), defaulting to 1 on an empty table.
  Future<int> nextMemberNumber(Querier q) async {
    final List<Map<String, dynamic>> rows = await q.query(
      'SELECT COALESCE(MAX(member_number), 0) + 1 AS next FROM users',
    );
    return rows.first['next'] as int;
  }

  /// Insert a new user, returning the created row.
  Future<User> create(
    Querier q, {
    required int memberNumber,
    required String animalId,
    required String animalName,
    required String stateId,
    required int avatarColorValue,
    String? phone,
    String realName = '',
    bool hasName = false,
    int pawCount = 0,
    String role = 'member',
    String? invitedBy,
  }) async {
    final List<Map<String, dynamic>> rows = await q.query(
      '''
      INSERT INTO users (
        member_number, phone, real_name, has_name, animal_id, animal_name,
        state_id, avatar_color_value, paw_count, role, invited_by
      ) VALUES (
        @member_number, @phone, @real_name, @has_name, @animal_id, @animal_name,
        @state_id, @avatar_color_value, @paw_count, @role, @invited_by
      ) RETURNING *
      ''',
      params: <String, dynamic>{
        'member_number': memberNumber,
        'phone': phone,
        'real_name': realName,
        'has_name': hasName,
        'animal_id': animalId,
        'animal_name': animalName,
        'state_id': stateId,
        'avatar_color_value': avatarColorValue,
        'paw_count': pawCount,
        'role': role,
        'invited_by': invitedBy,
      },
    );
    return User.fromRow(rows.first);
  }

  Future<User> updateName(Querier q, String id, String name) async {
    final List<Map<String, dynamic>> rows = await q.query(
      '''
      UPDATE users SET real_name = @name, has_name = TRUE
      WHERE id = @id RETURNING *
      ''',
      params: <String, dynamic>{'id': id, 'name': name},
    );
    return User.fromRow(rows.first);
  }

  Future<User> updateState(Querier q, String id, String stateId) async {
    final List<Map<String, dynamic>> rows = await q.query(
      'UPDATE users SET state_id = @state_id WHERE id = @id RETURNING *',
      params: <String, dynamic>{'id': id, 'state_id': stateId},
    );
    return User.fromRow(rows.first);
  }

  Future<User> updatePhrase(Querier q, String id, String? phrase) async {
    final List<Map<String, dynamic>> rows = await q.query(
      'UPDATE users SET current_phrase = @phrase WHERE id = @id RETURNING *',
      params: <String, dynamic>{'id': id, 'phrase': phrase},
    );
    return User.fromRow(rows.first);
  }

  Future<User> updateAnimal(
    Querier q,
    String id, {
    required String animalId,
    required String animalName,
  }) async {
    final List<Map<String, dynamic>> rows = await q.query(
      '''
      UPDATE users SET animal_id = @animal_id, animal_name = @animal_name
      WHERE id = @id RETURNING *
      ''',
      params: <String, dynamic>{
        'id': id,
        'animal_id': animalId,
        'animal_name': animalName,
      },
    );
    return User.fromRow(rows.first);
  }
}
