import 'dart:convert';
import 'dart:typed_data';

import 'package:cash_client_desktop/api/apis.dart';
import 'package:cash_client_desktop/api/server_ping_api.dart';
import 'package:cash_client_desktop/auth/auth_api.dart';
import 'package:cash_client_desktop/auth/auth_session.dart';
import 'package:cash_client_desktop/members/member_api.dart';
import 'package:cash_client_desktop/settings/app_info.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'fake_approval_backend.dart';
import 'fake_collector_backend.dart';
import 'fake_dashboard_backend.dart';
import 'fake_financial_settings_backend.dart';
import 'fake_loan_backend.dart';
import 'fake_member_backend.dart';
import 'fake_report_backend.dart';
import 'fake_staff_backend.dart';
import 'fake_submission_backend.dart';
import 'fake_transaction_backend.dart';

export 'fake_approval_backend.dart';
export 'fake_collector_backend.dart';
export 'fake_dashboard_backend.dart';
export 'fake_financial_settings_backend.dart';
export 'fake_loan_backend.dart';
export 'fake_member_backend.dart';
export 'fake_refresh_api.dart';
export 'fake_report_backend.dart';
export 'fake_staff_backend.dart';
export 'fake_submission_backend.dart';
export 'fake_transaction_backend.dart';
export 'memory_sidebar_state_store.dart';
export 'memory_theme_mode_store.dart';
export 'seen_upload.dart';

const testAppInfo = AppInfo(
  version: '1.0.0',
  buildNumber: '1',
  apiBaseUrl: 'https://api.test.example',
);

const testBaseUrl = 'https://api.example.test';

/// A login response body in the backend's shape.
String loginBody({
  List<String> roles = const ['MANAGER'],
  String refreshToken = 'refresh-token',
}) =>
    jsonEncode({
      'staffName': 'KOFI MENSAH',
      'roles': roles,
      'authToken': 'access-token',
      'refreshToken': refreshToken,
    });

/// The backend's error body, with its specific [code] when given.
String errorBody(int status, String message, {String? code}) => jsonEncode({
      'timestamp': '2026-11-13T12:00:00Z',
      'status': status,
      'error': 'Error',
      'message': message,
      'path': '/api/v1/auth/staff/login',
      'code': ?code,
    });

/// The backend's validation failure: 400, the field messages as `message`,
/// and no `code`.
String validationBody(Map<String, String> fieldMessages) => jsonEncode({
      'timestamp': '2026-11-13T12:00:00Z',
      'status': 400,
      'error': 'Bad Request',
      'message': fieldMessages,
      'path': '/api/v1/auth/staff/login',
    });

/// An [AuthApi] whose login endpoint always answers with [status] and
/// [body]. [requests] collects what the app sent.
AuthApi fakeAuthApi(
  int status,
  String body, {
  List<http.Request>? requests,
}) {
  return AuthApi(
    baseUrl: testBaseUrl,
    client: MockClient((request) async {
      requests?.add(request);
      return http.Response(body, status,
          headers: {'content-type': 'application/json'});
    }),
  );
}

/// A signed-in agent, for widget tests that need one.
const agentSession = AuthSession(
  staffId: 'STF0020',
  staffName: 'EFUA ASANTE',
  roles: ['AGENT'],
  accessToken: 'access-token',
  refreshToken: 'refresh-token',
);

/// A signed-in manager, for widget tests that need a session.
const adminSession = AuthSession(
  staffId: 'STF0012',
  staffName: 'KOFI MENSAH',
  roles: ['MANAGER'],
  accessToken: 'access-token',
  refreshToken: 'refresh-token',
);

/// A page as the backend sends it (Spring's `PagedModel`), with
/// [MemberApi.pageSize] items a page.
String pagedJson(
  List<Map<String, dynamic>> content, {
  int page = 0,
  int? total,
  int size = MemberApi.pageSize,
}) {
  final all = total ?? content.length;
  return jsonEncode({
    'content': content,
    'page': {
      'size': size,
      'number': page,
      'totalElements': all,
      'totalPages': all == 0 ? 0 : (all + size - 1) ~/ size,
    },
  });
}

/// The branch list a fake backend sends.
String defaultBranchesJson() => jsonEncode([
      {'id': 'b-tarkwa', 'name': 'Tarkwa', 'location': 'Tarkwa Market'},
      {'id': 'b-accra', 'name': 'Accra'},
    ]);

