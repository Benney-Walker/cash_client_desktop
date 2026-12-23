import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../api/api_call.dart';
import '../api/api_exception.dart';
import '../api/endpoint.dart';
import '../auth/staff_profile.dart';
import 'add_staff_step.dart';
import 'staff_models.dart';

export 'add_staff_step.dart';

/// Calls the backend's staff endpoints. [client] should be the app's
/// `AuthenticatedClient`, which adds the token and refreshes it when it
/// expires.
class StaffApi {
  StaffApi({
    required this._baseUrl,
    required this._client,
    this.timeout = const Duration(seconds: 20),
  });

  final String _baseUrl;
  final http.Client _client;
  final Duration timeout;

  /// `POST /api/v1/staff` (Manager only). The backend
  /// answers an empty 200 and texts the new staff member their staff ID.
  ///
  /// Throws [ApiException]: `validation` (400) for a field the backend
  /// rejects, `conflict` (409) for an existing staff member, phone number or
  /// email, a branch that already has an active agent, or an unknown branch,
  /// and `forbidden` (403) for anyone but a manager.
  Future<void> addStaff(NewStaff staff) async {
    await sendChecked(
      () => _client.post(
        apiUri(_baseUrl, staffPath),
        headers: const {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode(staff.toJson()),
      ),
      timeout: timeout,
    );
  }

  static const staffPath = '/api/v1/staff';
  static const collectorsPath = '/api/v1/collectors';
  static const _activeStatus = 'ACTIVE';
  static const _inactiveStatus = 'INACTIVE';

  String _onePath(String staffId) =>
      '$staffPath/${Uri.encodeComponent(staffId)}';

  Future<StaffMember> _member(Future<http.Response> Function() request) async {
    final response = await sendChecked(request, timeout: timeout);
    return StaffMember.fromJson(decodeJson(response.body)) ??
        (throw unexpectedOk());
  }

  Future<http.Response> _delete(String path) => _client.delete(
        apiUri(_baseUrl, path),
        headers: const {'Accept': 'application/json'},
      );

  Future<http.Response> _patchJson(String path, Object body) => _client.patch(
        apiUri(_baseUrl, path),
        headers: const {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode(body),
      );

  Future<http.Response> _putJson(String path, Object body) => _client.put(
        apiUri(_baseUrl, path),
        headers: const {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode(body),
      );

  /// `GET /api/v1/staff`: everyone for a Manager, their
  /// own branch for an Agent. Sorted here by name.
  Future<List<StaffMember>> listStaff() async {
    final response = await sendChecked(
      () => _client.get(
        apiUri(_baseUrl, staffPath),
        headers: const {'Accept': 'application/json'},
      ),
      timeout: timeout,
    );
    final json = decodeJson(response.body);
    if (json is! List) throw unexpectedOk();
    return json.map(StaffMember.fromJson).whereType<StaffMember>().toList()
      ..sort((a, b) =>
          a.fullName.toLowerCase().compareTo(b.fullName.toLowerCase()));
  }

  /// `GET /api/v1/staff/me`: the signed-in staff member's own profile, with
  /// their branch and current roles.
  Future<StaffProfile> fetchMe() async {
    final response = await sendChecked(
      () => _client.get(
        apiUri(_baseUrl, '$staffPath/me'),
        headers: const {'Accept': 'application/json'},
      ),
      timeout: timeout,
    );
    return StaffProfile.fromJson(decodeJson(response.body)) ??
        (throw unexpectedOk());
  }

  /// `GET /api/v1/staff/{staffId}`.
  Future<StaffMember> fetchStaff(String staffId) => _member(
        () => _client.get(
          apiUri(_baseUrl, _onePath(staffId)),
          headers: const {'Accept': 'application/json'},
        ),
      );

  /// `PUT /api/v1/staff/{staffId}` (Managers).
  Future<StaffMember> updateProfile(String staffId, StaffProfileUpdate update) =>
      _member(() => _putJson(_onePath(staffId), update.toJson()));

  /// `PUT /api/v1/staff/{staffId}/roles` (Managers): replaces
  /// the roles. The backend keeps at least one active Manager, one
  /// active Agent per branch, and refuses removing your own Manager
  /// role.
  Future<StaffMember> updateRoles(String staffId, Set<StaffRoleOption> roles) =>
      _member(() => _putJson(
            '${_onePath(staffId)}/roles',
            {
              'roles': [
                for (final r in StaffRoleOption.values)
                  if (roles.contains(r)) r.backendName,
              ],
            },
          ));

  /// `PATCH /api/v1/staff/{staffId}/status` with `INACTIVE` (Managers):
  /// signs them out everywhere.
  Future<StaffMember> deactivate(String staffId) =>
      _changeStatus(staffId, _inactiveStatus);

  /// `PATCH /api/v1/staff/{staffId}/status` with `ACTIVE` (Managers).
  Future<StaffMember> reactivate(String staffId) =>
      _changeStatus(staffId, _activeStatus);

  Future<StaffMember> _changeStatus(String staffId, String status) => _member(
      () => _patchJson('${_onePath(staffId)}/status', {'status': status}));

  /// `DELETE /api/v1/staff/{staffId}/lock` (Managers): clears a lock from
  /// 5 wrong passwords.
  Future<StaffMember> unlock(String staffId) =>
      _member(() => _delete('${_onePath(staffId)}/lock'));

  /// `DELETE /api/v1/collectors/{staffId}/device`: frees a
  /// collector's registered phone and signs them out everywhere; their next
  /// sign-in registers the new phone. Agents for their own branch,
  /// Managers for all. Answers 204.
  Future<void> releaseDevice(String staffId) async {
    final http.Response response;
    try {
      response = await _delete(
        '$collectorsPath/${Uri.encodeComponent(staffId)}/device',
      ).timeout(timeout);
    } on TimeoutException {
      throw const ApiException(ApiFailure.network);
    } on http.ClientException {
      throw const ApiException(ApiFailure.network);
    }
    if (response.statusCode != 204 && response.statusCode != 200) {
      throw ApiException.fromResponse(response.statusCode, response.body);
    }
  }
}

/// A message for a failed staff action. The backend's 409 reasons are
/// written for staff ("You cannot deactivate your own account", "Branch
/// Tarkwa already has an active agent", …), so they're shown as they are,
/// with clearer words for the duplicate checks.
String staffActionErrorMessage(Object error) {
  if (error is! ApiException) return 'Something went wrong. Try again.';
  final message = error.message?.trim() ?? '';
  final lower = message.toLowerCase();
  if (error.failure == ApiFailure.conflict) {
    if (lower.contains('phone number already')) {
      return 'Another staff member already uses this phone number.';
    }
    if (lower.contains('email already')) {
      return 'Another staff member already uses this email address.';
    }
    if (lower.contains('staff already exist')) {
      return 'Another staff member has this name and date of birth.';
    }
  }
  if (error.failure == ApiFailure.notFound) {
    return 'This staff member no longer exists.';
  }
  if ((error.failure == ApiFailure.conflict ||
          error.failure == ApiFailure.validation ||
          error.failure == ApiFailure.forbidden) &&
      message.isNotEmpty) {
    return message.endsWith('.') ? message : '$message.';
  }
  return switch (error.failure) {
    ApiFailure.forbidden => 'Only managers can do this.',
    ApiFailure.network =>
      "Couldn't reach the server. Check your connection and try again.",
    ApiFailure.server => 'The server had a problem. Try again in a few minutes.',
    ApiFailure.notConfigured =>
      'This build has no server address. It needs to be rebuilt with '
          'API_BASE_URL.',
    ApiFailure.unauthorized => 'Your session has ended. Sign in again.',
    _ => "The server sent a response the app didn't understand.",
  };
}

/// A message for a failed add-staff call, and the step to fix it in.
///
/// The backend's 409 messages are matched by their text, which is all it
/// sends. Anything unrecognised is shown as the backend wrote it.
(String, AddStaffStep?) addStaffErrorMessage(Object error) {
  if (error is! ApiException) {
    return ('Something went wrong. Try again.', null);
  }
  final message = error.message ?? '';
  final lower = message.toLowerCase();
  switch (error.failure) {
    case ApiFailure.conflict:
      if (lower.contains('phone number')) {
        return (
          'Another staff member already uses this phone number.',
          AddStaffStep.contact,
        );
      }
      if (lower.contains('email')) {
        return (
          'Another staff member already uses this email address.',
          AddStaffStep.contact,
        );
      }
      if (lower.contains('active agent')) {
        return (
          '$message. A branch can have only one active agent.',
          AddStaffStep.roleAndBranch,
        );
      }
      if (lower.contains('branch not found')) {
        return (
          "That branch doesn't exist any more. Choose another.",
          AddStaffStep.roleAndBranch,
        );
      }
      if (lower.contains('staff already exist')) {
        return (
          'A staff member with this name and date of birth already exists. '
              'If the connection dropped while adding them, they were '
              'probably added.',
          AddStaffStep.personal,
        );
      }
      return (
        message.isEmpty
            ? 'This staff member clashes with an existing record.'
            : message,
        null,
      );
    case ApiFailure.validation:
      return (
        message.isEmpty ? 'The server rejected one of the details.' : message,
        null,
      );
    case ApiFailure.forbidden:
      return ('Only managers can add staff.', null);
    case ApiFailure.network:
      return (
        "Couldn't reach the server. Check your connection and try again.",
        null,
      );
    case ApiFailure.server:
      return ('The server had a problem. Try again in a few minutes.', null);
    case ApiFailure.notConfigured:
      return (
        'This build has no server address. It needs to be rebuilt with '
            'API_BASE_URL.',
        null,
      );
    case ApiFailure.unauthorized:
      return ('Your session has ended. Sign in again.', null);
    case ApiFailure.notFound:
    case ApiFailure.unexpectedResponse:
      return (
        message.isEmpty
            ? "The server sent a response the app didn't understand."
            : message,
        null,
      );
  }
}
