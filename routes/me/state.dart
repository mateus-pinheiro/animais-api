import 'package:animais_api/src/db/database.dart';
import 'package:animais_api/src/middleware/auth.dart';
import 'package:animais_api/src/models/user.dart';
import 'package:animais_api/src/services/profile_service.dart';
import 'package:animais_api/src/utils/responses.dart';
import 'package:dart_frog/dart_frog.dart';

/// PUT /me/state — set the current user's estado animal.
Future<Response> onRequest(RequestContext context) async {
  if (context.request.method != HttpMethod.put) {
    return jsonError(405, 'Method not allowed');
  }
  return guard(() async {
    final String userId = requireUserId(context);
    final Map<String, dynamic> body = await readJsonBody(context);
    final String stateId = (body['state_id'] as String?)?.trim() ?? '';
    final User user = await ProfileService(context.read<Database>())
        .updateState(userId, stateId);
    return jsonOk(user.toMemberJson(currentUserId: userId));
  });
}
