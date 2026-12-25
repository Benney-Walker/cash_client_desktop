import 'dart:convert';

import 'package:cash_client_desktop/branches/branch_api.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

/// The branch list and add-branch endpoints. Adding puts the branch in the
/// list, the way the backend does, unless [addStatus] says otherwise.
class FakeBranchBackend {
  static const String baseUrl = 'https://api.test.example';

  final List<Map<String, Object>> branches = [
    {'id': 'b-tarkwa', 'name': 'Tarkwa'},
    {'id': 'b-prestea', 'name': 'Prestea'},
  ];

  final List<http.Request> requests = [];
  int listStatus = 200;
  int addStatus = 201;
  String addMessage = 'A branch with this name already exists';
  bool dropAddConnection = false;

  late final BranchApi api = BranchApi(
    baseUrl: baseUrl,
    client: MockClient(_handle),
  );

  List<Map<String, dynamic>> get addBodies => [
        for (final request in requests)
          if (request.method == 'POST')
            jsonDecode(request.body) as Map<String, dynamic>,
      ];

  Future<http.Response> _handle(http.Request request) async {
    requests.add(request);
    final onBranches = request.url.path == BranchApi.branchesPath;
    if (onBranches && request.method == 'GET') {
      if (listStatus != 200) {
        return _error(listStatus, 'Server error');
      }
      return http.Response(jsonEncode(branches), 200);
    }
    if (onBranches && request.method == 'POST') {
      if (dropAddConnection) {
        throw http.ClientException('connection reset');
      }
      if (addStatus != 201) {
        return _error(addStatus, addMessage);
      }
      final body = jsonDecode(request.body) as Map<String, dynamic>;
      final added = {
        'id': 'b-${branches.length + 1}',
        'name': body['name'] as String,
      };
      branches.add(added);
      return http.Response(jsonEncode(added), 201);
    }
    return _error(404, 'Not found');
  }

  http.Response _error(int status, String message) => http.Response(
        jsonEncode({
          'timestamp': '2026-12-04T18:00:00',
          'status': status,
          'error': 'Error',
          'message': message,
          'path': '/api',
        }),
        status,
      );
}
