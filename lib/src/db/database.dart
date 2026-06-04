import 'package:animais_api/src/utils/env.dart';
import 'package:postgres/postgres.dart';

/// Anything that can run a parameterized query and return rows as column maps.
/// Both the pool-backed [Database] and a transactional [DbSession] implement
/// this, so repositories take a [Querier] and run identically in or out of a tx.
abstract interface class Querier {
  Future<List<Map<String, dynamic>>> query(
    String sql, {
    Map<String, dynamic> params,
  });
}

/// A thin wrapper around a postgres [Pool], shared across requests. The pool
/// handles concurrency, so every repository can run queries (and transactions)
/// against the same instance.
class Database implements Querier {
  Database(this._pool);

  final Pool<void> _pool;

  static Database? _instance;

  /// Process-wide singleton, opened lazily on first use. dart_frog spins up
  /// handlers per request; we don't want a new pool each time.
  static Database get instance {
    return _instance ??= Database(
      Pool<void>.withEndpoints(
        <Endpoint>[
          Endpoint(
            host: Env.dbHost,
            port: Env.dbPort,
            database: Env.dbName,
            username: Env.dbUser,
            password: Env.dbPassword,
          ),
        ],
        settings: const PoolSettings(
          maxConnectionCount: 8,
          sslMode: SslMode.disable,
        ),
      ),
    );
  }

  @override
  Future<List<Map<String, dynamic>>> query(
    String sql, {
    Map<String, dynamic> params = const <String, dynamic>{},
  }) async {
    final Result result = await _pool.execute(
      Sql.named(sql),
      parameters: params,
    );
    return result.map((ResultRow row) => row.toColumnMap()).toList();
  }

  /// Run [action] inside a single transaction. The [DbSession] passed in is a
  /// [Querier], so repositories can share the same connection/tx.
  Future<T> transaction<T>(Future<T> Function(DbSession session) action) {
    return _pool.runTx((TxSession tx) => action(DbSession(tx)));
  }

  Future<void> close() => _pool.close();
}

/// Wraps a postgres [Session] (a live transaction) as a [Querier].
class DbSession implements Querier {
  DbSession(this._session);

  final Session _session;

  @override
  Future<List<Map<String, dynamic>>> query(
    String sql, {
    Map<String, dynamic> params = const <String, dynamic>{},
  }) async {
    final Result result = await _session.execute(
      Sql.named(sql),
      parameters: params,
    );
    return result.map((ResultRow row) => row.toColumnMap()).toList();
  }
}
