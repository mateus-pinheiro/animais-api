import 'package:animais_api/src/db/database.dart';
import 'package:animais_api/src/models/user.dart';
import 'package:animais_api/src/repositories/user_repository.dart';

/// Read access to the whole bestiary roster.
class MemberService {
  const MemberService(
    this._db, {
    UserRepository users = const UserRepository(),
  }) : _users = users;

  final Database _db;
  final UserRepository _users;

  Future<List<User>> listMembers() => _users.listAll(_db);

  Future<User?> getMember(String id) => _users.findById(_db, id);
}
