import 'package:animais_api/src/db/database.dart';
import 'package:animais_api/src/middleware/auth.dart';
import 'package:animais_api/src/models/invite.dart';
import 'package:animais_api/src/services/invite_service.dart';
import 'package:animais_api/src/utils/responses.dart';
import 'package:dart_frog/dart_frog.dart';

/// GET /me/invites — the current user's invites and remaining allowance.
Future<Response> onRequest(RequestContext context) async {
  if (context.request.method != HttpMethod.get) {
    return jsonError(405, 'Method not allowed');
  }
  return guard(() async {
    final String userId = requireUserId(context);
    final result =
        await InviteService(context.read<Database>()).myInvites(userId);
    return jsonOk(<String, dynamic>{
      'remaining': result.unlimited ? null : result.remaining,
      'unlimited': result.unlimited,
      'invites': result.invites.map((Invite i) => i.toJson()).toList(),
    });
  });
}
