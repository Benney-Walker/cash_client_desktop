import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import '../api/api_call.dart';
import '../api/api_exception.dart';
import '../api/endpoint.dart';
import '../api/error_codes.dart';
import '../api/paged.dart';
import '../members/member_api.dart' show MemberApi, commonFailureMessage;
import 'approval_models.dart';

export '../api/paged.dart';
export 'approval_models.dart';

/// The Managers' review queues: ID documents (`/api/v1/kyc-reviews`) and
/// member update requests (`/api/v1/member-update-requests`). Reviewing
/// either is Manager-only on the backend.
class ApprovalApi {
  ApprovalApi({
    required this._baseUrl,
    required this._client,
    this.timeout = const Duration(seconds: 20),
  });

  static const kycReviewsPath = '/api/v1/kyc-reviews';
  static const updatesPath = '/api/v1/member-update-requests';
  static const _verifiedStatus = 'VERIFIED';
  static const _approvedStatus = 'APPROVED';
  static const _rejectedStatus = 'REJECTED';

  /// `/api/v1/members/{memberId}/kyc-document`: the ID picture.
  static String kycDocumentPath(String memberId) =>
      '${MemberApi.memberPath(memberId)}/${MemberApi.kycDocumentSegment}';

  /// `/api/v1/members/{memberId}/kyc/status`: the manual review.
  static String kycStatusPath(String memberId) =>
      '${MemberApi.memberPath(memberId)}/kyc/status';

  /// `/api/v1/member-update-requests/{requestId}/status`.
  static String updateStatusPath(String requestId) =>
      '$updatesPath/${Uri.encodeComponent(requestId)}/status';
  static const pageSize = 20;

  final String _baseUrl;
  final http.Client _client;
  final Duration timeout;

  static const _accept = {'Accept': 'application/json'};
  static const _json = {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  /// `GET /api/v1/kyc-reviews`: ID documents in [status], oldest
  /// first so the list works as a queue.
  Future<PagedResult<KycRecord>> listKyc(
    KycReviewStatus status, {
    int page = 0,
  }) async {
    final response = await sendChecked(
      () => _client.get(
        apiUri(_baseUrl, kycReviewsPath, {
          'status': status.backendName,
          'page': '$page',
          'size': '$pageSize',
        }),
        headers: _accept,
      ),
      timeout: timeout,
    );
    return PagedResult.fromJson(decodeJson(response.body), KycRecord.fromJson) ??
        (throw unexpectedOk());
  }

  /// `GET /api/v1/members/{memberId}/kyc-document`: the ID picture's bytes
  /// (JPEG or PNG). The backend records every view in the audit log, so the
  /// app fetches it once per opened record and never stores it.
  Future<Uint8List> fetchKycPicture(String memberId) async {
    final response = await sendChecked(
      () => _client.get(
        apiUri(_baseUrl, kycDocumentPath(memberId)),
        headers: const {'Accept': 'image/png, image/jpeg'},
      ),
      timeout: timeout,
    );
    if (response.bodyBytes.isEmpty) throw unexpectedOk();
    return response.bodyBytes;
  }

  /// `PATCH /api/v1/members/{memberId}/kyc/status` with `VERIFIED`:
  /// verifies the document and activates the member and their accounts.
  Future<void> approveKyc(String memberId) =>
      _reviewKyc(memberId, {'status': _verifiedStatus});

  /// `PATCH /api/v1/members/{memberId}/kyc/status` with `REJECTED` and a
  /// reason: the member stays pending and the staff member who registered
  /// them can upload a clearer document.
  Future<void> rejectKyc(String memberId, String reason) =>
      _reviewKyc(memberId, {'status': _rejectedStatus, 'reason': reason});

  /// Answers 200 with the ID record; the pane moves to the next document
  /// rather than showing it.
  Future<void> _reviewKyc(String memberId, Map<String, String> body) async {
    await sendChecked(
      () => _client.patch(
        apiUri(_baseUrl, kycStatusPath(memberId)),
        headers: _json,
        body: jsonEncode(body),
      ),
      timeout: timeout,
    );
  }

  /// `GET /api/v1/member-update-requests`: requests in [status],
  /// newest first.
  Future<PagedResult<MemberUpdateRequestRecord>> listUpdates(
    MemberUpdateStatus status, {
    int page = 0,
    int size = pageSize,
  }) async {
    final response = await sendChecked(
      () => _client.get(
        apiUri(_baseUrl, updatesPath, {
          'status': status.backendName,
          'page': '$page',
          'size': '$size',
        }),
        headers: _accept,
      ),
      timeout: timeout,
    );
    return PagedResult.fromJson(
          decodeJson(response.body),
          MemberUpdateRequestRecord.fromJson,
        ) ??
        (throw unexpectedOk());
  }

  /// `PATCH .../{requestId}/status` with `APPROVED`: applies the change
  /// and texts the member.
  Future<MemberUpdateRequestRecord> approveUpdate(String requestId) =>
      _reviewUpdate(requestId, {'status': _approvedStatus});

  /// `PATCH .../{requestId}/status` with `REJECTED` and a reason, which the
  /// staff member who asked sees.
  Future<MemberUpdateRequestRecord> rejectUpdate(
    String requestId,
    String reason,
  ) =>
      _reviewUpdate(requestId, {'status': _rejectedStatus, 'reason': reason});

  Future<MemberUpdateRequestRecord> _reviewUpdate(
    String requestId,
    Map<String, String> body,
  ) async {
    final response = await sendChecked(
      () => _client.patch(
        apiUri(_baseUrl, updateStatusPath(requestId)),
        headers: _json,
        body: jsonEncode(body),
      ),
      timeout: timeout,
    );
    return MemberUpdateRequestRecord.fromJson(decodeJson(response.body)) ??
        (throw unexpectedOk());
  }
}

/// A message for a failed review action or list. `KYC_NOT_REVIEWABLE` and
/// `UPDATE_REQUEST_ALREADY_REVIEWED` mean someone else got there first;
/// `MEMBER_NOT_IN_YOUR_BRANCH` is an Agent reaching another branch's member.
String approvalErrorMessage(Object error) {
  if (error is! ApiException) return 'Something went wrong. Try again.';
  switch (error.failure) {
    case ApiFailure.conflict:
      if (error.hasCode(ErrorCodes.kycNotReviewable) ||
          error.hasCode(ErrorCodes.updateRequestAlreadyReviewed)) {
        return 'This was already reviewed, probably by someone else. '
            'Refresh the list.';
      }
      if (error.hasCode(ErrorCodes.memberPhoneTaken)) {
        return 'Another member now uses this phone number, so the change '
            "can't be applied. Reject it with that reason.";
      }
    case ApiFailure.notFound:
      return 'This record no longer exists. Refresh the list.';
    case ApiFailure.forbidden:
      if (error.hasCode(ErrorCodes.memberNotInYourBranch)) {
        return "This member is from another branch. Only managers review "
            "other branches' ID documents.";
      }
      return "You don't have permission to review this.";
    case ApiFailure.network:
      return "Couldn't reach the server, so it isn't clear whether this went "
          'through. Refresh the list before trying again.';
    default:
      break;
  }
  return commonFailureMessage(error, action: 'review');
}