/// A staff record as the backend sends it (`StaffResponse`).
Map<String, Object?> staffJson(
  String staffId,
  String firstName,
  String lastName, {
  List<String> roles = const ['AGENT'],
  String status = 'ACTIVE',
  String branchName = 'Tarkwa Market',
  String? lockedAt,
  String? deviceRegisteredAt,
}) =>
    {
      'staffId': staffId,
      'firstName': firstName,
      'middleName': null,
      'lastName': lastName,
      'dateOfBirth': '1990-05-04',
      'phoneNumber': '+233241234567',
      'email': '${firstName.toLowerCase()}@example.com',
      'residentialAddress': 'Hse 4, Tarkwa',
      'branchId': 'b-1',
      'branchName': branchName,
      'deviceRegisteredAt': deviceRegisteredAt,
      'lockedAt': lockedAt,
      'status': status,
      'roles': roles,
    };

/// A member update request as the backend sends it
/// (`MemberUpdateProposalResponse`).
Map<String, dynamic> updateRequestJson({
  String requestId = 'req-1',
  String memberId = FakeMemberBackend.newMemberId,
  String memberName = 'Ama Mensah',
  String status = 'PENDING',
  Map<String, dynamic>? current,
  Map<String, dynamic>? proposed,
  String requestedBy = 'STF0020',
  String? reviewedBy,
  String? rejectionReason,
}) {
  Map<String, dynamic> values(Map<String, dynamic>? from, String phone,
          String address, String job) =>
      {
        'phoneNumber': from?['phoneNumber'] ?? phone,
        'residentialAddress': from?['residentialAddress'] ?? address,
        'occupation': from?['occupation'] ?? job,
      };
  return {
    'requestId': requestId,
    'memberId': memberId,
    'memberName': memberName,
    'branchName': 'Tarkwa',
    'status': status,
    'current': values(current, '0241234567', 'Hse 3, Tarkwa', 'Trader'),
    'proposed': values(proposed, '0559998887', 'Hse 3, Tarkwa', 'Trader'),
    'requestedByStaffId': requestedBy,
    'requestedAt': '2026-11-24T09:30:00',
    'reviewedByStaffId': reviewedBy,
    'reviewedAt': reviewedBy == null ? null : '2026-11-24T11:00:00',
    'rejectionReason': rejectionReason,
  };
}

/// An ID document record as the backend sends it (`KycRecordResponse`).
Map<String, dynamic> kycRecordJson(
  String memberId,
  String firstName, {
  String status = 'MANUAL_REVIEW',
  String? reason = 'The name could not be read',
}) =>
    {
      'memberId': memberId,
      'firstName': firstName,
      'lastName': 'Owusu',
      'documentType': 'ECOWAS_CARD',
      'idNumber': 'GHA-123456789-0',
      'status': status,
      'reason': reason,
      'verificationMethod': null,
      'reviewedByStaffId': null,
      'registeredByStaffId': 'STF0020',
      'submittedAt': '2026-11-22T10:15:00',
      'verifiedAt': null,
    };

/// A tiny but valid-looking PNG header, enough for the type check.
final pngBytes = Uint8List.fromList(
    [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 1, 2, 3, 4]);

/// The start of a JPEG file.
final jpegBytes = Uint8List.fromList([0xFF, 0xD8, 0xFF, 0xE0, 5, 6, 7]);

/// APIs on fake backends, for widget tests that only need the app to start.
/// [financialSettings] replaces the settings backend (set by default);
/// [serverPing] keeps the server awake (none by default).
Apis fakeApis({
  FakeFinancialSettingsBackend? financialSettings,
  ServerPingApi? serverPing,
}) {
  final staff = FakeStaffBackend();
  return Apis(
    staff: staff.api,
    members: FakeMemberBackend().api,
    branches: staff.branchApi,
    transactions: FakeTransactionBackend().api,
    submissions: FakeSubmissionBackend().api,
    approvals: FakeApprovalBackend().api,
    dashboard: FakeDashboardBackend().api,
    collectors: FakeCollectorBackend().api,
    loans: FakeLoanBackend().api,
    reports: FakeReportBackend().api,
    financialSettings:
        (financialSettings ?? FakeFinancialSettingsBackend()).api,
    serverPing: serverPing,
  );
}

