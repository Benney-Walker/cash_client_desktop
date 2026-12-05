import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

/// Watches every answer from the credit union's backend for
/// `403 SERVICE_SUSPENDED` (Company Backend doc, Part 3.7) and calls
/// [onSuspended], so a suspension takes effect at the first call, even
/// when the company backend can't be reached. The answer itself is passed
/// on unchanged.
class SuspensionWatchingClient extends http.BaseClient {
  SuspensionWatchingClient(this._inner, {required this.onSuspended});

  static const int forbiddenStatus = 403;
  static const String suspendedCode = 'SERVICE_SUSPENDED';

  final http.Client _inner;
  final VoidCallback onSuspended;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final response = await _inner.send(request);
    if (response.statusCode != forbiddenStatus) {
      return response;
    }
    // Only 403s are read here; everything else streams straight through.
    final bytes = await response.stream.toBytes();
    if (isSuspendedBody(bytes)) {
      onSuspended();
    }
    return http.StreamedResponse(
      http.ByteStream.fromBytes(bytes),
      response.statusCode,
      contentLength: bytes.length,
      request: response.request,
      headers: response.headers,
      isRedirect: response.isRedirect,
      persistentConnection: response.persistentConnection,
      reasonPhrase: response.reasonPhrase,
    );
  }

  @override
  void close() => _inner.close();

  /// True when [bytes] is the backend's error body with
  /// `"code": "SERVICE_SUSPENDED"`.
  static bool isSuspendedBody(List<int> bytes) {
    try {
      final decoded = jsonDecode(utf8.decode(bytes));
      return decoded is Map<String, dynamic> &&
          decoded['code'] == suspendedCode;
    } on FormatException {
      return false;
    }
  }
}
