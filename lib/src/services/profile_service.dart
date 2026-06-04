import 'package:animais_api/src/db/database.dart';
import 'package:animais_api/src/models/user.dart';
import 'package:animais_api/src/repositories/catalog_repository.dart';
import 'package:animais_api/src/repositories/user_repository.dart';
import 'package:animais_api/src/services/api_exception.dart';

/// The current user's own membership: read it and mutate the bits they control
/// (name, estado animal, phrase, animal).
class ProfileService {
  const ProfileService(
    this._db, {
    UserRepository users = const UserRepository(),
    CatalogRepository catalog = const CatalogRepository(),
  })  : _users = users,
        _catalog = catalog;

  final Database _db;
  final UserRepository _users;
  final CatalogRepository _catalog;

  Future<User> getCurrentMember(String userId) async {
    final User? user = await _users.findById(_db, userId);
    if (user == null) throw ApiException.unauthorized();
    return user;
  }

  Future<User> updateName(String userId, String name) async {
    if (name.trim().isEmpty) {
      throw ApiException.badRequest('name is required');
    }
    return _users.updateName(_db, userId, name.trim());
  }

  Future<User> updateState(String userId, String stateId) async {
    final List<Map<String, dynamic>> exists = await _db.query(
      'SELECT 1 FROM states WHERE id = @id',
      params: <String, dynamic>{'id': stateId},
    );
    if (exists.isEmpty) {
      throw ApiException.badRequest('Unknown state: $stateId');
    }
    return _users.updateState(_db, userId, stateId);
  }

  /// Set or clear the current phrase. Pass null to clear.
  Future<User> updatePhrase(String userId, String? phrase) async {
    final String? value =
        (phrase != null && phrase.trim().isEmpty) ? null : phrase?.trim();
    return _users.updatePhrase(_db, userId, value);
  }

  Future<User> updateAnimal(
    String userId, {
    required String animalId,
    required String animalName,
  }) async {
    if (!await _catalog.animalExists(_db, animalId)) {
      throw ApiException.badRequest('Unknown animal: $animalId');
    }
    return _users.updateAnimal(
      _db,
      userId,
      animalId: animalId,
      animalName: animalName,
    );
  }
}
