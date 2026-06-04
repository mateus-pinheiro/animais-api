import 'package:animais_api/src/db/database.dart';
import 'package:animais_api/src/middleware/auth.dart';
import 'package:animais_api/src/models/user.dart';
import 'package:animais_api/src/services/profile_service.dart';
import 'package:animais_api/src/utils/responses.dart';
import 'package:dart_frog/dart_frog.dart';

/// GET /me — the current member.
/// PATCH /me — update mutable profile fields (currently: real_name).
Future<Response> onRequest(RequestContext context) async {
  return guard(() async {
    final String userId = requireUserId(context);
    final ProfileService service = ProfileService(context.read<Database>());

    switch (context.request.method) {
      case HttpMethod.get:
        final User user = await service.getCurrentMember(userId);
        return jsonOk(user.toMemberJson(currentUserId: userId));
      case HttpMethod.patch:
        final Map<String, dynamic> body = await readJsonBody(context);
        var user = await service.getCurrentMember(userId);
        if (body.containsKey('real_name')) {
          user = await service.updateName(userId, body['real_name'] as String);
        }
        if (body.containsKey('animal_id') && body.containsKey('animal_name')) {
          user = await service.updateAnimal(
            userId,
            animalId: body['animal_id'] as String,
            animalName: body['animal_name'] as String,
          );
        }
        return jsonOk(user.toMemberJson(currentUserId: userId));
      // ignore: no_default_cases
      default:
        return jsonError(405, 'Method not allowed');
    }
  });
}
