import 'dart:io';

/// Lightweight environment access. Reads from the process environment, with a
/// fallback to a `.env` file in the working directory (loaded once, lazily).
///
/// Kept dependency-free on purpose so an autonomous run never trips on a
/// missing/incompatible dotenv package.
abstract final class Env {
  static Map<String, String>? _dotenv;

  static Map<String, String> get _file {
    if (_dotenv != null) return _dotenv!;
    final Map<String, String> map = <String, String>{};
    final File f = File('.env');
    if (f.existsSync()) {
      for (final String raw in f.readAsLinesSync()) {
        final String line = raw.trim();
        if (line.isEmpty || line.startsWith('#')) continue;
        final int eq = line.indexOf('=');
        if (eq <= 0) continue;
        final String key = line.substring(0, eq).trim();
        var value = line.substring(eq + 1).trim();
        if (value.length >= 2 &&
            ((value.startsWith('"') && value.endsWith('"')) ||
                (value.startsWith("'") && value.endsWith("'")))) {
          value = value.substring(1, value.length - 1);
        }
        map[key] = value;
      }
    }
    return _dotenv = map;
  }

  static String get(String key, {String fallback = ''}) {
    return Platform.environment[key] ?? _file[key] ?? fallback;
  }

  static int getInt(String key, {required int fallback}) {
    final String raw = get(key);
    return int.tryParse(raw) ?? fallback;
  }

  // --- Database ---
  static String get dbHost => get('POSTGRES_HOST', fallback: 'localhost');
  static int get dbPort => getInt('POSTGRES_PORT', fallback: 5544);
  static String get dbUser => get('POSTGRES_USER', fallback: 'animais');
  static String get dbPassword => get('POSTGRES_PASSWORD', fallback: 'animais');
  static String get dbName => get('POSTGRES_DB', fallback: 'animais');

  // --- Auth ---
  static String get devOtp => get('DEV_OTP', fallback: '000000');
  static String get jwtSecret =>
      get('JWT_SECRET', fallback: 'dev-super-secret-change-me');
  static String get jwtIssuer => get('JWT_ISSUER', fallback: 'animais-api');
  static int get jwtTtlHours => getInt('JWT_TTL_HOURS', fallback: 720);
}
