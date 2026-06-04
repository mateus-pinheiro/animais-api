import 'package:animais_api/src/services/api_exception.dart';
import 'package:animais_api/src/utils/jwt.dart';
import 'package:dart_frog/dart_frog.dart';

/// Extract and verify the bearer token, returning the authenticated user id.
/// Throws [ApiException.unauthorized] when the header is missing or invalid.
String requireUserId(RequestContext context) {
  final String? header = context.request.headers['authorization'] ??
      context.request.headers['Authorization'];
  if (header == null || !header.toLowerCase().startsWith('bearer ')) {
    throw ApiException.unauthorized('Missing bearer token');
  }
  final String token = header.substring(7).trim();
  final String? userId = Jwt.verify(token);
  if (userId == null) {
    throw ApiException.unauthorized('Invalid or expired token');
  }
  return userId;
}
