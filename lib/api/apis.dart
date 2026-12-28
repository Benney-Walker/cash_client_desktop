import 'package:http/http.dart' as http;

import '../approvals/approval_api.dart';
import '../branches/branch_api.dart';
import '../collectors/collector_api.dart';
import '../dashboard/dashboard_api.dart';
import '../financial_settings/financial_settings_api.dart';
import '../loans/loan_api.dart';
import '../reports/report_api.dart';
import '../members/member_api.dart';
import '../staff/staff_api.dart';
import '../submissions/submission_api.dart';
import '../transactions/transaction_api.dart';
import 'server_ping_api.dart';

/// The backend APIs the signed-in app uses, passed down together so each new
/// one doesn't add a parameter to every screen on the way.
class Apis {
  const Apis({
    required this.staff,
    required this.members,
    required this.branches,
    required this.transactions,
    required this.submissions,
    required this.approvals,
    required this.dashboard,
    required this.collectors,
    required this.loans,
    required this.reports,
    required this.financialSettings,
    this.serverPing,
  });

  /// Every API on [baseUrl] through [client], which should be the app's
  /// `AuthenticatedClient`. [pingClient], without tokens, keeps the server
  /// awake.
  factory Apis.connect({
    required String baseUrl,
    required http.Client client,
    required http.Client pingClient,
  }) =>
      Apis(
        staff: StaffApi(baseUrl: baseUrl, client: client),
        members: MemberApi(baseUrl: baseUrl, client: client),
        branches: BranchApi(baseUrl: baseUrl, client: client),
        transactions: TransactionApi(baseUrl: baseUrl, client: client),
        submissions: SubmissionApi(baseUrl: baseUrl, client: client),
        approvals: ApprovalApi(baseUrl: baseUrl, client: client),
        dashboard: DashboardApi(baseUrl: baseUrl, client: client),
        collectors: CollectorApi(baseUrl: baseUrl, client: client),
        loans: LoanApi(baseUrl: baseUrl, client: client),
        reports: ReportApi(baseUrl: baseUrl, client: client),
        financialSettings:
            FinancialSettingsApi(baseUrl: baseUrl, client: client),
        serverPing: ServerPingApi(baseUrl: baseUrl, client: pingClient),
      );

  final StaffApi staff;
  final MemberApi members;
  final BranchApi branches;
  final TransactionApi transactions;
  final SubmissionApi submissions;
  final ApprovalApi approvals;
  final DashboardApi dashboard;
  final CollectorApi collectors;
  final LoanApi loans;
  final ReportApi reports;
  final FinancialSettingsApi financialSettings;

  /// Keeps the server awake while signed in; null in tests that don't
  /// need it.
  final ServerPingApi? serverPing;
}
