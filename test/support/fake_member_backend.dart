import 'dart:convert';

import 'package:cash_client_desktop/branches/branch_api.dart';
import 'package:cash_client_desktop/members/member_api.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'fakes.dart';

/// A member backend. Each call to add-member or the ID upload takes the
/// next answer from [addAnswers] or [uploadAnswers]; when those run out it
/// answers 201 with the record, as the backend does. An answer of null
/// means the connection drops.
class FakeMemberBackend {
  FakeMemberBackend({this.branchesStatus = 200});

  int branchesStatus;
  String branches = defaultBranchesJson();
  final addAnswers = <(int, String)?>[];
  final uploadAnswers = <(int, String)?>[];

  final addBodies = <Map<String, dynamic>>[];
  final uploads = <SeenUpload>[];
  int branchCalls = 0;

  /// Member details by id; an unknown id gets 404.
  final profiles = <String, Map<String, dynamic>>{};
  int detailCalls = 0;

  /// What search answers: these results (whatever the query) or, when
  /// [searchStatus] isn't 200, an error. [searches] records (query, page).
  int searchStatus = 200;
  List<Map<String, dynamic>> searchResults = [];
  int? searchTotal;
  final searches = <(String, int)>[];

  /// The branchId each search sent (null for every branch).
  final searchBranches = <String?>[];

  /// What the member list (`GET /api/v1/members`) answers: [listResults],
  /// whatever the branch, or an error when [listStatus] isn't 200.
  /// [lists] records (branchId, page).
  int listStatus = 200;
  List<Map<String, dynamic>> listResults = [];
  int? listTotal;
  final lists = <(String?, int)>[];

  /// ID records by member id (`GET /api/v1/members/{id}/kyc`); a member
  /// without one gets 404 `KYC_RECORD_NOT_FOUND`, as the backend answers.
  /// A successful upload stores a MANUAL_REVIEW record. A [kycAnswer]
  /// replaces every answer.
  final kycRecords = <String, Map<String, dynamic>>{};
  (int, String)? kycAnswer;
  int kycCalls = 0;

  /// Contact changes: each direct edit or request takes the next answer
  /// from [contactAnswers]; when those run out it succeeds (a direct edit
  /// updates [profiles], a request answers a waiting record).
  /// [dropNextContact] makes the next one lose its connection.
  /// [contactCalls] records ("PUT"/"POST", body).
  final contactAnswers = <(int, String)>[];
  final contactCalls = <(String, Map<String, dynamic>)>[];

  /// The signed-in staff member's own requests, newest first.
  List<Map<String, dynamic>> myRequests = [];
  int myRequestsStatus = 200;

  /// A member's details in the backend's shape (`MemberProfileResponse`,
  /// plus the branch and detail level the app also reads).
  static Map<String, dynamic> profileJson({
    String id = newMemberId,
    bool limited = false,
  }) =>
      {
        'memberId': id,
        'firstName': 'Ama',
        'middleName': null,
        'lastName': 'Mensah',
        'phoneNumber': '0241234567',
        if (!limited) ...{
          'dateOfBirth': '1990-07-04',
          'residentialAddress': 'Hse 3, Tarkwa',
          'occupation': 'Trader',
          'registeredByStaffId': 'STF0012',
          'createdAt': '2026-11-16T10:15:30.123',
        },
        'membershipStatus': 'PENDING',
        'branchId': 'b-tarkwa',
        'branchName': 'Tarkwa',
        'limitedView': limited,
        'accounts': [
          {'accountNumber': '1001234', 'accountType': 'SHARES', 'status': 'INACTIVE'},
          {'accountNumber': '2004567', 'accountType': 'SAVINGS', 'status': 'INACTIVE'},
        ],
      };

  static Map<String, dynamic> summaryJson(String id, String first,
          {String status = 'ACTIVE',
          String? phone = '0201112223',
          String branchId = 'b-tarkwa',
          String branchName = 'Tarkwa'}) =>
      {
        'memberId': id,
        'firstName': first,
        'middleName': null,
        'lastName': 'Mensah',
        'phoneNumber': phone,
        'branchId': branchId,
        'branchName': branchName,
        'membershipStatus': status,
        'accounts': [
          {'accountNumber': '1009$id', 'accountType': 'SHARES', 'status': 'ACTIVE'},
        ],
      };

