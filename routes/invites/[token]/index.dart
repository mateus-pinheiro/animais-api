import 'package:animais_api/src/db/database.dart';
import 'package:animais_api/src/services/api_exception.dart';
import 'package:animais_api/src/services/invite_service.dart';
import 'package:animais_api/src/utils/responses.dart';
import 'package:dart_frog/dart_frog.dart';

/// GET /invites/:token — preview an invite without consuming it.
/// 404 when the token doesn't exist (the app maps that to `invalid`).
Future<Response> onRequest(RequestContext context, String token) async {
  if (context.request.method != HttpMethod.get) {
    return jsonError(405, 'Method not allowed');
  }
  return guard(() async {
    final preview =
        await InviteService(context.read<Database>()).preview(token);
    if (preview == null) {
      throw ApiException.notFound('Invite not found');
    }
    return jsonOk(<String, dynamic>{
      'token': preview.invite.token,
      'status': preview.invite.effectiveStatus,
      'inviter_name': preview.inviterName,
      'bet_animal_id': preview.invite.betAnimalId,
      'bet_animal_name': preview.invite.betAnimalName,
      'justification': preview.invite.justification,
      'loose_count': preview.looseCount,
    });
  });
}
