import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:http/http.dart' as http;

import '../api_config.dart';

/// Why a request to the platform failed.
enum ApiFailure {
  /// No connection, DNS failure, timeout — the phone is effectively offline.
  offline,

  /// The sign-in has expired or is not valid any more.
  unauthorised,

  /// The server rejected the answers; see [ApiException.errors].
  validation,

  /// Anything else the server reported.
  server,
}

class ApiException implements Exception {
  final ApiFailure failure;
  final String message;
  final List<String> errors;

  const ApiException(this.failure, this.message, [this.errors = const []]);

  bool get isOffline => failure == ApiFailure.offline;

  @override
  String toString() => message;
}

/// Thin JSON client for the platform API. Every response has the shape
/// `{"ok": true, "data": ...}` or `{"ok": false, "error": "...", "errors": [...]}`.
///
/// Nothing is written to the phone: the sign-in token lives in memory only.
class ApiClient {
  ApiClient({http.Client? httpClient, String? baseUrl})
      : _http = httpClient ?? http.Client(),
        baseUrl = baseUrl ?? ApiConfig.baseUrl;

  final http.Client _http;
  final String baseUrl;
  String? token;

  static const offlineMessage =
      'No internet connection. Connect to the internet and try again.';

  /// True when the platform can be reached right now.
  Future<bool> ping() async {
    try {
      await get(ApiConfig.ping, timeout: ApiConfig.pingTimeout);
      return true;
    } on ApiException {
      return false;
    }
  }

  Future<dynamic> get(String path,
      {Map<String, String>? query, Duration? timeout}) {
    final uri = Uri.parse(ApiConfig.url(path, base: baseUrl))
        .replace(queryParameters: (query?.isEmpty ?? true) ? null : query);
    return _send(() => _http.get(uri, headers: _headers()), timeout);
  }

  Future<dynamic> post(String path, Map<String, dynamic> body) {
    final uri = Uri.parse(ApiConfig.url(path, base: baseUrl));
    return _send(
        () => _http.post(uri, headers: _headers(), body: jsonEncode(body)),
        null);
  }

  Map<String, String> _headers() => {
        'Accept': 'application/json',
        'Content-Type': 'application/json; charset=utf-8',
        if (token != null) 'Authorization': 'Bearer $token',
      };

  Future<dynamic> _send(
      Future<http.Response> Function() request, Duration? timeout) async {
    final http.Response response;
    try {
      response = await request().timeout(timeout ?? ApiConfig.timeout);
    } on TimeoutException {
      throw const ApiException(ApiFailure.offline, offlineMessage);
    } on SocketException {
      throw const ApiException(ApiFailure.offline, offlineMessage);
    } on http.ClientException {
      throw const ApiException(ApiFailure.offline, offlineMessage);
    } on HandshakeException {
      throw const ApiException(ApiFailure.offline, offlineMessage);
    }

    Map<String, dynamic>? json;
    try {
      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      if (decoded is Map<String, dynamic>) json = decoded;
    } on FormatException {
      json = null;
    }

    if (json == null) {
      // A captive portal or a wrong address returns HTML, not our JSON.
      throw const ApiException(ApiFailure.offline,
          'Could not reach the Food for Thought server. Check your internet connection.');
    }
    if (json['ok'] == true) return json['data'];

    final message = (json['error'] as String?) ?? 'Something went wrong.';
    final errors = ((json['errors'] as List?) ?? const [])
        .map((e) => e.toString())
        .toList();
    switch (response.statusCode) {
      case 401:
        throw ApiException(ApiFailure.unauthorised, message);
      case 422:
        throw ApiException(ApiFailure.validation, message, errors);
      default:
        throw ApiException(ApiFailure.server, message, errors);
    }
  }

  /// A random id sent with each submission, so a retry after a dropped
  /// connection is recognised by the server and not saved twice.
  static String newSubmissionId() {
    final random = Random.secure();
    final bytes = List<int>.generate(16, (_) => random.nextInt(256));
    return bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
  }
}
