import 'package:animais_api/src/db/database.dart';
import 'package:animais_api/src/middleware/auth.dart';
import 'package:animais_api/src/models/user.dart';
import 'package:animais_api/src/services/member_service.dart';
import 'package:animais_api/src/utils/responses.dart';
import 'package:dart_frog/dart_frog.dart';

/// GET /members — the whole roster, marking the viewer's own row.
Future<Response> onRequest(RequestContext context) async {
  if (context.request.method != HttpMethod.get) {
    return jsonError(405, 'Method not allowed');
  }
  return guard(() async {
    final String userId = requireUserId(context);
    final List<User> members =
        await MemberService(context.read<Database>()).listMembers();
    return jsonOk(
      members.map((User m) => m.toMemberJson(currentUserId: userId)).toList(),
    );
  });
}
