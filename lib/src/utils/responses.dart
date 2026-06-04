import 'package:animais_api/src/services/api_exception.dart';
import 'package:dart_frog/dart_frog.dart';

/// JSON helpers + a guard that turns [ApiException]s (and bad JSON) into proper
/// error responses, so controllers can stay focused on the happy path.
Response jsonOk(Object? body, {int statusCode = 200}) {
  return Response.json(statusCode: statusCode, body: body);
}

Response jsonError(int statusCode, String message, {String? code}) {
  return Response.json(
    statusCode: statusCode,
    body: <String, dynamic>{
      'error': message,
      if (code != null) 'code': code,
    },
  );
}

/// Run [body], translating known failures into HTTP responses.
Future<Response> guard(Future<Response> Function() body) async {
  try {
    return await body();
  } on ApiException catch (e) {
    return Response.json(statusCode: e.statusCode, body: e.toJson());
  } on FormatException catch (e) {
    return jsonError(400, 'Invalid request body: ${e.message}');
  }
}

/// Parse a JSON object body, tolerating an empty body as `{}`.
Future<Map<String, dynamic>> readJsonBody(RequestContext context) async {
  final String raw = await context.request.body();
  if (raw.trim().isEmpty) return <String, dynamic>{};
  final dynamic decoded = await context.request.json();
  if (decoded is! Map<String, dynamic>) {
    throw const FormatException('expected a JSON object');
  }
  return decoded;
}
