import 'package:http/http.dart' as http;

import '../api/api_call.dart';
import '../api/api_exception.dart';
import '../api/endpoint.dart';
import '../api/paged.dart';
import '../common/dates.dart';
import '../submissions/unsubmitted_day.dart';
import 'dashboard_models.dart';

export 'dashboard_models.dart';

/// What the dashboard reads. There are no dashboard endpoints on the
/// backend, so every figure comes from an existing one: the report
/// endpoints for money and loans, and the total of a list for each
/// waiting count. The backend scopes each to an Agent's branch where it
/// applies.
class DashboardApi {
  DashboardApi({
    required this._baseUrl,
    required this._client,
    this.timeout = const Duration(seconds: 20),
  });

  static const transactionsReportPath = '/api/v1/reports/transactions';
  static const collectionsReportPath = '/api/v1/reports/collector-collections';
  static const loanPortfolioPath = '/api/v1/reports/loan-portfolio';
  static const submissionsPath = '/api/v1/collector-submissions';
  static const kycReviewsPath = '/api/v1/kyc-reviews';
  static const memberUpdatesPath = '/api/v1/member-update-requests';
  static const loanApplicationsPath = '/api/v1/loan-applications';
  static const membersPath = '/api/v1/members';
  static const unsubmittedPath = '/api/v1/unsubmitted-collections';

  final String _baseUrl;
  final http.Client _client;
  final Duration timeout;

  Future<Object?> _get(String path, Map<String, String> query) async {
    final response = await sendChecked(
      () => _client.get(
        apiUri(_baseUrl, path, query),
        headers: const {'Accept': 'application/json'},
      ),
      timeout: timeout,
    );
    return decodeJson(response.body);
  }

  static Map<String, String> _range(DateTime from, DateTime to, String? branchId) =>
      {
        'from': isoDate(from),
        'to': isoDate(to),
        'branchId': ?branchId,
      };

  /// `GET /api/v1/reports/transactions`.
  Future<TransactionSummary> transactions(
    DateTime from,
    DateTime to, {
    String? branchId,
  }) async =>
      TransactionSummary.fromJson(
        await _get(transactionsReportPath, _range(from, to, branchId)),
      ) ??
      (throw unexpectedOk());

  /// `GET /api/v1/reports/collector-collections`.
  Future<CollectionsSummary> collections(
    DateTime from,
    DateTime to, {
    String? branchId,
  }) async =>
      CollectionsSummary.fromJson(
        await _get(collectionsReportPath, _range(from, to, branchId)),
      ) ??
      (throw unexpectedOk());

  /// `GET /api/v1/reports/loan-portfolio`.
  Future<LoanPortfolioSummary> loanPortfolio({String? branchId}) async =>
      LoanPortfolioSummary.fromJson(
        await _get(loanPortfolioPath, {'branchId': ?branchId}),
      ) ??
      (throw unexpectedOk());

  /// The total of a paged list, read with a page of one.
  Future<int> _count(String path, Map<String, String> query) async {
    final page = PagedResult.fromJson(
      await _get(path, {...query, 'page': '0', 'size': '1'}),
      (entry) => entry,
    );
    return page?.totalElements ?? (throw unexpectedOk());
  }

  /// Collectors' handed-in days still waiting to be counted.
  Future<int> submissionsWaiting() =>
      _count(submissionsPath, {'status': 'SUBMITTED'});

  /// Collectors' days before [today] not handed in yet (banking PR #46;
  /// Managers every branch, Agents their own). A backend without the list
  /// (404) counts none, so the rest of "Waiting for you" still adds up.
  Future<int> missedCollectorDays(DateTime today) async {
    final Object? rows;
    try {
      rows = await _get(unsubmittedPath, const {});
    } on ApiException catch (error) {
      if (error.failure == ApiFailure.notFound) return 0;
      rethrow;
    }
    if (rows is! List) throw unexpectedOk();
    final startOfToday = DateTime(today.year, today.month, today.day);
    return rows
        .map(UnsubmittedDay.fromJson)
        .whereType<UnsubmittedDay>()
        .where((day) => day.date.isBefore(startOfToday))
        .length;
  }

  /// ID documents waiting for review (Managers: every branch; Agents: their
  /// own branch's members).
  Future<int> idDocumentsToReview() =>
      _count(kycReviewsPath, {'status': 'MANUAL_REVIEW'});

  /// Member update requests waiting (Managers).
  Future<int> memberUpdatesWaiting() =>
      _count(memberUpdatesPath, {'status': 'PENDING'});

  /// Loan applications waiting for a Manager.
  Future<int> loanApplicationsWaiting() =>
      _count(loanApplicationsPath, {'status': 'PENDING'});

  /// Members registered but not yet active (their ID isn't verified).
  /// Agents: their branch; Managers: [branchId] or every branch.
  Future<int> pendingMembers({String? branchId}) => _count(membersPath, {
        'status': 'PENDING',
        'branchId': ?branchId,
      });
}
