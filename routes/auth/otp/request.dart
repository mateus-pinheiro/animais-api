import 'package:animais_api/src/db/database.dart';
import 'package:animais_api/src/services/auth_service.dart';
import 'package:animais_api/src/utils/responses.dart';
import 'package:dart_frog/dart_frog.dart';

/// POST /auth/otp/request — "send" an OTP for a phone (mocked in dev).
Future<Response> onRequest(RequestContext context) async {
  if (context.request.method != HttpMethod.post) {
    return jsonError(405, 'Method not allowed');
  }
  return guard(() async {
    final Map<String, dynamic> body = await readJsonBody(context);
    final String phone = (body['phone'] as String?)?.trim() ?? '';
    final AuthService service = AuthService(context.read<Database>());
    await service.requestOtp(phone);
    return jsonOk(<String, dynamic>{'sent': true});
  });
}
