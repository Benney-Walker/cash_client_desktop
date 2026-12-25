import 'dart:convert';

import 'api_failure.dart';

export 'api_failure.dart';

/// A failed call to the credit union backend.
class ApiException implements Exception {
  const ApiException(
    this.failure, {
    this.message,
    this.statusCode,
    this.code,
  });

  final ApiFailure failure;

  /// The backend's own `message`, when it sent one. For a validation
  /// failure, the field messages, one per line.
  final String? message;
  final int? statusCode;

  /// The backend's `code` (its `ErrorCode` enum, such as
  /// `MEMBER_PHONE_TAKEN`). Branch on this, not on [message], whose
  /// wording can change. Validation failures (400) have none.
  final String? code;

  /// Reads the backend's error body (API Contract Changes, 2026-12-22):
  /// `{timestamp, status, error, message, path, code}`, where a validation
  /// failure's `message` is a map of field to message and has no `code`.
  factory ApiException.fromResponse(int statusCode, String body) {
    final failure = switch (statusCode) {
      400 => ApiFailure.validation,
      401 => ApiFailure.unauthorized,
      403 => ApiFailure.forbidden,
      404 => ApiFailure.notFound,
      409 => ApiFailure.conflict,
      >= 500 => ApiFailure.server,
      _ => ApiFailure.unexpectedResponse,
    };
    final json = _decode(body);
    return ApiException(
      failure,
      message: _messageFrom(json),
      statusCode: statusCode,
      code: _codeFrom(json),
    );
  }

  /// True when the backend answered with [errorCode].
  bool hasCode(String errorCode) => code == errorCode;

  static Map<String, dynamic>? _decode(String body) {
    try {
      final json = jsonDecode(body);
      return json is Map<String, dynamic> ? json : null;
    } on FormatException {
      return null;
    }
  }

  static String? _messageFrom(Map<String, dynamic>? json) {
    final message = json?['message'];
    if (message is Map && message.isNotEmpty) {
      return message.values.whereType<String>().join('\n');
    }
    return message is String && message.isNotEmpty ? message : null;
  }

  static String? _codeFrom(Map<String, dynamic>? json) {
    final code = json?['code'];
    return code is String && code.isNotEmpty ? code : null;
  }

  @override
  String toString() => 'ApiException($failure, status: $statusCode, '
      'code: $code, message: $message)';
}