/// A loan product as the backend sends it (`LoanProductResponse`).
Map<String, dynamic> productJson({
  int id = 1,
  String name = 'Salary advance',
  num rate = 24.00,
  num min = 500,
  num max = 5000,
  int maxTerm = 12,
  String feeType = 'PERCENTAGE',
  num fee = 2.00,
  int guarantors = 1,
  bool active = true,
}) =>
    {
      'id': id,
      'name': name,
      'interestRatePercent': rate,
      'minAmount': min,
      'maxAmount': max,
      'maxTermMonths': maxTerm,
      'processingFeeType': feeType,
      'processingFeeValue': fee,
      'guarantorsRequired': guarantors,
      'active': active,
      'updatedAt': '2026-11-24T08:00:00',
      'updatedBy': 'STF0012',
    };

/// A loan application as the backend sends it (`LoanApplicationResponse`).
Map<String, dynamic> loanApplicationJson({
  String id = 'app-1',
  String memberId = 'm-1',
  String memberName = 'Ama Owusu',
  int productId = 1,
  String productName = 'Salary advance',
  num amount = 2000,
  int term = 6,
  String status = 'PENDING',
  List<Map<String, dynamic>>? guarantors,
  String? rejectionReason,
  num? approvedAmount,
}) =>
    {
      'id': id,
      'memberId': memberId,
      'memberName': memberName,
      'branchName': 'Tarkwa',
      'productId': productId,
      'productName': productName,
      'requestedAmount': amount,
      'termMonths': term,
      'approvedAmount': approvedAmount,
      'purpose': 'School fees',
      'status': status,
      'rejectionReason': rejectionReason,
      'appliedBy': 'STF0020',
      'reviewedBy': status == 'PENDING' ? null : 'STF0012',
      'createdAt': '2026-11-24T09:00:00',
      'reviewedAt': status == 'PENDING' ? null : '2026-11-24T10:00:00',
      'guarantors': guarantors,
      'loanId': status == 'APPROVED' ? 'loan-1' : null,
    };

/// A loan as the backend sends it (`LoanResponse`).
Map<String, dynamic> loanJson({
  String id = 'loan-1',
  String memberId = 'm-1',
  String status = 'ACTIVE',
  num outstanding = 1866.65,
  num overdue = 0,
}) =>
    {
      'id': id,
      'applicationId': 'app-0',
      'memberId': memberId,
      'memberName': 'Ama Owusu',
      'accountNumber': '2004567891',
      'productName': 'Salary advance',
      'amount': 2000,
      'interestRatePercent': 24.00,
      'totalInterest': 240,
      'totalToRepay': 2240,
      'processingFee': 40,
      'termMonths': 6,
      'disbursementDate': '2026-10-24',
      'maturityDate': '2027-04-24',
      'status': status,
      'paid': 373.33,
      'outstanding': outstanding,
      'overdue': overdue,
      'installments': [
        {'number': 1, 'dueDate': '2026-11-24', 'amount': 373.33, 'paid': 373.33, 'remaining': 0, 'status': 'PAID'},
        {'number': 2, 'dueDate': '2026-12-24', 'amount': 373.33, 'paid': 0, 'remaining': 373.33, 'status': 'PENDING'},
      ],
    };

/// A location point as the backend sends it (`LocationPointResponse`).
Map<String, dynamic> pointJson(
  String time, {
  double lat = 5.3000,
  double lng = -1.9900,
  bool payment = false,
  Map<String, dynamic>? paid,
  int battery = 80,
  String? receivedTime,
}) =>
    {
      'latitude': lat,
      'longitude': lng,
      'accuracyMeters': 12.4,
      'batteryPercent': battery,
      'trigger': payment ? 'PAYMENT' : 'EVERY_5_MIN',
      'recordedAt': '2026-11-25T$time:00',
      'receivedAt': '2026-11-25T${receivedTime ?? time}:05',
      'payment': paid,
    };

/// A payment placed on a point.
Map<String, dynamic> paidJson(num amount, {String member = 'Ama Owusu', String status = 'COMPLETED'}) =>
    {
      'transactionId': 'tx-$amount',
      'type': 'DEPOSIT',
      'amount': amount,
      'status': status,
      'memberName': member,
      'accountNumber': '2004567891',
    };
