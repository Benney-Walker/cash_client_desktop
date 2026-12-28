import 'package:http/http.dart' as http;

import 'endpoint.dart';

/// Calls the credit union's backend now and then so its host doesn't put
/// it to sleep while staff are signed in (owner decision 28 December 2026).
/// `GET /actuator/health` needs no token and does no work.
class ServerPingApi {
  ServerPingApi({
    required this._baseUrl,
    required this._client,
    this.timeout = const Duration(seconds: 20),
  });

  static const healthPath = '/actuator/health';

  final String _baseUrl;
  final http.Client _client;
  final Duration timeout;

  /// Throws if the server can't be reached; the answer itself is ignored.
  Future<void> ping() async {
    await _client.get(apiUri(_baseUrl, healthPath)).timeout(timeout);
  }
}
