import 'package:animais_api/src/db/database.dart';
import 'package:animais_api/src/middleware/auth.dart';
import 'package:animais_api/src/models/invite.dart';
import 'package:animais_api/src/services/invite_service.dart';
import 'package:animais_api/src/utils/responses.dart';
import 'package:dart_frog/dart_frog.dart';

/// POST /invites — generate a single-use invite (enforces quota/role).
Future<Response> onRequest(RequestContext context) async {
  if (context.request.method != HttpMethod.post) {
    return jsonError(405, 'Method not allowed');
  }
  return guard(() async {
    final String userId = requireUserId(context);
    final Map<String, dynamic> body = await readJsonBody(context);
    final Invite invite =
        await InviteService(context.read<Database>()).generate(
      inviterId: userId,
      betAnimalId: (body['bet_animal_id'] as String?)?.trim() ?? '',
      betAnimalName: (body['bet_animal_name'] as String?)?.trim() ?? '',
      justification: (body['justification'] as String?)?.trim() ?? '',
    );
    return jsonOk(invite.toJson(), statusCode: 201);
  });
}
