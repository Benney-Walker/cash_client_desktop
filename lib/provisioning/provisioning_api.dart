import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../api/api_exception.dart';
import '../api/endpoint.dart';
import 'device_status.dart';
import 'provisioning_exception.dart';
import 'provisioning_failure.dart';
import 'registration_ticket.dart';
import 'status_check.dart';

/// Calls to the company (Bynex Labs) backend that set this computer up
/// ("Company Backend — Session Log", Part C.1, at the paths of Part D.4).
/// They're made before anyone signs in, so no token is sent.
class ProvisioningApi {
  ProvisioningApi({
    required this.baseUrl,
    required this._client,
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now;

  static const String registerPath = '/api/v1/device-registrations';
  static const String activatePath = '/api/v1/device-activations';
  static const String statusPath = '/api/v1/device-status-checks';

  /// How long a registration token lasts when the answer doesn't say (the
  /// company backend's documented 10 minutes, Part C.1.1).
  static const Duration defaultTicketLifetime = Duration(minutes: 10);

  /// Until the company backend sends specific codes, each endpoint's
  /// statuses mean one thing (Part C.1.3).
  static const Map<int, ProvisioningFailure> _activateFailures = {
    HttpStatus.badRequest: ProvisioningFailure.invalidSetupCode,
    HttpStatus.unauthorized: ProvisioningFailure.invalidToken,
    HttpStatus.forbidden: ProvisioningFailure.creditUnionInactive,
  };
  static const Map<int, ProvisioningFailure> _statusFailures = {
    HttpStatus.unauthorized: ProvisioningFailure.invalidConfig,
  };

  /// The spec suggests 10 s to connect and 15 s to read; the http package
  /// has one limit for the whole call.
  static const Duration requestTimeout = Duration(seconds: 15);

  static const Map<String, String> _headers = {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  final String baseUrl;
  final http.Client _client;
  final DateTime Function() _now;

  /// Step 1: says which computer this is and gets the token for step 2.
  /// [deviceName] is what the staff website lists it as.
  Future<RegistrationTicket> register({
    required String appId,
    required String deviceId,
    required String deviceName,
    required String platform,
  }) async {
    final body = await _post(registerPath, {
      'appId': appId,
      'deviceId': deviceId,
      'deviceName': deviceName,
      'platform': platform,
    });
    final token = body['registrationToken'];
    if (token is! String || token.isEmpty) {
      throw const ProvisioningException(
        ProvisioningFailure.unexpected,
        detail: 'register answered without a token',
      );
    }
    final seconds = body['expiresInSeconds'];
    final lifetime = seconds is num
        ? Duration(seconds: seconds.toInt())
        : defaultTicketLifetime;
    return RegistrationTicket(token: token, expiresAt: _now().add(lifetime));
  }

  /// Step 2: sends the setup code. Returns the signed config, not yet
  /// verified.
  Future<String> activate({
    required String registrationToken,
    required String setupCode,
  }) async {
    final body = await _post(
      activatePath,
      {'registrationToken': registrationToken, 'setupCode': setupCode},
      statusFailures: _activateFailures,
    );
    final config = body['config'];
    if (config is! String || config.isEmpty) {
      throw const ProvisioningException(
        ProvisioningFailure.unexpected,
        detail: 'activate answered without a config',
      );
    }
    return config;
  }

  /// Is this computer still tied to its credit union, and is the credit
  /// union active? Run on the schedule in Part 3.6.
  Future<StatusCheck> status(String signedConfig) async {
    final body = await _post(
      statusPath,
      {'config': signedConfig},
      statusFailures: _statusFailures,
    );
    final status = switch (body['status']) {
      'ACTIVE' => DeviceStatus.active,
      'RELEASED' => DeviceStatus.released,
      'SUSPENDED' => DeviceStatus.suspended,
      _ => throw const ProvisioningException(
          ProvisioningFailure.unexpected,
          detail: 'status answered with an unknown status',
        ),
    };
    final updated = body['updatedConfig'];
    return StatusCheck(
      status: status,
      updatedConfig: updated is String && updated.isNotEmpty ? updated : null,
    );
  }

  Future<Map<String, dynamic>> _post(
    String path,
    Map<String, Object> payload, {
    Map<int, ProvisioningFailure> statusFailures = const {},
  }) async {
    final Uri uri;
    try {
      uri = apiUri(baseUrl, path);
    } on ApiException {
      throw const ProvisioningException(
        ProvisioningFailure.notConfigured,
        detail: 'no COMPANY_BACKEND_URL in this build',
      );
    }

    final http.Response response;
    try {
      response = await _client
          .post(uri, headers: _headers, body: jsonEncode(payload))
          .timeout(requestTimeout);
    } on TimeoutException catch (error) {
      throw ProvisioningException(
        ProvisioningFailure.network,
        detail: error.toString(),
      );
    } on SocketException catch (error) {
      throw ProvisioningException(
        ProvisioningFailure.network,
        detail: error.toString(),
      );
    } on http.ClientException catch (error) {
      throw ProvisioningException(
        ProvisioningFailure.network,
        detail: error.toString(),
      );
    }

    if (response.statusCode != HttpStatus.ok) {
      throw _failureFrom(response, statusFailures);
    }
    try {
      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      if (decoded is Map<String, dynamic>) {
        return decoded;
      }
    } on FormatException {
      // Falls through to the error below.
    }
    throw ProvisioningException(
      ProvisioningFailure.unexpected,
      detail: '$path answered 200 with a body that is not a JSON object',
    );
  }

  /// Branches on the error body's `code` when it is a specific one,
  /// otherwise on what the endpoint's status means ([statusFailures]), and
  /// last on the status alone. The company backend's codes are only the
  /// status names (such as `BAD_REQUEST`) until its specific codes land.
  ProvisioningException _failureFrom(
    http.Response response,
    Map<int, ProvisioningFailure> statusFailures,
  ) {
    final body = _errorBody(response);
    final code = body?['code'];
    final message = body?['message'];
    final detail = '${response.statusCode} ${code ?? ''} $message'.trim();

    final fromCode = switch (code) {
      'INVALID_SETUP_CODE' => ProvisioningFailure.invalidSetupCode,
      'INVALID_TOKEN' => ProvisioningFailure.invalidToken,
      'CREDIT_UNION_INACTIVE' => ProvisioningFailure.creditUnionInactive,
      'DEVICE_ALREADY_TIED' => ProvisioningFailure.deviceAlreadyTied,
      'INVALID_CONFIG' => ProvisioningFailure.invalidConfig,
      _ => null,
    };
    if (fromCode != null) {
      return ProvisioningException(fromCode, detail: detail);
    }

    final status = response.statusCode;
    final forEndpoint = statusFailures[status];
    if (forEndpoint != null) {
      return ProvisioningException(forEndpoint, detail: detail);
    }
    final fromStatus = switch (status) {
      HttpStatus.badRequest => ProvisioningFailure.validation,
      HttpStatus.conflict => ProvisioningFailure.conflict,
      _ when status >= HttpStatus.internalServerError =>
        ProvisioningFailure.server,
      _ => ProvisioningFailure.unexpected,
    };
    return ProvisioningException(fromStatus, detail: detail);
  }

  Map<String, dynamic>? _errorBody(http.Response response) {
    try {
      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      return decoded is Map<String, dynamic> ? decoded : null;
    } on FormatException {
      return null;
    }
  }
}
