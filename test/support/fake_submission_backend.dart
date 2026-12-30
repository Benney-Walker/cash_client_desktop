import 'dart:convert';

import 'package:cash_client_desktop/submissions/submission_api.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'fakes.dart';

/// A daily-submissions backend. Approve takes the next answer from
/// [approveAnswers]; when those run out it approves (refusing a short count
/// as the backend does). An answer of null means the connection drops.
class FakeSubmissionBackend {
  final waiting = <Map<String, dynamic>>[];
  final approved = <Map<String, dynamic>>[];
  final approveAnswers = <(int, String)?>[];

  /// (submissionId, countedAmount) of every approval sent.
  final approvals = <(String, num)>[];
  final listCalls = <(String, int)>[];

  /// Days not handed in yet (`GET /api/v1/unsubmitted-collections`), or
  /// 404 while null, as a backend without the list answers.
  List<Map<String, dynamic>>? unsubmitted = [];
  int unsubmittedCalls = 0;

  static Map<String, dynamic> unsubmittedJson(
    String date, {
    String collector = 'Kofi Asare',
    String branch = 'Tarkwa',
    int payments = 2,
    num amount = 200,
    int failedCount = 0,
  }) =>
      {
        'collectorStaffId': 'PC900101',
        'collectorName': collector,
        'branchId': 'b-tarkwa',
        'branchName': branch,
        'date': date,
        'paymentCount': payments,
        'amount': amount,
        'failedCount': failedCount,
        'failedAmount': 0,
      };

  static Map<String, dynamic> submissionJson(
    String id, {
    String collector = 'Yaw Owusu',
    num expected = 2310,
    String status = 'SUBMITTED',
    int failedCount = 0,
    num failedAmount = 0,
    num? counted,
    num? overage,
    String? day = '2026-11-24',
  }) =>
      {
        'submissionId': id,
        'collectorStaffId': 'STF0031',
        'collectorName': collector,
        'branchName': 'Tarkwa',
        'status': status,
        'collectionDate': day,
        'submittedAt': '2026-11-24T16:40:00',
        'paymentCount': 2,
        'expectedAmount': expected,
        'failedCount': failedCount,
        'failedAmount': failedAmount,
        'countedAmount': counted,
        'overageAmount': overage,
        'approvedByStaffId': status == 'APPROVED' ? 'STF0012' : null,
        'approvedAt': status == 'APPROVED' ? '2026-11-24T17:00:00' : null,
        'payments': [
          {
            'transactionId': 'p1',
            'type': 'SAVINGS',
            'accountNumber': '2004567',
            'memberName': 'Ama Mensah',
            'amount': 50,
            'status': 'COMPLETED',
            'failureReason': null,
            'createdAt': '2026-11-24T09:12:00',
          },
          {
            'transactionId': 'p2',
            'type': 'SHARES',
            'accountNumber': '1001234',
            'memberName': 'Kofi Boateng',
            'amount': 20,
            'status': 'FAILED',
            'failureReason': 'Account is INACTIVE',
            'createdAt': '2026-11-24T10:30:00',
          },
        ],
      };

  Map<String, dynamic>? _find(String id) {
    for (final s in [...waiting, ...approved]) {
      if (s['submissionId'] == id) return s;
    }
    return null;
  }

  late final http.Client _client = MockClient((request) async {
    final path = request.url.path;
    if (path == SubmissionApi.unsubmittedPath) {
      unsubmittedCalls++;
      final rows = unsubmitted;
      return rows == null
          ? http.Response(errorBody(404, 'Not found'), 404)
          : http.Response(jsonEncode(rows), 200);
    }
    if (!path.startsWith(SubmissionApi.path)) {
      return http.Response(errorBody(404, 'Not found'), 404);
    }
    final rest = path.substring(SubmissionApi.path.length);
    if (rest.isEmpty) {
      final status = request.url.queryParameters['status'] ?? 'SUBMITTED';
      final page = int.parse(request.url.queryParameters['page'] ?? '0');
      listCalls.add((status, page));
      final rows = status == 'APPROVED' ? approved : waiting;
      return http.Response(
        pagedJson(rows, page: page, size: SubmissionApi.pageSize),
        200,
      );
    }
    final parts = rest.split('/').where((p) => p.isNotEmpty).toList();
    final submission = _find(parts.first);
    if (submission == null) {
      return http.Response(errorBody(404, 'Submission not found'), 404);
    }
    if (parts.length == 2 &&
        parts[1] == 'status' &&
        request.method == 'PATCH') {
      final sent = jsonDecode(request.body) as Map;
      if (sent['status'] != 'APPROVED') {
        return http.Response(errorBody(400, 'status must be APPROVED'), 400);
      }
      final counted = sent['countedAmount'] as num;
      approvals.add((parts.first, counted));
      if (approveAnswers.isNotEmpty) {
        final answer = approveAnswers.removeAt(0);
        if (answer == null) throw http.ClientException('connection dropped');
        return http.Response(answer.$2, answer.$1);
      }
      final expected = submission['expectedAmount'] as num;
      if (counted < expected) {
        return http.Response(
          errorBody(409, 'The cash counted is short of the expected amount'),
          409,
        );
      }
      final done = {
        ...submission,
        'status': 'APPROVED',
        'countedAmount': counted,
        'overageAmount': counted - expected,
        'approvedByStaffId': 'STF0012',
        'approvedAt': '2026-11-24T17:00:00',
      };
      waiting.removeWhere((s) => s['submissionId'] == parts.first);
      approved.insert(0, done);
      return http.Response(jsonEncode(done), 200);
    }
    return http.Response(jsonEncode(submission), 200);
  });

  late final SubmissionApi api =
      SubmissionApi(baseUrl: testBaseUrl, client: _client);
}
