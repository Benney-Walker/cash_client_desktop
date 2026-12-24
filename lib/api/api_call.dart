import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import 'api_exception.dart';

/// Runs [request] and turns transport problems and failed answers into
/// [ApiException]s: a timeout or dropped connection is `network`, and an
/// answer outside 2xx goes through [ApiException.fromResponse].
///
/// `AuthenticatedClient` throws its own [ApiException] when the session has
/// ended; that passes straight through.
Future<http.Response> sendChecked(
  Future<http.Response> Function() request, {
  required Duration timeout,
}) async {
  final http.Response response;
  try {
    response = await request().timeout(timeout);
  } on TimeoutException {
    throw const ApiException(ApiFailure.network);
  } on http.ClientException {
    throw const ApiException(ApiFailure.network);
  }
  if (!isSuccessStatus(response.statusCode)) {
    throw ApiException.fromResponse(response.statusCode, response.body);
  }
  return response;
}

/// Any 2xx is success. The banking backend answers a create with 201, or
/// 200 when it repeats an earlier one (the same idempotency key), and a
/// change with 200 ("Banking Backend — Create and Change Answers").
bool isSuccessStatus(int statusCode) =>
    statusCode >= _firstSuccessStatus && statusCode < _firstRedirectStatus;

const int _firstSuccessStatus = 200;
const int _firstRedirectStatus = 300;

/// The decoded JSON in [body], or null when it isn't JSON.
Object? decodeJson(String body) {
  try {
    return jsonDecode(body);
  } on FormatException {
    return null;
  }
}

/// For a success answer whose body isn't what the endpoint promises.
ApiException unexpectedOk() =>
    const ApiException(ApiFailure.unexpectedResponse, statusCode: 200);
