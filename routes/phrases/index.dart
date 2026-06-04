import 'package:animais_api/src/db/database.dart';
import 'package:animais_api/src/models/phrase.dart';
import 'package:animais_api/src/services/catalog_service.dart';
import 'package:animais_api/src/utils/responses.dart';
import 'package:dart_frog/dart_frog.dart';

/// GET /phrases — the catalog of carryable phrases, sorted.
Future<Response> onRequest(RequestContext context) async {
  if (context.request.method != HttpMethod.get) {
    return jsonError(405, 'Method not allowed');
  }
  return guard(() async {
    final List<Phrase> phrases =
        await CatalogService(context.read<Database>()).getPhrases();
    return jsonOk(phrases.map((Phrase p) => p.toJson()).toList());
  });
}
