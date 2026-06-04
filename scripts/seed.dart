// Seeds the database with exactly the data the Flutter app ships mocked:
// the animal/state/phrase catalogs, the ~9 fixture members (founder #001),
// and the invite-flow invites. Idempotent: truncates then re-inserts.
//
// Usage: dart run scripts/seed.dart   (run after scripts/migrate.dart)
import 'dart:convert';
import 'dart:io';

import 'package:animais_api/src/utils/env.dart';
import 'package:postgres/postgres.dart';

// Fixed UUIDs so the seed is deterministic and re-runnable, and so invites can
// reference the founder reliably. Mirrors the app's m001..m009 ids.
String _uid(int n) => '00000000-0000-0000-0000-${n.toString().padLeft(12, '0')}';

// Brand accent palette (ARGB), matching the app's MemberFixtures.
const int _vermelhao = 0xFFE23A18;
const int _amarelo = 0xFFF4B000;
const int _rosa = 0xFFE11A6E;
const int _verde = 0xFF12894A;
const int _azul = 0xFF1C72B8;

/// The fixture roster, 1:1 with lib/features/member/data/member_fixtures.dart.
/// `phone` lets each member log in via OTP in dev. The founder's phone is the
/// documented dev login (see README).
final List<Map<String, dynamic>> _members = <Map<String, dynamic>>[
  <String, dynamic>{
    'id': _uid(1), 'member_number': 1, 'phone': '+5511999990001',
    'real_name': 'Matheus Alves', 'animal_id': 'lontra', 'animal_name': 'Lontra',
    'state_id': 'na-manada', 'avatar_color_value': _vermelhao, 'paw_count': 41,
    'role': 'founder',
  },
  <String, dynamic>{
    'id': _uid(2), 'member_number': 2, 'phone': '+5511999990002',
    'real_name': 'Mateus França', 'animal_id': 'dylon', 'animal_name': 'Dylon',
    'state_id': 'lascado', 'avatar_color_value': _amarelo, 'paw_count': 14,
    'role': 'member',
  },
  <String, dynamic>{
    'id': _uid(3), 'member_number': 3, 'phone': '+5511999990003',
    'real_name': 'Faene', 'animal_id': 'animala', 'animal_name': 'Animala',
    'state_id': 'no-cio', 'avatar_color_value': _rosa, 'paw_count': 23,
    'role': 'member',
  },
  <String, dynamic>{
    'id': _uid(4), 'member_number': 4, 'phone': '+5511999990004',
    'real_name': 'Alessandro', 'animal_id': 'animalzin', 'animal_name': 'Animalzin',
    'state_id': 'hibernando', 'avatar_color_value': _verde, 'paw_count': 8,
    'role': 'member',
  },
  <String, dynamic>{
    'id': _uid(5), 'member_number': 5, 'phone': '+5511999990005',
    'real_name': 'Bruno Sato', 'animal_id': 'ferrugem', 'animal_name': 'Ferrugem',
    'state_id': 'na-tocaia', 'avatar_color_value': _azul, 'paw_count': 9,
    'role': 'member',
  },
  <String, dynamic>{
    'id': _uid(6), 'member_number': 6, 'phone': '+5511999990006',
    'real_name': 'Carlos Mendes', 'animal_id': 'capivara', 'animal_name': 'Capivara',
    'state_id': 'moscando', 'avatar_color_value': _vermelhao, 'paw_count': 5,
    'role': 'member',
  },
  <String, dynamic>{
    'id': _uid(7), 'member_number': 7, 'phone': '+5511999990007',
    'real_name': 'Júlia Reis', 'animal_id': 'onca', 'animal_name': 'Onça',
    'state_id': 'predador', 'avatar_color_value': _rosa, 'paw_count': 31,
    'role': 'member',
  },
  <String, dynamic>{
    'id': _uid(8), 'member_number': 8, 'phone': '+5511999990008',
    'real_name': 'Pedro Lima', 'animal_id': 'jararaca', 'animal_name': 'Jararaca',
    'state_id': 'com-sangue-no-zoio', 'avatar_color_value': _verde, 'paw_count': 17,
    'role': 'member',
  },
  <String, dynamic>{
    'id': _uid(9), 'member_number': 9, 'phone': '+5511999990009',
    'real_name': 'Marina Costa', 'animal_id': 'gatao', 'animal_name': 'Gatão',
    'state_id': 'faminto', 'avatar_color_value': _azul, 'paw_count': 12,
    'role': 'member',
  },
];

