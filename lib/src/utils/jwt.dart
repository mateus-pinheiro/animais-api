import 'package:animais_api/src/utils/env.dart';
import 'package:dart_jsonwebtoken/dart_jsonwebtoken.dart';

/// Issues and verifies the session JWTs handed out by `POST /auth/otp/verify`.
abstract final class Jwt {
  /// Mint a token for [userId]. The user id rides in the `sub` claim.
  static String issue(String userId) {
    final JWT jwt = JWT(
      <String, dynamic>{'sub': userId},
      issuer: Env.jwtIssuer,
    );
    return jwt.sign(
      SecretKey(Env.jwtSecret),
      expiresIn: Duration(hours: Env.jwtTtlHours),
    );
  }

  /// Verify [token] and return the `sub` (user id), or null if invalid/expired.
  static String? verify(String token) {
    try {
      final JWT jwt = JWT.verify(token, SecretKey(Env.jwtSecret));
      final dynamic sub = (jwt.payload as Map<String, dynamic>)['sub'];
      return sub is String ? sub : null;
    } on JWTException {
      return null;
    }
  }
}
