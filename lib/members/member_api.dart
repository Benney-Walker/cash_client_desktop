import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';

import '../api/api_call.dart';
import '../api/api_exception.dart';
import '../api/endpoint.dart';
import '../api/error_codes.dart';
import 'member_models.dart';
import 'member_profile.dart';
import 'member_update.dart';
import 'register_member_step.dart';

export 'member_profile.dart';
export 'member_update.dart';
export 'register_member_step.dart';

/// Calls the backend's member endpoints (`MemberController`, open to
/// managers and agents). [client] should be the app's
/// `AuthenticatedClient`.
class MemberApi {
  MemberApi({
    required this._baseUrl,
    required this._client,
    this.timeout = const Duration(seconds: 20),
    this.uploadTimeout = const Duration(seconds: 60),
  });

  /// `POST` registers a member; `/{memberId}` reads (`GET`) or, for
  /// Managers, edits (`PUT`) one.
  static const membersPath = '/api/v1/members';
  static const searchPath = '/api/v1/members/search';
  static const myRequestsPath = '/api/v1/staff/me/member-update-requests';
  static const kycDocumentSegment = 'kyc-document';
  static const kycSegment = 'kyc';
  static const updateRequestsSegment = 'update-requests';

  /// `/api/v1/members/{memberId}`.
  static String memberPath(String memberId) =>
      '$membersPath/${Uri.encodeComponent(memberId)}';

  /// The backend only needs a non-blank query; the desktop waits for two
  /// characters so a single letter doesn't list half the members.
  static const minQueryLength = 2;
  static const pageSize = 20;

  /// The most search pages one branch-limited search reads.
  static const branchSearchPagesPerCall = 5;

  /// How many of the signed-in staff member's own requests are read to find
  /// the latest one for a member (the backend's largest page).
  static const myRequestsPageSize = 100;

  final String _baseUrl;
  final http.Client _client;
  final Duration timeout;

  /// Longer than [timeout]: an ID image can be up to 5 MB.
  final Duration uploadTimeout;

