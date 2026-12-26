import 'package:flutter/foundation.dart';
import 'package:postgres/postgres.dart';
import '../config/constants.dart';

/// NeonDbService — Direct PostgreSQL TCP+TLS connection to Neon.
/// Reuses KumbhConnect's proven $1 -> @p1 parameter conversion.
class NeonDbService {
  static final NeonDbService _instance = NeonDbService._();
  factory NeonDbService() => _instance;
  NeonDbService._();

  static _NeonConfig? _cfg;
  static _NeonConfig? get _config {
    _cfg ??= _NeonConfig.parse(AppConstants.neonConnectionString);
    return _cfg;
  }

  static bool get isConfigured {
    final c = _config;
    return c != null && c.host.isNotEmpty && c.database.isNotEmpty;
  }

  Connection? _conn;
  bool _isConnecting = false;

  Future<Connection> _getConn() async {
    if (_conn != null) {
      try {
        await _conn!.execute('SELECT 1').timeout(const Duration(seconds: 3));
        return _conn!;
      } catch (_) {
        _conn = null;
      }
    }

    if (_isConnecting) {
      for (int i = 0; i < 50; i++) {
        await Future.delayed(const Duration(milliseconds: 200));
        if (_conn != null) return _conn!;
      }
      throw Exception('[NeonDbService] Timed out waiting for connection');
    }

    _isConnecting = true;
    try {
      final c = _config!;
      _conn = await Connection.open(
        Endpoint(
          host: c.host,
          port: c.port,
          database: c.database,
          username: c.user,
          password: c.password,
        ),
        settings: const ConnectionSettings(
          sslMode: SslMode.require,
          connectTimeout: Duration(seconds: 15),
          queryTimeout: Duration(seconds: 20),
        ),
      );
      return _conn!;
    } finally {
      _isConnecting = false;
    }
  }

  Future<List<Map<String, dynamic>>> query(
    String sql, {
    List<dynamic> params = const [],
  }) async {
    if (!isConfigured) return [];
    final conn = await _getConn();
    final (convertedSql, namedParams) = _convertPositionalToNamed(sql, params);
    try {
      final result = await conn.execute(
        Sql.named(convertedSql),
        parameters: namedParams,
      );
      return result.map((row) => row.toColumnMap()).toList();
    } catch (e) {
      debugPrint('[NeonDbService] Query error: $e');
      _conn = null;
      rethrow;
    }
  }

  Future<Map<String, dynamic>?> queryOne(
    String sql, {
    List<dynamic> params = const [],
  }) async {
    final rows = await query(sql, params: params);
    return rows.isEmpty ? null : rows.first;
  }

  Future<void> execute(String sql, {List<dynamic> params = const []}) async {
    await query(sql, params: params);
  }

  (String, Map<String, dynamic>) _convertPositionalToNamed(
    String sql,
    List<dynamic> params,
  ) {
    if (params.isEmpty) return (sql, const {});
    var converted = sql;
    final named = <String, dynamic>{};
    for (int i = params.length; i >= 1; i--) {
      converted = converted.replaceAll(RegExp('\\\$$i(?![0-9])'), '@p$i');
      named['p$i'] = params[i - 1];
    }
    return (converted, named);
  }
}

class _NeonConfig {
  final String host;
  final int port;
  final String database;
  final String user;
  final String password;

  const _NeonConfig({
    required this.host,
    required this.port,
    required this.database,
    required this.user,
    required this.password,
  });

  static _NeonConfig? parse(String raw) {
    if (raw.trim().isEmpty) return null;
    try {
      final uri = Uri.parse(raw.trim());
      final userInfo = uri.userInfo.split(':');
      return _NeonConfig(
        host: uri.host,
        port: uri.hasPort ? uri.port : 5432,
        database:
            uri.pathSegments.isNotEmpty ? uri.pathSegments.first : 'neondb',
        user: userInfo.isNotEmpty ? Uri.decodeComponent(userInfo.first) : '',
        password: userInfo.length > 1 ? Uri.decodeComponent(userInfo[1]) : '',
      );
    } catch (_) {
      return null;
    }
  }
}
