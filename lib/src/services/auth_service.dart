import 'package:animais_api/src/db/database.dart';
import 'package:animais_api/src/models/user.dart';
import 'package:animais_api/src/repositories/user_repository.dart';
import 'package:animais_api/src/services/api_exception.dart';
import 'package:animais_api/src/utils/env.dart';
import 'package:animais_api/src/utils/jwt.dart';

/// Phone + OTP authentication.
///
/// DEV NOTE: OTP delivery is mocked. When [Env.devOtp] is set (it is, in dev),
/// no SMS is sent and only that single fixed code verifies. This is gated by an
/// env flag and must never ship enabled to production — see `.env.example`.
class AuthService {
  const AuthService(
    this._db, {
    UserRepository users = const UserRepository(),
  }) : _users = users;

  final Database _db;
  final UserRepository _users;

  /// "Send" an OTP. In dev this is a no-op beyond validating the phone; the
  /// fixed [Env.devOtp] code is what `verify` will accept.
  Future<void> requestOtp(String phone) async {
    if (phone.trim().isEmpty) {
      throw ApiException.badRequest('phone is required');
    }
    // No SMS in dev. A real impl would generate + store + send a code here.
  }

  /// Verify [code] for [phone] and mint a JWT. Returns the token and the user.
  Future<({String token, User user})> verifyOtp({
    required String phone,
    required String code,
  }) async {
    if (phone.trim().isEmpty) {
      throw ApiException.badRequest('phone is required');
    }
    if (code.trim() != Env.devOtp) {
      throw ApiException.unauthorized('Invalid code');
    }
    final User? user = await _users.findByPhone(_db, phone.trim());
    if (user == null) {
      throw ApiException.unauthorized(
        'No account for this phone. Join via an invite first.',
      );
    }
    return (token: Jwt.issue(user.id), user: user);
  }
}
