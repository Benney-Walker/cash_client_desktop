import 'dart:convert';

import 'package:cash_client_desktop/branches/branch_api.dart';
import 'package:cash_client_desktop/staff/staff_api.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'fakes.dart';

/// A staff backend: add-staff, the branch list, and the staff list with
/// its actions. Add-staff answers [addStatus] with [addBody] (201 with the
/// new staff record by default). The actions change [staff] the way the
/// backend does and answer with the changed record. Set [actionStatus] to
/// make every action fail with that status and [actionMessage].
class FakeStaffBackend {
  FakeStaffBackend({
    this.branchesStatus = 200,
    this.addStatus = 201,
    String? addBody,
    List<Map<String, Object?>>? staff,
  })  : addBody = addBody ?? jsonEncode(addedStaff()),
        staff = staff ?? defaultStaff();

  int branchesStatus;
  int addStatus;
  String addBody;
  int listStatus = 200;
  int? actionStatus;
  String actionMessage = 'Not allowed';

  /// The error body's `code` for a refused action.
  String? actionCode;

  final requests = <http.Request>[];
  final List<Map<String, Object?>> staff;

  String branches = defaultBranchesJson();

  /// The record add-staff answers with by default.
  static Map<String, Object?> addedStaff() =>
      staffJson('STF0060', 'Abena', 'Owusu');

  static List<Map<String, Object?>> defaultStaff() => [
        staffJson('STF0012', 'Kofi', 'Mensah', roles: ['MANAGER']),
        staffJson('STF0020', 'Efua', 'Asante'),
        staffJson('STF0031', 'Yaw', 'Boateng',
            roles: ['COLLECTOR'], deviceRegisteredAt: '2026-11-02T09:15:00'),
        staffJson('STF0044', 'Akosua', 'Darko',
            roles: ['COLLECTOR'], lockedAt: '2026-11-23T16:40:00'),
        staffJson('STF0050', 'Kwame', 'Owusu', status: 'INACTIVE'),
      ];

  Map<String, Object?>? _find(String id) {
    for (final s in staff) {
      if (s['staffId'] == id) return s;
    }
    return null;
  }

  http.Response _record(Map<String, Object?> s) =>
      http.Response(jsonEncode(s), 200);

  late final http.Client _client = MockClient((request) async {
    requests.add(request);
    final path = request.url.path;
    final id = Uri.decodeComponent(request.url.pathSegments.last);
    if (path.endsWith(BranchApi.branchesPath)) {
      return http.Response(
        branchesStatus == 200 ? branches : errorBody(branchesStatus, 'Not found'),
        branchesStatus,
      );
    }
    // After "api" and "v1": staff[/{id}[/roles|/status|/lock]] or
    // collectors/{id}/device.
    final route = request.url.pathSegments.skip(2).toList();
    final method = request.method;
    if (route.length == 1 && route.first == 'staff') {
      if (method == 'POST') {
        return http.Response(addBody, addStatus);
      }
      return listStatus == 200
          ? http.Response(jsonEncode(staff), 200)
          : http.Response(errorBody(listStatus, 'Failed'), listStatus);
    }
    if (route.length == 2 && route.first == 'staff' && method == 'GET') {
      final s = _find(id);
      if (s == null) {
        return http.Response(errorBody(404, 'Not found'), 404);
      }
      return _record(s);
    }

    // Actions: the staff ID is the segment after "staff" or "collectors".
    if (route.length < 2) {
      return http.Response(errorBody(404, 'Not found'), 404);
    }
    final s = _find(Uri.decodeComponent(route[1]));
    if (s == null) return http.Response(errorBody(404, 'Not found'), 404);
    final failing = actionStatus;
    if (failing != null) {
      return http.Response(errorBody(failing, actionMessage, code: actionCode), failing);
    }
    final action = route.length > 2 ? route[2] : '';
    if (route.first == 'staff' && action == '' && method == 'PUT') {
      s.addAll((jsonDecode(request.body) as Map<String, dynamic>)
        ..remove('middleName'));
      return _record(s);
    }
    if (action == 'roles' && method == 'PUT') {
      s['roles'] = (jsonDecode(request.body) as Map<String, dynamic>)['roles'];
      return _record(s);
    }
    if (action == 'status' && method == 'PATCH') {
      s['status'] =
          (jsonDecode(request.body) as Map<String, dynamic>)['status'];
      return _record(s);
    }
    if (action == 'lock' && method == 'DELETE') {
      s['lockedAt'] = null;
      return _record(s);
    }
    if (route.first == 'collectors' && action == 'device' &&
        method == 'DELETE') {
      s['deviceRegisteredAt'] = null;
      return _record(s);
    }
    return http.Response(errorBody(404, 'Not found'), 404);
  });

  late final StaffApi api = StaffApi(baseUrl: testBaseUrl, client: _client);
  late final BranchApi branchApi =
      BranchApi(baseUrl: testBaseUrl, client: _client);

  /// The JSON body of the last add-staff request.
  Map<String, dynamic> get lastAdd => jsonDecode(
        requests
            .lastWhere((r) =>
                r.method == 'POST' && r.url.path == StaffApi.staffPath)
            .body,
      ) as Map<String, dynamic>;

  /// The paths of the requests other than the list and branch reads.
  List<String> get actionPaths => [
        for (final r in requests)
          if (!(r.method == 'GET' && r.url.path == StaffApi.staffPath) &&
              !r.url.path.endsWith(BranchApi.branchesPath))
            '${r.method} ${r.url.path}',
      ];
}
