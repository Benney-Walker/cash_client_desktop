import 'package:flutter/widgets.dart';
import 'package:http/http.dart' as http;

import '../api/apis.dart';
import '../api/authenticated_client.dart';
import '../auth/auth_api.dart';
import '../auth/inactivity_lock.dart';
import '../auth/profile_controller.dart';
import '../auth/session_manager.dart';
import '../provisioning/suspension_watching_client.dart';

/// Everything that talks to one credit union's backend: the session, the
/// authenticated client, the APIs, the staff profile and the inactivity
/// lock. Built again whenever the backend changes, so nothing from one
/// credit union's session carries over to another.
class AppServices {
  AppServices({
    required this.sessions,
    required this.apis,
    required this.lock,
    this.profile,
  });

  /// Connects to [baseUrl], the credit union's backend. [onServiceSuspended]
  /// runs when any answer from it, sign-in included, is
  /// `403 SERVICE_SUSPENDED` (Company Backend doc, Part 3.7).
  factory AppServices.connect(
    String baseUrl,
    VoidCallback onServiceSuspended,
  ) {
    final transport = SuspensionWatchingClient(
      http.Client(),
      onSuspended: onServiceSuspended,
    );
    // No stored session to restore: staff sign in each time the app opens.
    final sessions = SessionManager(
      api: AuthApi(baseUrl: baseUrl, client: transport),
    );
    // Every call to a protected endpoint goes through this client, which
    // adds the access token and refreshes it when it expires.
    final client = AuthenticatedClient(transport, sessions);
    final apis = Apis.connect(
      baseUrl: baseUrl,
      client: client,
      pingClient: transport,
    );
    // The signed-in staff member's own profile (branch, current roles); a
    // 403 anywhere makes it check whether their roles changed.
    final profile = ProfileController(
      sessions: sessions,
      fetch: apis.staff.fetchMe,
    );
    client.onForbidden = profile.checkRoles;
    return AppServices(
      sessions: sessions,
      apis: apis,
      lock: InactivityLock(),
      profile: profile,
    );
  }

  final SessionManager sessions;
  final Apis apis;
  final InactivityLock lock;
  final ProfileController? profile;

  /// Signs out and stops the lock's timer. The lock is disposed after the
  /// current frame, once the widgets listening to it are gone.
  void close() {
    sessions.signOut();
    WidgetsBinding.instance.addPostFrameCallback((_) => lock.dispose());
  }
}
