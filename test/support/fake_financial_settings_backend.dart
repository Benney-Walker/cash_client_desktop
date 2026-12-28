import 'dart:convert';

import 'package:cash_client_desktop/financial_settings/financial_settings_api.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'fakes.dart';

/// The financial settings endpoint the desktop asked the banking backend
/// for. With [offered] false it answers 404, as today's backend does. A
/// save checks the version like `FinancialSettingsService` (409
/// `SETTINGS_CHANGED`), unless [saveAnswer] replaces the answer.
class FakeFinancialSettingsBackend {
  FakeFinancialSettingsBackend({this.offered = true});

  bool offered;
  Map<String, dynamic> settings = settingsJson();
  (int, String)? saveAnswer;
  final saves = <Map<String, dynamic>>[];
  int reads = 0;

  /// Settings a Manager has never saved, as V54 starts them.
  static Map<String, dynamic> unsetJson() => {
        'initialShareAmount': 0,
        'minFirstDeposit': 0,
        'withdrawalMinBalance': 0,
        'withdrawalDailyLimit': 0,
        'withdrawalFeeEnabled': null,
        'withdrawalFeeType': null,
        'withdrawalFeeValue': 0,
        'loanMinMembershipMonths': 0,
        'version': 1,
        'updatedAt': '2026-12-28T08:00:00Z',
        'updatedBy': null,
        'configured': false,
      };

  static Map<String, dynamic> settingsJson({
    bool feeEnabled = true,
    String feeType = 'FLAT',
    num feeValue = 2,
    int version = 4,
  }) =>
      {
        'initialShareAmount': 50,
        'minFirstDeposit': 100,
        'withdrawalMinBalance': 20,
        'withdrawalDailyLimit': 10000,
        'withdrawalFeeEnabled': feeEnabled,
        'withdrawalFeeType': feeType,
        'withdrawalFeeValue': feeValue,
        'loanMinMembershipMonths': 3,
        'version': version,
        'updatedAt': '2026-12-27T09:30:00Z',
        'updatedBy': 'PC0012',
        'configured': true,
      };

  late final http.Client _client = MockClient((request) async {
    if (request.url.path != FinancialSettingsApi.settingsPath || !offered) {
      return http.Response(errorBody(404, 'Not found'), 404);
    }
    if (request.method == 'GET') {
      reads++;
      return http.Response(jsonEncode(settings), 200);
    }
    final body = jsonDecode(request.body) as Map<String, dynamic>;
    saves.add(body);
    final answer = saveAnswer;
    if (answer != null) return http.Response(answer.$2, answer.$1);
    if (body['version'] != settings['version']) {
      return http.Response(
        errorBody(409, 'The settings were changed by someone else.',
            code: 'SETTINGS_CHANGED'),
        409,
      );
    }
    settings = {
      ...settings,
      ...body,
      'version': (settings['version'] as int) + 1,
      'updatedAt': '2026-12-28T08:00:00Z',
      'updatedBy': 'PC0001',
      'configured': true,
    };
    return http.Response(jsonEncode(settings), 200);
  });

  late final FinancialSettingsApi api =
      FinancialSettingsApi(baseUrl: testBaseUrl, client: _client);
}
