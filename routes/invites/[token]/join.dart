import 'package:animais_api/src/db/database.dart';
import 'package:animais_api/src/services/invite_service.dart';
import 'package:animais_api/src/utils/jwt.dart';
import 'package:animais_api/src/utils/responses.dart';
import 'package:dart_frog/dart_frog.dart';

/// POST /invites/:token/join — atomically redeem an invite, creating the new
/// member and returning a session JWT for them.
Future<Response> onRequest(RequestContext context, String token) async {
  if (context.request.method != HttpMethod.post) {
    return jsonError(405, 'Method not allowed');
  }
  return guard(() async {
    final Map<String, dynamic> body = await readJsonBody(context);
    final result = await InviteService(context.read<Database>()).join(
      token: token,
      animalId: (body['animal_id'] as String?)?.trim(),
      animalName: (body['animal_name'] as String?)?.trim(),
      realName: (body['real_name'] as String?)?.trim(),
      phone: (body['phone'] as String?)?.trim(),
    );
    return jsonOk(
      <String, dynamic>{
        'token': Jwt.issue(result.user.id),
        'user': result.user.toMemberJson(currentUserId: result.user.id),
      },
      statusCode: 201,
    );
  });
}