  /// `POST /api/v1/members`. The member starts as PENDING; the backend
  /// opens a shares account and the chosen account soon after, all inactive
  /// until their ID is verified. It answers 201 with the member's profile;
  /// this returns its `memberId`, which the ID upload needs.
  ///
  /// Throws [ApiException]: `validation` (400) for a field the backend
  /// rejects, `conflict` (409) for a phone number another member has or an
  /// unknown branch, and `network` when the outcome is unknown.
  Future<String> registerMember(
    NewMember member, {
    required String idempotencyKey,
  }) async {
    final response = await sendChecked(
      () => _client.post(
        apiUri(_baseUrl, membersPath),
        headers: const {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode(member.toJson(idempotencyKey: idempotencyKey)),
      ),
      timeout: timeout,
    );
    final json = decodeJson(response.body);
    final id = json is Map<String, dynamic> ? json['memberId'] : null;
    if (id is! String || id.isEmpty) throw unexpectedOk();
    return id;
  }

  /// `GET /api/v1/members/search`: members of every branch matching
  /// part of a name, part of a phone number, or an exact account number,
  /// sorted by last then first name. Managers and Agents.
  ///
  /// With [branchId], only that branch's members are kept. The backend's
  /// search can't be limited to a branch yet (asked for on 28 December
  /// 2026), so the app filters its pages, reading up to
  /// [branchSearchPagesPerCall] of them so a page without a match doesn't
  /// look like the end. The answer's `number` is then the last page read
  /// (ask for the one after it next) and `totalElements` counts every
  /// branch.
  ///
  /// Throws [ApiException]; `validation` (400) for a blank query.
  Future<MemberSearchPage> searchMembers(
    String query, {
    int page = 0,
    String? branchId,
  }) async {
    var result = await _searchPage(query, page);
    if (branchId == null) return result;
    bool inBranch(MemberSummary member) => member.branchId == branchId;
    final kept = result.items.where(inBranch).toList();
    var pagesRead = 1;
    while (kept.isEmpty &&
        result.hasMore &&
        pagesRead < branchSearchPagesPerCall) {
      result = await _searchPage(query, result.number + 1);
      kept.addAll(result.items.where(inBranch));
      pagesRead++;
    }
    return PagedResult(
      items: kept,
      number: result.number,
      size: result.size,
      totalElements: result.totalElements,
      totalPages: result.totalPages,
    );
  }

  Future<MemberSearchPage> _searchPage(String query, int page) async {
    final uri = apiUri(_baseUrl, searchPath, {
      'query': query.trim(),
      'page': '$page',
      'size': '$pageSize',
    });
    final response = await sendChecked(
      () => _client.get(uri, headers: const {'Accept': 'application/json'}),
      timeout: timeout,
    );
    return PagedResult.fromJson(
          decodeJson(response.body),
          MemberSummary.fromJson,
        ) ??
        (throw unexpectedOk());
  }

  /// `GET /api/v1/members`: members, newest first. Managers get every
  /// branch, or one with [branchId]; Agents get their own branch (leave
  /// [branchId] out: another branch is 403).
  Future<MemberSearchPage> listMembers({String? branchId, int page = 0}) async {
    final uri = apiUri(_baseUrl, membersPath, {
      'branchId': ?branchId,
      'page': '$page',
      'size': '$pageSize',
    });
    final response = await sendChecked(
      () => _client.get(uri, headers: const {'Accept': 'application/json'}),
      timeout: timeout,
    );
    return PagedResult.fromJson(
          decodeJson(response.body),
          MemberSummary.fromJson,
        ) ??
        (throw unexpectedOk());
  }

  /// `GET /api/v1/members/{memberId}`.
  ///
  /// Throws [ApiException]; `notFound` (404) for an unknown member.
  Future<MemberProfile> fetchMember(String memberId) async {
    final response = await sendChecked(
      () => _client.get(
        apiUri(_baseUrl, memberPath(memberId)),
        headers: const {'Accept': 'application/json'},
      ),
      timeout: timeout,
    );
    return MemberProfile.fromJson(decodeJson(response.body)) ??
        (throw unexpectedOk());
  }

  /// `GET /api/v1/members/{memberId}/kyc`: the member's ID document
  /// status for [signedInStaffId]. No record yet (404
  /// `KYC_RECORD_NOT_FOUND`) is [MemberKyc.notSubmitted].
  ///
  /// Throws [ApiException]; `forbidden` (403 `MEMBER_NOT_IN_YOUR_BRANCH`)
  /// for an Agent asking about another branch's member.
  Future<MemberKyc> fetchKyc(
    String memberId, {
    required String signedInStaffId,
  }) async {
    final http.Response response;
    try {
      response = await sendChecked(
        () => _client.get(
          apiUri(_baseUrl, '${memberPath(memberId)}/$kycSegment'),
          headers: const {'Accept': 'application/json'},
        ),
        timeout: timeout,
      );
    } on ApiException catch (error) {
      if (error.hasCode(ErrorCodes.kycRecordNotFound)) {
        return MemberKyc.notSubmitted;
      }
      rethrow;
    }
    return MemberKyc.fromRecord(
          decodeJson(response.body),
          signedInStaffId: signedInStaffId,
        ) ??
        (throw unexpectedOk());
  }

  /// `PUT /api/v1/members/{memberId}` (Managers): saves
  /// the new phone number, address and occupation at once and returns the
  /// member's details.
  ///
  /// Throws [ApiException]: `conflict` (409) for a phone number another
  /// member has, `validation` (400) for an empty field.
  Future<MemberProfile> updateContact(
    String memberId,
    MemberContactUpdate update,
  ) async {
    final response = await sendChecked(
      () => _client.put(
        apiUri(_baseUrl, memberPath(memberId)),
        headers: const {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode(update.toJson()),
      ),
      timeout: timeout,
    );
    return MemberProfile.fromJson(decodeJson(response.body)) ??
        (throw unexpectedOk());
  }

  /// `POST /api/v1/members/{memberId}/update-requests`: asks a
  /// Manager to approve new contact details for a member of any
  /// branch. Answers 201 with the request.
  ///
  /// Throws [ApiException]: `conflict` (409) when the member already has a
  /// change waiting or another member has the phone number, `validation`
  /// (400) when nothing changes.
  Future<MemberUpdateRequestRecord> requestUpdate(
    String memberId,
    MemberContactUpdate update,
  ) async {
    final response = await sendChecked(
      () => _client.post(
        apiUri(_baseUrl, '${memberPath(memberId)}/$updateRequestsSegment'),
        headers: const {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode(update.toJson()),
      ),
      timeout: timeout,
    );
    return MemberUpdateRequestRecord.fromJson(decodeJson(response.body)) ??
        (throw unexpectedOk());
  }

  /// The signed-in staff member's latest request for [memberId], from the
  /// first page of `GET /api/v1/staff/me/member-update-requests` (newest
  /// first),
  /// or null when there's none there.
  Future<MemberUpdateRequestRecord?> latestOwnRequest(String memberId) async {
    final response = await sendChecked(
      () => _client.get(
        apiUri(_baseUrl, myRequestsPath, {
          'page': '0',
          'size': '$myRequestsPageSize',
        }),
        headers: const {'Accept': 'application/json'},
      ),
      timeout: timeout,
    );
    final page = PagedResult.fromJson(
          decodeJson(response.body),
          MemberUpdateRequestRecord.fromJson,
        ) ??
        (throw unexpectedOk());
    return page.items.where((r) => r.memberId == memberId).firstOrNull;
  }

  /// `POST /api/v1/members/{memberId}/kyc-document` (multipart). Sends the ID
  /// document for review; the member's accounts are activated once it's
  /// verified. Answers 201 with the ID record, a new upload too.
  ///
  /// Throws [ApiException]: `validation` (400) for an ID number in the wrong
  /// format or a file that isn't a JPEG or PNG, `conflict` (409) for an ID
  /// number another member has or a document already sent for this member,
  /// and `network` when the outcome is unknown.
  Future<void> uploadKycDocument({
    required String memberId,
    required KycDocument document,
  }) async {
    http.MultipartRequest build() => http.MultipartRequest(
          'POST',
          apiUri(_baseUrl, '${memberPath(memberId)}/$kycDocumentSegment'),
        )
          ..headers['Accept'] = 'application/json'
          ..fields['documentType'] = document.type.backendName
          ..fields['idNumber'] = document.idNumber
          ..files.add(
            http.MultipartFile.fromBytes(
              'file',
              document.image.bytes,
              filename: document.image.fileName,
              contentType: MediaType.parse(document.image.type.mimeType),
            ),
          );

    Future<http.Response> send() async =>
        http.Response.fromStream(await _client.send(build()));

    final response = await _sendOrThrow(send);
    if (response.statusCode == 401) {
      // A multipart body can't be replayed by AuthenticatedClient, but it
      // has refreshed the token by now, so one fresh attempt is enough.
      await sendChecked(send, timeout: uploadTimeout);
      return;
    }
    if (!isSuccessStatus(response.statusCode)) {
      throw ApiException.fromResponse(response.statusCode, response.body);
    }
  }

  Future<http.Response> _sendOrThrow(
    Future<http.Response> Function() send,
  ) async {
    try {
      return await send().timeout(uploadTimeout);
    } on TimeoutException {
      throw const ApiException(ApiFailure.network);
    } on http.ClientException {
      throw const ApiException(ApiFailure.network);
    }
  }
}

/// A message for a failed add-member call, and the step to fix it in.
/// [afterUnknownOutcome] is true when an earlier attempt of this same
/// registration ended without an answer, so a "phone number already
/// exists" is most likely that attempt having worked.
(String, RegisterMemberStep?) registerErrorMessage(
  Object error, {
  bool afterUnknownOutcome = false,
}) {
  if (error is! ApiException) {
    return ('Something went wrong. Try again.', null);
  }
  final known = _knownRegisterError(error, afterUnknownOutcome);
  if (known != null) {
    return known;
  }
  if (error.failure == ApiFailure.network) {
    return (
      "Couldn't reach the server, so it isn't clear whether the member "
          'was registered. Try again.',
      null,
    );
  }
  return (commonFailureMessage(error, action: 'register members'), null);
}

(String, RegisterMemberStep)? _knownRegisterError(
  ApiException error,
  bool afterUnknownOutcome,
) =>
    switch (error.code) {
      ErrorCodes.memberPhoneTaken => (
          afterUnknownOutcome
              ? 'A member with this phone number already exists. The '
                  'connection dropped on the last try, so this member was '
                  'probably registered then. Search for them before trying '
                  'again.'
              : 'Another member already uses this phone number.',
          RegisterMemberStep.contactAndWork,
        ),
      ErrorCodes.branchNotFound => (
          "That branch couldn't be found. Choose another.",
          RegisterMemberStep.account,
        ),
      ErrorCodes.invalidPhoneNumber => (
          'The phone number must be 10 digits starting with 0.',
          RegisterMemberStep.contactAndWork,
        ),
      ErrorCodes.invalidDateOfBirth => (
          'The date of birth must be a real date, as yyyy-mm-dd.',
          RegisterMemberStep.personal,
        ),
      ErrorCodes.invalidAccountType => (
          'Choose Savings or Current.',
          RegisterMemberStep.account,
        ),
      _ => null,
    };

/// A message for a failed ID document upload.
String kycErrorMessage(Object error) {
  if (error is! ApiException) return 'Something went wrong. Try again.';
  if (error.statusCode == 413) {
    return 'The ID image must be 5 MB or smaller. Choose a smaller one.';
  }
  if (error.hasCode(ErrorCodes.idNumberTaken)) {
    return 'This ID number is already registered to another member.';
  }
  if (error.hasCode(ErrorCodes.kycAlreadySubmitted) ||
      error.hasCode(ErrorCodes.kycNotAwaitingReupload)) {
    return 'An ID document has already been sent for this member. '
        'Close and reopen the member to see it.';
  }
  if (error.hasCode(ErrorCodes.kycReuploadNotAllowed)) {
    return 'Only the staff member who registered this member can upload '
        'a new ID document.';
  }
  if (error.failure == ApiFailure.network) {
    return "Couldn't reach the server, so it isn't clear whether the ID "
        'document was received. Try again.';
  }
  return commonFailureMessage(error, action: 'upload ID documents');
}

/// A message for a failed contact change, saved directly or requested.
String memberUpdateErrorMessage(Object error) {
  if (error is! ApiException) return 'Something went wrong. Try again.';
  if (error.hasCode(ErrorCodes.memberPhoneTaken)) {
    return 'Another member already uses this phone number.';
  }
  if (error.hasCode(ErrorCodes.memberUpdatePending)) {
    return 'This member already has a change waiting for approval. '
        'Wait for a manager to review it.';
  }
  if (error.hasCode(ErrorCodes.nothingToChange)) {
    return "These are the member's current details. Change at least "
        'one before sending.';
  }
  switch (error.failure) {
    case ApiFailure.forbidden:
      return 'Only managers can change member details directly.';
    case ApiFailure.network:
      return "Couldn't reach the server, so it isn't clear whether the "
          'change was received. Refresh the member before trying again.';
    default:
      break;
  }
  return commonFailureMessage(error, action: 'change member details');
}

/// Messages every request shares. [action] completes "Only managers
/// and agents can …".
String commonFailureMessage(ApiException error, {required String action}) {
  if (error.hasCode(ErrorCodes.financialSettingsNotSet)) {
    return 'A manager must set the financial settings first. Until then, '
        'nothing can be recorded.';
  }
  final message = error.message ?? '';
  return switch (error.failure) {
    ApiFailure.forbidden => 'Only managers and agents can $action.',
    ApiFailure.network =>
      "Couldn't reach the server. Check your connection and try again.",
    ApiFailure.server => 'The server had a problem. Try again in a few minutes.',
    ApiFailure.notConfigured =>
      'This build has no server address. It needs to be rebuilt with '
          'API_BASE_URL.',
    ApiFailure.unauthorized => 'Your session has ended. Sign in again.',
    ApiFailure.validation =>
      message.isEmpty ? 'The server rejected one of the details.' : message,
    ApiFailure.conflict => message.isEmpty
        ? 'This clashes with an existing record.'
        : message,
    ApiFailure.notFound || ApiFailure.unexpectedResponse => message.isEmpty
        ? "The server sent a response the app didn't understand."
        : message,
  };
}
