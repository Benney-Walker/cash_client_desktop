import 'dart:convert';

import 'package:cash_client_desktop/collectors/collector_api.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'fakes.dart';

/// The Collectors endpoints: each collector's trail (by staff ID) and the
/// collector collections report's days.
class FakeCollectorBackend {
  FakeCollectorBackend();

  final requests = <http.Request>[];
  int trailStatus = 200;
  int reportStatus = 200;

  /// Points by collector staff ID; anyone else has none.
  final trails = <String, List<Map<String, dynamic>>>{
    'STF0031': [
      pointJson('08:05', lat: 5.300, lng: -1.990, battery: 92),
      pointJson('08:10', lat: 5.301, lng: -1.989),
      pointJson('09:12', lat: 5.302, lng: -1.988, payment: true, paid: paidJson(100)),
      pointJson('09:17', lat: 5.303, lng: -1.987),
      pointJson('09:40', lat: 5.304, lng: -1.986, payment: true,
          paid: paidJson(50, member: 'Kofi Addo', status: 'FAILED')),
      pointJson('10:02', lat: 5.305, lng: -1.985, payment: true,
          receivedTime: '11:30'),
      pointJson('17:30', lat: 5.306, lng: -1.984, battery: 41),
    ],
  };

  List<Map<String, dynamic>> days = [
    {
      'date': '2026-11-25',
      'collectorStaffId': 'STF0031',
      'collectorName': 'Yaw Boateng',
      'branchName': 'Tarkwa Market',
      'payments': 12,
      'amount': 1250.00,
      'failedPayments': 1,
      'failedAmount': 50.00,
    },
  ];

  static bool _isTrail(Uri url) =>
      url.path.startsWith('${CollectorApi.collectorsPath}/') &&
      url.path.endsWith('/locations');

  /// The staff ID in `/api/v1/collectors/{staffId}/locations`.
  static String _trailCollector(Uri url) =>
      url.pathSegments[url.pathSegments.length - 2];

  List<String> get trailDates => [
        for (final r in requests)
          if (_isTrail(r.url))
            '${_trailCollector(r.url)} ${r.url.queryParameters['date']}',
      ];

  late final http.Client _client = MockClient((request) async {
    requests.add(request);
    final path = request.url.path;
    if (_isTrail(request.url)) {
      if (trailStatus != 200) {
        return http.Response(
            errorBody(trailStatus, 'This collector is from another branch'),
            trailStatus);
      }
      return http.Response(
          jsonEncode(trails[_trailCollector(request.url)] ?? []), 200);
    }
    if (path.endsWith(CollectorApi.collectionsReportPath)) {
      if (reportStatus != 200) {
        return http.Response(errorBody(reportStatus, 'Boom'), reportStatus);
      }
      return http.Response(
        jsonEncode({
          'days': days,
          'submissions': [],
          'collected': 0,
          'expected': 0,
          'counted': 0,
          'surplus': 0,
        }),
        200,
      );
    }
    return http.Response(errorBody(404, 'Not found'), 404);
  });

  late final CollectorApi api = CollectorApi(baseUrl: testBaseUrl, client: _client);
}
