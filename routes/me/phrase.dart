import 'package:animais_api/src/db/database.dart';
import 'package:animais_api/src/middleware/auth.dart';
import 'package:animais_api/src/models/user.dart';
import 'package:animais_api/src/services/profile_service.dart';
import 'package:animais_api/src/utils/responses.dart';
import 'package:dart_frog/dart_frog.dart';

/// PUT /me/phrase — set or clear the current user's carried phrase.
Future<Response> onRequest(RequestContext context) async {
  if (context.request.method != HttpMethod.put) {
    return jsonError(405, 'Method not allowed');
  }
  return guard(() async {
    final String userId = requireUserId(context);
    final Map<String, dynamic> body = await readJsonBody(context);
    final String? phrase = body['phrase'] as String?;
    final User user = await ProfileService(context.read<Database>())
        .updatePhrase(userId, phrase);
    return jsonOk(user.toMemberJson(currentUserId: userId));
  });
}
