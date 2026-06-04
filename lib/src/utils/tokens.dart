import 'dart:math';

/// URL-safe random token generator for invite links.
abstract final class Tokens {
  static const String _alphabet =
      'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
  static final Random _rng = Random.secure();

  /// A random token of [length] base62 chars (default 12).
  static String invite({int length = 12}) {
    return List<String>.generate(
      length,
      (_) => _alphabet[_rng.nextInt(_alphabet.length)],
    ).join();
  }
}
