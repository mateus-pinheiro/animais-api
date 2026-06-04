import 'package:animais_api/src/db/database.dart';

/// Key/value access to the `config` table (app-wide settings).
class ConfigRepository {
  const ConfigRepository();

  Future<String?> get(Querier q, String key) async {
    final List<Map<String, dynamic>> rows = await q.query(
      'SELECT value FROM config WHERE key = @key',
      params: <String, dynamic>{'key': key},
    );
    return rows.isEmpty ? null : rows.first['value'] as String;
  }

  Future<int> getInt(Querier q, String key, {required int fallback}) async {
    final String? raw = await get(q, key);
    return raw == null ? fallback : (int.tryParse(raw) ?? fallback);
  }

  Future<void> set(Querier q, String key, String value) async {
    await q.query(
      '''
      INSERT INTO config (key, value) VALUES (@key, @value)
      ON CONFLICT (key) DO UPDATE SET value = EXCLUDED.value
      ''',
      params: <String, dynamic>{'key': key, 'value': value},
    );
  }
}
