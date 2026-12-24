import 'dart:convert';

import 'package:cash_client_desktop/auth/auth_api.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'fakes.dart';

/// An [AuthApi] for session tests. Login always succeeds with [loginRoles];
/// the refresh endpoint answers with [refresh] each time it's called.
/// [calls] counts the refresh calls. [delay] holds each answer back, so tests
/// can make requests overlap.
class FakeRefreshApi {
  FakeRefreshApi(
    this.refresh, {
    this.delay = Duration.zero,
    this.loginRoles = const ['MANAGER'],
  });

  /// Status and body to answer with. Change it between calls if needed.
  (int, String) refresh;
  final Duration delay;

  /// The roles each sign-in gets; change it to simulate a manager
  /// changing them between sign-ins.
  List<String> loginRoles;
  int calls = 0;

  /// When true, the refresh call fails as if there were no connection.
  bool offline = false;

  /// The refresh tokens sent to the logout endpoint, in order.
  final loggedOut = <String>[];

  /// The refresh tokens sent to the refresh endpoint, in order.
  final refreshedWith = <String>[];

  int _logins = 0;

  late final AuthApi api = AuthApi(
    baseUrl: testBaseUrl,
    client: MockClient((request) async {
      if (request.url.path.endsWith('/logout')) {
        loggedOut.add((jsonDecode(request.body) as Map)['refreshToken'] as String);
        return http.Response('', 204);
      }
      if (request.url.path.endsWith('/auth/staff/refresh')) {
        calls++;
        refreshedWith
            .add((jsonDecode(request.body) as Map)['refreshToken'] as String);
        if (delay > Duration.zero) await Future<void>.delayed(delay);
        if (offline) throw http.ClientException('no connection');
        final (status, body) = refresh;
        return http.Response(body, status);
      }
      // Each sign-in gets its own refresh token: refresh-token, then
      // refresh-token-2, and so on.
      _logins++;
      return http.Response(
        loginBody(
          roles: loginRoles,
          refreshToken: _logins == 1 ? 'refresh-token' : 'refresh-token-$_logins',
        ),
        200,
      );
    }),
  );

  /// An older backend: the new access token as the bare response body, and
  /// the refresh token kept.
  static (int, String) issues(String token) => (200, token);

  /// The current backend: a new access token and a replacement refresh
  /// token (rotation).
  static (int, String) rotates(String accessToken, String refreshToken) => (
        200,
        jsonEncode({'authToken': accessToken, 'refreshToken': refreshToken}),
      );

  static (int, String) refuses() =>
      (401, errorBody(401, 'Invalid refresh token'));
}
