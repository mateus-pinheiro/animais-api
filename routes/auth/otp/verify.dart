import 'package:animais_api/src/db/database.dart';
import 'package:animais_api/src/services/auth_service.dart';
import 'package:animais_api/src/utils/responses.dart';
import 'package:dart_frog/dart_frog.dart';

/// POST /auth/otp/verify — verify the dev OTP and mint a JWT session.
Future<Response> onRequest(RequestContext context) async {
  if (context.request.method != HttpMethod.post) {
    return jsonError(405, 'Method not allowed');
  }
  return guard(() async {
    final Map<String, dynamic> body = await readJsonBody(context);
    final String phone = (body['phone'] as String?)?.trim() ?? '';
    final String code = (body['code'] as String?)?.trim() ?? '';
    final AuthService service = AuthService(context.read<Database>());
    final result = await service.verifyOtp(phone: phone, code: code);
    return jsonOk(<String, dynamic>{
      'token': result.token,
      'user': result.user.toMemberJson(currentUserId: result.user.id),
    });
  });
}