  static const newMemberId = '7b0c3c3e-1a4f-4c5e-9d0e-2f6a1b8c9d10';

  /// What add-member answers (201): the new member's profile
  /// (`MemberProfileResponse`), before the queue has opened the accounts.
  static String addOk([String id = newMemberId]) => jsonEncode({
        'memberId': id,
        'firstName': 'Ama',
        'middleName': null,
        'lastName': 'Mensah',
        'dateOfBirth': '1990-07-04',
        'phoneNumber': '0241234567',
        'residentialAddress': 'Hse 3, Tarkwa',
        'occupation': 'Trader',
        'membershipStatus': 'PENDING',
        'registeredByStaffId': 'STF0012',
        'createdAt': '2026-11-16T10:15:30.123',
        'updatedAt': '2026-11-16T10:15:30.123',
        'accounts': [],
      });

  /// What the ID upload answers (201): the member's ID record.
  static final uploadOk = jsonEncode(
      kycRecordJson(newMemberId, 'Ama', status: 'MANUAL_REVIEW', reason: null));

  late final http.Client _client = MockClient.streaming((request, body) async {
    final path = request.url.path;
    if (path.endsWith(BranchApi.branchesPath)) {
      branchCalls++;
      return _stream(
        branchesStatus,
        branchesStatus == 200 ? branches : errorBody(branchesStatus, 'Nope'),
      );
    }
    // After "api" and "v1": members[/search | /{id}[/update-requests |
    // /kyc-document | /kyc]], or staff/me/member-update-requests.
    final route = request.url.pathSegments.skip(2).toList();
    final onMember = route.length >= 2 &&
        route.first == 'members' &&
        route[1] != 'search';
    final memberAction = onMember && route.length > 2 ? route[2] : '';
    if (path == MemberApi.membersPath && request.method == 'POST') {
      final text = await body.bytesToString();
      addBodies.add(jsonDecode(text) as Map<String, dynamic>);
      final answer = addAnswers.isEmpty ? (201, addOk()) : addAnswers.removeAt(0);
      if (answer == null) throw http.ClientException('connection dropped');
      return _stream(answer.$1, answer.$2);
    }
    if (path == MemberApi.searchPath) {
      final query = request.url.queryParameters['query'] ?? '';
      final page = int.parse(request.url.queryParameters['page'] ?? '0');
      final branchId = request.url.queryParameters['branchId'];
      searches.add((query, page));
      searchBranches.add(branchId);
      if (searchStatus != 200) {
        return _stream(searchStatus, errorBody(searchStatus, 'Not found'));
      }
      // Like the backend since its PR #36: a branchId keeps that branch's
      // members only.
      final rows = branchId == null
          ? searchResults
          : searchResults.where((m) => m['branchId'] == branchId).toList();
      final total = searchTotal ?? rows.length;
      return _stream(200, pagedJson(rows, page: page, total: total));
    }
    if (path == MemberApi.membersPath && request.method == 'GET') {
      final branchId = request.url.queryParameters['branchId'];
      final page = int.parse(request.url.queryParameters['page'] ?? '0');
      lists.add((branchId, page));
      if (listStatus != 200) {
        return _stream(listStatus, errorBody(listStatus, 'Not found'));
      }
      final total = listTotal ?? listResults.length;
      return _stream(200, pagedJson(listResults, page: page, total: total));
    }
    if (memberAction == MemberApi.kycSegment && request.method == 'GET') {
      kycCalls++;
      final answer = kycAnswer;
      if (answer != null) return _stream(answer.$1, answer.$2);
      final record = kycRecords[route[1]];
      return record == null
          ? _stream(
              404,
              errorBody(404, 'No KYC record for this member',
                  code: 'KYC_RECORD_NOT_FOUND'),
            )
          : _stream(200, jsonEncode(record));
    }
    if (onMember && route.length == 2 && request.method == 'GET') {
      detailCalls++;
      final id = route[1];
      final profile = profiles[id];
      return profile == null
          ? _stream(404, errorBody(404, 'The requested resource was not found'))
          : _stream(200, jsonEncode(profile));
    }
    if ((onMember && route.length == 2 && request.method == 'PUT') ||
        (memberAction == MemberApi.updateRequestsSegment &&
            request.method == 'POST')) {
      final id = route[1];
      final sent = jsonDecode(await body.bytesToString()) as Map<String, dynamic>;
      contactCalls.add((request.method, sent));
      if (_dropNext) {
        _dropNext = false;
        throw http.ClientException('connection dropped');
      }
      final answer = contactAnswers.isEmpty ? null : contactAnswers.removeAt(0);
      if (answer != null) return _stream(answer.$1, answer.$2);
      final profile = profiles[id] ?? profileJson(id: id);
      if (request.method == 'PUT') {
        profile.addAll(sent);
        profiles[id] = profile;
        return _stream(200, jsonEncode(profile));
      }
      return _stream(
        201,
        jsonEncode(updateRequestJson(
          memberId: id,
          current: profile,
          proposed: sent,
        )),
      );
    }
    if (path == MemberApi.myRequestsPath) {
      if (myRequestsStatus != 200) {
        return _stream(myRequestsStatus, errorBody(myRequestsStatus, 'Nope'));
      }
      return _stream(200, pagedJson(myRequests, size: 100));
    }
    if (memberAction == MemberApi.kycDocumentSegment &&
        request.method == 'POST') {
      uploads.add(await _readMultipart(request, body, memberId: route[1]));
      final answer =
          uploadAnswers.isEmpty ? (201, uploadOk) : uploadAnswers.removeAt(0);
      if (answer == null) throw http.ClientException('connection dropped');
      if (answer.$1 == 201) {
        kycRecords[route[1]] =
            kycRecordJson(route[1], 'Ama', status: 'MANUAL_REVIEW', reason: null);
      }
      return _stream(answer.$1, answer.$2);
    }
    return _stream(404, errorBody(404, 'Not found'));
  });

