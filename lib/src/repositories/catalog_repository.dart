import 'package:animais_api/src/db/database.dart';
import 'package:animais_api/src/models/animal.dart';
import 'package:animais_api/src/models/animal_state.dart';
import 'package:animais_api/src/models/phrase.dart';

/// Read access to the static catalogs: animals, states, phrases.
class CatalogRepository {
  const CatalogRepository();

  Future<List<Animal>> getAnimals(Querier q) async {
    final List<Map<String, dynamic>> rows =
        await q.query('SELECT * FROM animals ORDER BY name');
    return rows.map(Animal.fromRow).toList();
  }

  Future<bool> animalExists(Querier q, String id) async {
    final List<Map<String, dynamic>> rows = await q.query(
      'SELECT 1 FROM animals WHERE id = @id',
      params: <String, dynamic>{'id': id},
    );
    return rows.isNotEmpty;
  }

  Future<List<AnimalState>> getStates(Querier q) async {
    final List<Map<String, dynamic>> rows =
        await q.query('SELECT * FROM states ORDER BY sort_order');
    return rows.map(AnimalState.fromRow).toList();
  }

  Future<List<Phrase>> getPhrases(Querier q) async {
    final List<Map<String, dynamic>> rows =
        await q.query('SELECT * FROM phrases ORDER BY sort_order');
    return rows.map(Phrase.fromRow).toList();
  }
}
