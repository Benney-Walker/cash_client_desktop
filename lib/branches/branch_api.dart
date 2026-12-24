import 'dart:convert';

import 'package:http/http.dart' as http;

import '../api/api_call.dart';
import '../api/endpoint.dart';
import 'branch.dart';

/// Reads the branch list (for the branch pickers and the Branches page) and
/// adds branches. [client] should be the app's `AuthenticatedClient`.
class BranchApi {
  BranchApi({
    required this._baseUrl,
    required this._client,
    this.timeout = const Duration(seconds: 20),
  });

  /// `GET` lists every branch's id and name (CASH_CLIENT_DESKTOP.md
  /// section 16); `POST` adds one, Managers only (section 32).
  static const branchesPath = '/api/v1/branches';

  final String _baseUrl;
  final http.Client _client;
  final Duration timeout;

  /// `GET /api/v1/branches`: every branch, sorted by name.
  Future<List<Branch>> fetchBranches() async {
    final response = await sendChecked(
      () => _client.get(
        apiUri(_baseUrl, branchesPath),
        headers: const {'Accept': 'application/json'},
      ),
      timeout: timeout,
    );
    final json = decodeJson(response.body);
    if (json is! List) throw unexpectedOk();
    return json.map(Branch.fromJson).whereType<Branch>().toList()
      ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
  }

  /// `POST /api/v1/branches` (Managers; answers 201 with the
  /// new branch's id and name). The backend trims both fields and refuses
  /// a name another branch already has, whatever the case (409).
  Future<Branch> addBranch({
    required String name,
    required String location,
  }) async {
    final response = await sendChecked(
      () => _client.post(
        apiUri(_baseUrl, branchesPath),
        headers: const {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({'name': name, 'location': location}),
      ),
      timeout: timeout,
    );
    return Branch.fromJson(decodeJson(response.body)) ??
        (throw unexpectedOk());
  }
}
