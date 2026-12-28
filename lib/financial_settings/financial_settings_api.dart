import 'dart:convert';

import 'package:http/http.dart' as http;

import '../api/api_call.dart';
import '../api/endpoint.dart';
import 'financial_settings.dart';

/// Reads and saves the financial settings. [client] should be the app's
/// `AuthenticatedClient`.
///
/// The banking backend keeps the settings but has no endpoint for them yet:
/// this is the one the desktop asked for on 28 December 2026 (session log,
/// "For the banking backend session"). Until it exists, [fetch] fails with
/// `notFound`.
class FinancialSettingsApi {
  FinancialSettingsApi({
    required this._baseUrl,
    required this._client,
    this.timeout = const Duration(seconds: 20),
  });

  /// `GET` reads (Managers and Agents); `PUT` replaces (Managers).
  static const settingsPath = '/api/v1/financial-settings';

  final String _baseUrl;
  final http.Client _client;
  final Duration timeout;

  /// `GET /api/v1/financial-settings`.
  Future<FinancialSettings> fetch() async {
    final response = await sendChecked(
      () => _client.get(
        apiUri(_baseUrl, settingsPath),
        headers: const {'Accept': 'application/json'},
      ),
      timeout: timeout,
    );
    return FinancialSettings.fromJson(decodeJson(response.body)) ??
        (throw unexpectedOk());
  }

  /// `PUT /api/v1/financial-settings`: every value and the version last
  /// read; answers with the saved settings and their new version.
  ///
  /// Throws [ApiException]: `conflict` (409 `SETTINGS_CHANGED`) when
  /// someone else saved first, `validation` (400) for a value the backend
  /// refuses.
  Future<FinancialSettings> save(FinancialSettings settings) async {
    final response = await sendChecked(
      () => _client.put(
        apiUri(_baseUrl, settingsPath),
        headers: const {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode(settings.toUpdateJson()),
      ),
      timeout: timeout,
    );
    return FinancialSettings.fromJson(decodeJson(response.body)) ??
        (throw unexpectedOk());
  }
}
