import 'package:animais_api/src/db/database.dart';
import 'package:animais_api/src/models/animal.dart';
import 'package:animais_api/src/models/animal_state.dart';
import 'package:animais_api/src/models/phrase.dart';
import 'package:animais_api/src/repositories/catalog_repository.dart';

/// The static catalogs: animals you can claim, moods you can carry, phrases.
class CatalogService {
  const CatalogService(
    this._db, {
    CatalogRepository catalog = const CatalogRepository(),
  }) : _catalog = catalog;

  final Database _db;
  final CatalogRepository _catalog;

  Future<List<Animal>> getAnimals() => _catalog.getAnimals(_db);
  Future<List<AnimalState>> getStates() => _catalog.getStates(_db);
  Future<List<Phrase>> getPhrases() => _catalog.getPhrases(_db);
}
