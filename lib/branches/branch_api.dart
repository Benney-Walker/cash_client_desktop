import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../api/api_call.dart';
import '../api/api_exception.dart';
import '../api/endpoint.dart';
import 'branch.dart';

/// Reads the branch list (for the branch pickers and the Branches page) and
/// adds branches. [client] should be the app's `AuthenticatedClient`.
class BranchApi {
  BranchApi({
    required String baseUrl,
    required http.Client client,
    this.timeout = const Duration(seconds: 20),
  })  : _baseUrl = baseUrl,
        _client = client;

  /// Every branch's id and name (CASH_CLIENT_DESKTOP.md section 16).
  static const branchesPath = '/api/branch/v1/all';

  /// Administrators add a branch here (CASH_CLIENT_DESKTOP.md section 32).
  static const addBranchPath = '/api/admin/v1/branches';

  final String _baseUrl;
  final http.Client _client;
  final Duration timeout;

  /// `GET /api/branch/v1/all`: every branch, sorted by name.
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

  /// `POST /api/admin/v1/branches` (Administrators; answers 201 with the
  /// new branch's id and name). The backend trims both fields and refuses
  /// a name another branch already has, whatever the case (409).
  Future<Branch> addBranch({
    required String name,
    required String location,
  }) async {
    final http.Response response;
    try {
      response = await _client
          .post(
            apiUri(_baseUrl, addBranchPath),
            headers: const {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: jsonEncode({'name': name, 'location': location}),
          )
          .timeout(timeout);
    } on TimeoutException {
      throw const ApiException(ApiFailure.network);
    } on http.ClientException {
      throw const ApiException(ApiFailure.network);
    }
    if (response.statusCode != createdStatus &&
        response.statusCode != okStatus) {
      throw ApiException.fromResponse(response.statusCode, response.body);
    }
    return Branch.fromJson(decodeJson(response.body)) ??
        (throw unexpectedOk());
  }

  static const int createdStatus = 201;
  static const int okStatus = 200;
}
