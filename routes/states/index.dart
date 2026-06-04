import 'package:animais_api/src/db/database.dart';
import 'package:animais_api/src/models/animal_state.dart';
import 'package:animais_api/src/services/catalog_service.dart';
import 'package:animais_api/src/utils/responses.dart';
import 'package:dart_frog/dart_frog.dart';

/// GET /states — the full "estado animal" catalog, sorted.
Future<Response> onRequest(RequestContext context) async {
  if (context.request.method != HttpMethod.get) {
    return jsonError(405, 'Method not allowed');
  }
  return guard(() async {
    final List<AnimalState> states =
        await CatalogService(context.read<Database>()).getStates();
    return jsonOk(states.map((AnimalState s) => s.toJson()).toList());
  });
}
