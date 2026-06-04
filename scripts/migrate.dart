// Runs every .sql file in migrations/ (sorted by name) against the database.
// Usage: dart run scripts/migrate.dart
import 'dart:io';

import 'package:animais_api/src/utils/env.dart';
import 'package:postgres/postgres.dart';

Future<void> main() async {
  final Connection conn = await openConnection();
  try {
    final Directory dir = Directory('migrations');
    if (!dir.existsSync()) {
      stderr.writeln('No migrations/ directory found.');
      exit(1);
    }
    final List<File> files = dir
        .listSync()
        .whereType<File>()
        .where((File f) => f.path.endsWith('.sql'))
        .toList()
      ..sort((File a, File b) => a.path.compareTo(b.path));

    for (final File file in files) {
      stdout.writeln('Applying ${file.path} ...');
      final String sql = file.readAsStringSync();
      // Simple query mode lets a migration file hold multiple statements.
      await conn.execute(sql, queryMode: QueryMode.simple, ignoreRows: true);
    }
    stdout.writeln('Migrations applied: ${files.length} file(s).');
  } finally {
    await conn.close();
  }
}

Future<Connection> openConnection() {
  return Connection.open(
    Endpoint(
      host: Env.dbHost,
      port: Env.dbPort,
      database: Env.dbName,
      username: Env.dbUser,
      password: Env.dbPassword,
    ),
    settings: const ConnectionSettings(sslMode: SslMode.disable),
  );
}