  late final MemberApi api = MemberApi(baseUrl: testBaseUrl, client: _client);
  late final BranchApi branchApi =
      BranchApi(baseUrl: testBaseUrl, client: _client);

  bool _dropNext = false;

  /// Makes the next contact change lose its connection.
  void dropNextContact() => _dropNext = true;

  static http.StreamedResponse _stream(int status, String body) =>
      http.StreamedResponse(Stream.value(utf8.encode(body)), status);

  /// A small multipart reader, enough for the fields and one file the app
  /// sends.
  static Future<SeenUpload> _readMultipart(
    http.BaseRequest request,
    http.ByteStream body, {
    required String memberId,
  }) async {
    final bytes = await body.toBytes();
    final type = request.headers['content-type'] ?? '';
    final boundary = RegExp(r'boundary=(.+)$').firstMatch(type)!.group(1)!;
    final text = latin1.decode(bytes);
    final fields = <String, String>{};
    String? fileField;
    String? fileName;
    String? contentType;
    var fileBytes = <int>[];
    for (final part in text.split('--$boundary')) {
      final split = part.indexOf('\r\n\r\n');
      if (split < 0) continue;
      final headers = part.substring(0, split);
      var content = part.substring(split + 4);
      if (content.endsWith('\r\n')) {
        content = content.substring(0, content.length - 2);
      }
      final name = RegExp(r'name="([^"]*)"').firstMatch(headers)?.group(1);
      final file = RegExp(r'filename="([^"]*)"').firstMatch(headers)?.group(1);
      if (name == null) continue;
      if (file != null) {
        fileField = name;
        fileName = file;
        contentType = RegExp(r'content-type: (\S+)', caseSensitive: false)
            .firstMatch(headers)
            ?.group(1);
        fileBytes = latin1.encode(content);
      } else {
        fields[name] = content;
      }
    }
    return SeenUpload(
        memberId, fields, fileField, fileName, fileBytes, contentType);
  }
}
