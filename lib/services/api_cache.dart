import 'package:dio/dio.dart';

class _CacheEntry {
  _CacheEntry({
    required this.data,
    required this.statusCode,
    required this.statusMessage,
    required this.expiresAt,
  });

  final dynamic data;
  final int? statusCode;
  final String? statusMessage;
  final DateTime expiresAt;

  bool get isExpired => DateTime.now().isAfter(expiresAt);
}

/// Bộ nhớ đệm in-memory cho các request `GET` qua [BaseService].
///
/// Cache được phân tách theo phiên người dùng (`scope`), tự hết hạn theo TTL
/// và tự động xóa khi có thao tác ghi (`POST`/`PUT`/`PATCH`/`DELETE`) hoặc
/// khi đăng xuất/đổi tài khoản.
class ApiResponseCache {
  ApiResponseCache._();

  static const Duration defaultTtl = Duration(minutes: 2);
  static const int _maxEntries = 150;

  static final Map<String, _CacheEntry> _entries = <String, _CacheEntry>{};
  static final Map<String, Future<Response>> _inFlight =
      <String, Future<Response>>{};
  static int _generation = 0;

  static int get generation => _generation;

  static String buildKey({
    required String scope,
    required String path,
    Map<String, dynamic>? queryParameters,
  }) {
    final queryPart = _canonicalQuery(queryParameters);
    return '$scope::$path::$queryPart';
  }

  static String _canonicalQuery(Map<String, dynamic>? queryParameters) {
    if (queryParameters == null || queryParameters.isEmpty) return '';
    final keys = queryParameters.keys.toList()..sort();
    return keys.map((k) => '$k=${queryParameters[k]}').join('&');
  }

  static Response? getCached(
    String key, {
    required String baseUrl,
    required String path,
    Map<String, dynamic>? queryParameters,
  }) {
    final entry = _entries[key];
    if (entry == null) return null;
    if (entry.isExpired) {
      _entries.remove(key);
      return null;
    }

    return Response(
      requestOptions: RequestOptions(
        path: path,
        baseUrl: baseUrl,
        method: 'GET',
        queryParameters: queryParameters,
      ),
      data: entry.data,
      statusCode: entry.statusCode,
      statusMessage: entry.statusMessage,
    );
  }

  static void put(String key, Response response, {Duration ttl = defaultTtl}) {
    final statusCode = response.statusCode ?? 0;
    if (statusCode < 200 || statusCode >= 300) return;

    if (_entries.length >= _maxEntries && !_entries.containsKey(key)) {
      _entries.remove(_entries.keys.first);
    }

    _entries[key] = _CacheEntry(
      data: response.data,
      statusCode: response.statusCode,
      statusMessage: response.statusMessage,
      expiresAt: DateTime.now().add(ttl),
    );
  }

  static Future<Response> runInFlight(
    String key,
    Future<Response> Function() loader,
  ) {
    final existing = _inFlight[key];
    if (existing != null) return existing;

    late final Future<Response> future;
    future = loader().whenComplete(() {
      if (identical(_inFlight[key], future)) _inFlight.remove(key);
    });
    _inFlight[key] = future;
    return future;
  }

  static void invalidateScope(String scope) {
    _generation++;
    final prefix = '$scope::';
    _entries.removeWhere((key, _) => key.startsWith(prefix));
    _inFlight.removeWhere((key, _) => key.startsWith(prefix));
  }

  static void clearAll() {
    _generation++;
    _entries.clear();
    _inFlight.clear();
  }
}
