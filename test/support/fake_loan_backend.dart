import 'dart:convert';

import 'package:cash_client_desktop/loans/loan_api.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'fakes.dart';

/// The loan endpoints: products (and the Managers' edits),
/// applications (apply, list, read, approve, reject), a member's loans, one
/// loan, and the portfolio's active loans. Reviews change the records the
/// way the backend does. [actionStatus] makes applying and reviewing fail
/// with that status and [actionMessage]; [dropApply] loses the next
/// apply's answer.
class FakeLoanBackend {
  FakeLoanBackend();

  final requests = <http.Request>[];
  int? actionStatus;
  String actionMessage = 'Not allowed';

  /// The error body's `code` for a refused action.
  String? actionCode;
  bool dropApply = false;

  List<Map<String, dynamic>> products = [
    productJson(),
    productJson(id: 2, name: 'Emergency loan', rate: 30, min: 100, max: 1000,
        maxTerm: 3, feeType: 'FLAT', fee: 10, guarantors: 0, active: false),
  ];
  final applications = <Map<String, dynamic>>[
    loanApplicationJson(guarantors: [
      {'memberId': 'm-9', 'name': 'Kofi Mensah'},
    ]),
    loanApplicationJson(id: 'app-2', memberId: 'm-2', memberName: 'Kojo Addo',
        amount: 800, term: 3, status: 'REJECTED', rejectionReason: 'Too soon'),
  ];
  final memberLoans = <String, List<Map<String, dynamic>>>{
    'm-1': [loanJson()],
  };
  List<Map<String, dynamic>> portfolio = [
    {
      'loanId': 'loan-1',
      'memberId': 'm-1',
      'memberName': 'Ama Owusu',
      'branchName': 'Tarkwa',
      'productName': 'Salary advance',
      'disbursementDate': '2026-10-24',
      'amount': 2000,
      'totalToRepay': 2240,
      'paid': 373.33,
      'outstanding': 1866.65,
      'overdue': 0,
      'nextDueDate': '2026-12-24',
    },
    {
      'loanId': 'loan-2',
      'memberId': 'm-5',
      'memberName': 'Esi Boateng',
      'branchName': 'Accra',
      'productName': 'Salary advance',
      'disbursementDate': '2026-08-01',
      'amount': 1000,
      'totalToRepay': 1100,
      'paid': 200,
      'outstanding': 900,
      'overdue': 183.33,
      'nextDueDate': '2026-11-01',
    },
  ];

  /// The JSON body of the last request whose path ends with [ending].
  /// The body of the last change (not a read) to a path ending in [ending].
  Map<String, dynamic>? lastBody(String ending) {
    final r = requests.lastWhere(
        (r) => r.method != 'GET' && r.url.path.endsWith(ending));
    return r.body.isEmpty ? null : jsonDecode(r.body) as Map<String, dynamic>;
  }

  List<String> get posts => [
        for (final r in requests)
          if (r.method != 'GET') '${r.method} ${r.url.path}',
      ];

  late final http.Client _client = MockClient((request) async {
    requests.add(request);
    final path = request.url.path;
    final segments = request.url.pathSegments;
    final q = request.url.queryParameters;
    http.Response json(Object body, [int status = 200]) =>
        http.Response(jsonEncode(body), status);

    final onProducts = path == LoanApi.productsPath ||
        path.startsWith('${LoanApi.productsPath}/');
    if (onProducts && request.method == 'GET') return json(products);
    if (onProducts) {
      final body = jsonDecode(request.body) as Map<String, dynamic>;
      final isNew = request.method == 'POST';
      final id = isNew ? products.length + 1 : int.parse(segments.last);
      final saved = productJson(
        id: id,
        name: body['name'] as String,
        rate: body['interestRatePercent'] as num,
        min: body['minAmount'] as num,
        max: body['maxAmount'] as num,
        maxTerm: body['maxTermMonths'] as int,
        feeType: body['processingFeeType'] as String,
        fee: body['processingFeeValue'] as num,
        guarantors: body['guarantorsRequired'] as int,
        active: body['active'] as bool,
      );
      products = [...products.where((p) => p['id'] != id), saved];
      return json(saved, isNew ? 201 : 200);
    }
    if (path == LoanApi.applicationsPath && request.method == 'POST') {
      if (dropApply) {
        dropApply = false;
        throw http.ClientException('connection dropped');
      }
      final failing = actionStatus;
      if (failing != null) return http.Response(errorBody(failing, actionMessage, code: actionCode), failing);
      final body = jsonDecode(request.body) as Map<String, dynamic>;
      final created = loanApplicationJson(
        id: 'app-${applications.length + 1}',
        memberId: body['memberId'] as String,
        productId: body['productId'] as int,
        amount: body['amount'] as num,
        term: body['termMonths'] as int,
      );
      applications.insert(0, created);
      return json(created, 201);
    }
    if (path == LoanApi.applicationsPath) {
      final matching = applications.where((a) =>
          (q['status'] == null || a['status'] == q['status']) &&
          (q['memberId'] == null || a['memberId'] == q['memberId'])).toList();
      return http.Response(pagedJson(matching), 200);
    }
    if (path.startsWith('${LoanApi.applicationsPath}/') &&
        request.method == 'PATCH') {
      return _review(request, segments);
    }
    if (path.startsWith('${LoanApi.applicationsPath}/')) {
      final a = applications.where((a) => a['id'] == segments.last).firstOrNull;
      return a == null ? http.Response(errorBody(404, 'Loan application not found'), 404) : json(a);
    }
    if (path.startsWith('${LoanApi.memberLoansPath}/') &&
        path.endsWith('/loans')) {
      return json(memberLoans[segments[segments.length - 2]] ?? []);
    }
    if (path.startsWith('${LoanApi.loanPath}/')) {
      for (final loans in memberLoans.values) {
        for (final l in loans) {
          if (l['id'] == segments.last) return json(l);
        }
      }
      return json(loanJson(id: segments.last));
    }
    if (path == LoanApi.portfolioPath) {
      return json({'loans': portfolio, 'activeLoans': portfolio.length});
    }
    return http.Response(errorBody(404, 'Not found'), 404);
  });

  /// `PATCH /api/v1/loan-applications/{id}/status`.
  http.Response _review(http.Request request, List<String> segments) {
    final failing = actionStatus;
    if (failing != null) {
      return http.Response(errorBody(failing, actionMessage, code: actionCode), failing);
    }
    final id = segments[segments.length - 2];
    final a = applications.where((a) => a['id'] == id).first;
    final body = jsonDecode(request.body) as Map<String, dynamic>;
    final approve = body['status'] == 'APPROVED';
    a['status'] = body['status'];
    a['reviewedBy'] = 'STF0012';
    if (approve) {
      a['approvedAmount'] = body['approvedAmount'] ?? a['requestedAmount'];
      a['loanId'] = 'loan-9';
    } else {
      a['rejectionReason'] = body['reason'];
    }
    return http.Response(jsonEncode(a), 200);
  }

  late final LoanApi api = LoanApi(baseUrl: testBaseUrl, client: _client);
}