Future<void> main() async {
  final Connection conn = await Connection.open(
    Endpoint(
      host: Env.dbHost,
      port: Env.dbPort,
      database: Env.dbName,
      username: Env.dbUser,
      password: Env.dbPassword,
    ),
    settings: const ConnectionSettings(sslMode: SslMode.disable),
  );

  try {
    await conn.runTx((TxSession tx) async {
      stdout.writeln('Clearing existing data ...');
      await tx.execute(
        'TRUNCATE invites, users, config, phrases, states, animals '
        'RESTART IDENTITY CASCADE',
      );

      await _seedCatalog(tx, 'animals', _loadJson('animals-seed.json'),
          (Map<String, dynamic> a) => <String, dynamic>{
                'id': a['id'],
                'name': a['name'],
                'icon': a['icon'],
                'max_capacity': a['max_capacity'],
              });
      stdout.writeln('  animals seeded');

      await _insertStates(tx, _loadJson('states-seed.json'));
      stdout.writeln('  states seeded');

      await _insertPhrases(tx, _loadJson('phrases-seed.json'));
      stdout.writeln('  phrases seeded');

      // App config: loose_count matches the app's invite-flow counter (23);
      // member_invite_quota caps non-founder members.
      await tx.execute(
        Sql.named('INSERT INTO config (key, value) VALUES '
            "('loose_count', '23'), ('member_invite_quota', '5')"),
      );
      stdout.writeln('  config seeded');

      for (final Map<String, dynamic> m in _members) {
        await tx.execute(
          Sql.named('''
          INSERT INTO users (
            id, member_number, phone, real_name, has_name, animal_id,
            animal_name, state_id, avatar_color_value, paw_count, role
          ) VALUES (
            @id, @member_number, @phone, @real_name, TRUE, @animal_id,
            @animal_name, @state_id, @avatar_color_value, @paw_count, @role
          )
          '''),
          parameters: m,
        );
      }
      stdout.writeln('  ${_members.length} members seeded');

      await _seedInvites(tx);
      stdout.writeln('  invites seeded');
    });
    stdout.writeln('Seed complete.');
  } finally {
    await conn.close();
  }
}

List<Map<String, dynamic>> _loadJson(String name) {
  final String raw = File('seeds/$name').readAsStringSync();
  return (jsonDecode(raw) as List<dynamic>)
      .cast<Map<String, dynamic>>()
      .toList();
}

Future<void> _seedCatalog(
  TxSession tx,
  String table,
  List<Map<String, dynamic>> rows,
  Map<String, dynamic> Function(Map<String, dynamic>) toParams,
) async {
  for (final Map<String, dynamic> row in rows) {
    await tx.execute(
      Sql.named(
        'INSERT INTO animals (id, name, icon, max_capacity) '
        'VALUES (@id, @name, @icon, @max_capacity)',
      ),
      parameters: toParams(row),
    );
  }
}

Future<void> _insertStates(TxSession tx, List<Map<String, dynamic>> rows) async {
  for (final Map<String, dynamic> r in rows) {
    await tx.execute(
      Sql.named('INSERT INTO states (id, name, icon, sort_order) '
          'VALUES (@id, @name, @icon, @sort_order)'),
      parameters: <String, dynamic>{
        'id': r['id'],
        'name': r['name'],
        'icon': r['icon'],
        'sort_order': r['sort_order'],
      },
    );
  }
}

Future<void> _insertPhrases(TxSession tx, List<Map<String, dynamic>> rows) async {
  for (final Map<String, dynamic> r in rows) {
    await tx.execute(
      Sql.named('INSERT INTO phrases (id, text, sort_order) '
          'VALUES (@id, @text, @sort_order)'),
      parameters: <String, dynamic>{
        'id': r['id'],
        'text': r['text'],
        'sort_order': r['sort_order'],
      },
    );
  }
}

/// The invite-flow invites, all from the founder, betting "Jararaca".
/// - demo:    pending happy path (matches the app's MockInviteRepository)
/// - expired: pending but past due, so it resolves to `expired`
/// - used:    already redeemed (used_by = member #002)
Future<void> _seedInvites(TxSession tx) async {
  const String justification = 'Porque você acorda mordendo.';
  final DateTime now = DateTime.now().toUtc();

  Future<void> insert(
    String token,
    String status,
    DateTime expiresAt, {
    String? usedBy,
    DateTime? usedAt,
  }) {
    return tx.execute(
      Sql.named('''
      INSERT INTO invites (
        token, inviter_id, bet_animal_id, bet_animal_name, justification,
        status, used_by, used_at, expires_at
      ) VALUES (
        @token, @inviter_id, 'jararaca', 'Jararaca', @justification,
        @status, @used_by, @used_at, @expires_at
      )
      '''),
      parameters: <String, dynamic>{
        'token': token,
        'inviter_id': _uid(1),
        'justification': justification,
        'status': status,
        'used_by': usedBy,
        'used_at': usedAt,
        'expires_at': expiresAt,
      },
    );
  }

  await insert('demo', 'pending', now.add(const Duration(days: 7)));
  await insert('expired', 'expired', now.subtract(const Duration(days: 1)));
  await insert(
    'used',
    'used',
    now.add(const Duration(days: 7)),
    usedBy: _uid(2),
    usedAt: now.subtract(const Duration(days: 2)),
  );
}
