// Integration tests for the club's most sensitive logic: invite quota,
// single-use, expiry, and the atomic join transaction.
//
// These run against the local Postgres. Bring it up and migrate first:
//   docker compose up -d
//   dart run scripts/migrate.dart
// (A seed is NOT required — each test provisions and cleans up its own data.)
import 'package:animais_api/src/db/database.dart';
import 'package:animais_api/src/repositories/config_repository.dart';
import 'package:animais_api/src/repositories/invite_repository.dart';
import 'package:animais_api/src/repositories/user_repository.dart';
import 'package:animais_api/src/services/api_exception.dart';
import 'package:animais_api/src/services/invite_service.dart';
import 'package:test/test.dart';

void main() {
  late Database db;
  final UserRepository users = const UserRepository();
  final InviteRepository invites = const InviteRepository();
  final ConfigRepository config = const ConfigRepository();
  late InviteService service;

  // Track rows we create so tearDown can remove only our test data.
  final List<String> createdUserIds = <String>[];

  setUpAll(() async {
    db = Database.instance;
    // Ensure the catalog rows the tests reference exist (idempotent).
    await db.query('''
      INSERT INTO animals (id, name, icon, max_capacity) VALUES
        ('jararaca', 'Jararaca', '🐍', NULL),
        ('capivara', 'Capivara', '🦫', NULL)
      ON CONFLICT (id) DO NOTHING
    ''');
    await db.query('''
      INSERT INTO states (id, name, icon, sort_order) VALUES
        ('na-manada', 'Na manada', '🐾', 5)
      ON CONFLICT (id) DO NOTHING
    ''');
    service = InviteService(db);
  });

  setUp(() {
    createdUserIds.clear();
  });

  tearDown(() async {
    for (final String id in createdUserIds) {
      await db.query('DELETE FROM invites WHERE inviter_id = @id',
          params: <String, dynamic>{'id': id});
      await db.query('DELETE FROM invites WHERE used_by = @id',
          params: <String, dynamic>{'id': id});
      // Break invited_by links so the FK doesn't block deletion regardless of
      // the order the founder/joiner pair is removed.
      await db.query('UPDATE users SET invited_by = NULL WHERE invited_by = @id',
          params: <String, dynamic>{'id': id});
    }
    for (final String id in createdUserIds) {
      await db.query('DELETE FROM users WHERE id = @id',
          params: <String, dynamic>{'id': id});
    }
  });

  tearDownAll(() async {
    await db.close();
  });

  // Creates a user with a unique member_number/phone and tracks it for cleanup.
  Future<String> makeUser({required String role}) async {
    final int n = await users.nextMemberNumber(db);
    final user = await users.create(
      db,
      memberNumber: n,
      phone: 'test-${DateTime.now().microsecondsSinceEpoch}-$n',
      animalId: 'capivara',
      animalName: 'Capivara',
      stateId: 'na-manada',
      avatarColorValue: 0xFF000000,
      role: role,
    );
    createdUserIds.add(user.id);
    return user.id;
  }

  Future<int> generate(String inviterId) async {
    final invite = await service.generate(
      inviterId: inviterId,
      betAnimalId: 'jararaca',
      betAnimalName: 'Jararaca',
      justification: 'porque sim',
    );
    expect(invite.token, isNotEmpty);
    return 1;
  }

  group('quota', () {
    test('founder is unlimited', () async {
      final String founder = await makeUser(role: 'founder');
      for (var i = 0; i < 12; i++) {
        await generate(founder);
      }
      final allowance = await service.remaining(founder);
      expect(allowance.unlimited, isTrue);
    });

    test('member is capped by member_invite_quota and then rejected', () async {
      await config.set(db, 'member_invite_quota', '2');
      final String member = await makeUser(role: 'member');

      // Quota of 2: two succeed.
      await generate(member);
      await generate(member);

      var allowance = await service.remaining(member);
      expect(allowance.unlimited, isFalse);
      expect(allowance.remaining, 0);

      // The third is rejected.
      expect(
        () => generate(member),
        throwsA(isA<ApiException>()
            .having((ApiException e) => e.code, 'code', 'quota_exhausted')),
      );
    });

    test('expiring an invite returns the quota slot', () async {
      await config.set(db, 'member_invite_quota', '1');
      final String member = await makeUser(role: 'member');

      final invite = await service.generate(
        inviterId: member,
        betAnimalId: 'jararaca',
        betAnimalName: 'Jararaca',
        justification: 'porque sim',
      );
      // Quota now exhausted.
      expect((await service.remaining(member)).remaining, 0);

      // Force the invite to expire; the slot should come back.
      await db.query(
        "UPDATE invites SET expires_at = now() - interval '1 day' "
        'WHERE token = @t',
        params: <String, dynamic>{'t': invite.token},
      );
      expect((await service.remaining(member)).remaining, 1);
    });
  });

  group('single-use', () {
    test('an invite can only be joined once', () async {
      final String founder = await makeUser(role: 'founder');
      final invite = await service.generate(
        inviterId: founder,
        betAnimalId: 'jararaca',
        betAnimalName: 'Jararaca',
        justification: 'porque sim',
      );

      final result = await service.join(
        token: invite.token,
        animalId: 'jararaca',
        animalName: 'Jararaca',
      );
      createdUserIds.add(result.user.id);
      expect(result.invite.status, 'used');

      expect(
        () => service.join(token: invite.token),
        throwsA(isA<ApiException>()
            .having((ApiException e) => e.code, 'code', 'used')),
      );
    });
  });

  group('expiry', () {
    test('joining an expired invite is rejected', () async {
      final String founder = await makeUser(role: 'founder');
      final invite = await service.generate(
        inviterId: founder,
        betAnimalId: 'jararaca',
        betAnimalName: 'Jararaca',
        justification: 'porque sim',
      );
      await db.query(
        "UPDATE invites SET expires_at = now() - interval '1 day' "
        'WHERE token = @t',
        params: <String, dynamic>{'t': invite.token},
      );

      final preview = await service.preview(invite.token);
      expect(preview!.invite.effectiveStatus, 'expired');

      expect(
        () => service.join(token: invite.token),
        throwsA(isA<ApiException>()
            .having((ApiException e) => e.code, 'code', 'expired')),
      );
    });
  });

  group('join transaction', () {
    test('creates the member, links invited_by, and marks the invite used',
        () async {
      final String founder = await makeUser(role: 'founder');
      final invite = await service.generate(
        inviterId: founder,
        betAnimalId: 'jararaca',
        betAnimalName: 'Jararaca',
        justification: 'porque sim',
      );

      final result = await service.join(
        token: invite.token,
        animalId: 'jararaca',
        animalName: 'Jararaca',
        realName: 'Joiner',
      );
      createdUserIds.add(result.user.id);

      // New member persisted with invited_by pointing at the founder.
      final created = await users.findById(db, result.user.id);
      expect(created, isNotNull);
      expect(created!.invitedBy, founder);
      expect(created.realName, 'Joiner');

      // Invite is consumed and attributed to the new member.
      final consumed = await invites.findByToken(db, invite.token);
      expect(consumed!.status, 'used');
      expect(consumed.usedBy, result.user.id);
    });
  });
}
