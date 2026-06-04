import 'package:animais_api/src/db/database.dart';
import 'package:animais_api/src/models/animal.dart';
import 'package:animais_api/src/services/catalog_service.dart';
import 'package:animais_api/src/utils/responses.dart';
import 'package:dart_frog/dart_frog.dart';

/// GET /animals — the full animal catalog.
Future<Response> onRequest(RequestContext context) async {
  if (context.request.method != HttpMethod.get) {
    return jsonError(405, 'Method not allowed');
  }
  return guard(() async {
    final List<Animal> animals =
        await CatalogService(context.read<Database>()).getAnimals();
    return jsonOk(animals.map((Animal a) => a.toJson()).toList());
  });
}
