import 'dart:convert';
import 'dart:typed_data';

import 'package:cash_client_desktop/approvals/approval_api.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'fakes.dart';

/// The Managers' review backend: the ID document queue, the ID
/// picture, member update requests, and approve/reject for both. Reviews
/// change the records the way the backend does. Set [actionStatus] to make
/// every review fail with that status and [actionMessage].
class FakeApprovalBackend {
  FakeApprovalBackend({List<Map<String, dynamic>>? kyc, List<Map<String, dynamic>>? updates})
      : kyc = kyc ??
            [
              kycRecordJson('m-1', 'Ama'),
              kycRecordJson('m-2', 'Kojo'),
              kycRecordJson('m-3', 'Esi', status: 'VERIFIED', reason: null),
            ],
        updates = updates ??
            [
              updateRequestJson(requestId: 'req-1', memberId: 'm-1'),
              updateRequestJson(
                requestId: 'req-2',
                memberId: 'm-4',
                memberName: 'Yaw Mensah',
                status: 'REJECTED',
                reviewedBy: 'STF0012',
                rejectionReason: 'Wrong number',
              ),
            ];

  final List<Map<String, dynamic>> kyc;
  final List<Map<String, dynamic>> updates;
  int listStatus = 200;
  int pictureStatus = 200;
  int? actionStatus;
  String actionMessage = 'Not allowed';

  /// The error body's `code` for a refused action.
  String? actionCode;

  /// A tiny valid PNG (1x1).
  static final pictureBytes = Uint8List.fromList(const [
    0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 0x00, 0x00, 0x00, 0x0D,
    0x49, 0x48, 0x44, 0x52, 0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01,
    0x08, 0x06, 0x00, 0x00, 0x00, 0x1F, 0x15, 0xC4, 0x89, 0x00, 0x00, 0x00,
    0x0D, 0x49, 0x44, 0x41, 0x54, 0x78, 0x9C, 0x63, 0x00, 0x01, 0x00, 0x00,
    0x05, 0x00, 0x01, 0x0D, 0x0A, 0x2D, 0xB4, 0x00, 0x00, 0x00, 0x00, 0x49,
    0x45, 0x4E, 0x44, 0xAE, 0x42, 0x60, 0x82,
  ]);

  final requests = <http.Request>[];

  /// Each review request, as "METHOD path".
  List<String> get actionPaths => [
        for (final r in requests)
          if (r.method == 'PATCH') 'PATCH ${r.url.path}',
      ];

  int get pictureCalls =>
      requests.where((r) => r.url.path.endsWith('/kyc-document')).length;

  late final http.Client _client = MockClient((request) async {
    requests.add(request);
    final path = request.url.path;
    final q = request.url.queryParameters;
    final segments = request.url.pathSegments;
    if (path.endsWith(ApprovalApi.kycReviewsPath)) {
      if (listStatus != 200) {
        return http.Response(errorBody(listStatus, 'Failed'), listStatus);
      }
      final status = q['status'] ?? 'MANUAL_REVIEW';
      final size = int.parse(q['size'] ?? '20');
      final page = int.parse(q['page'] ?? '0');
      final matching = kyc.where((r) => r['status'] == status).toList();
      return http.Response(
        pagedJson(matching.skip(page * size).take(size).toList(),
            page: page, total: matching.length, size: size),
        200,
      );
    }
    final route = segments.skip(2).toList();
    final onMember = route.length >= 3 && route.first == 'members';
    if (onMember && route[2] == 'kyc-document') {
      if (pictureStatus != 200) {
        return http.Response(errorBody(pictureStatus, 'Nope'), pictureStatus);
      }
      return http.Response.bytes(pictureBytes, 200,
          headers: {'content-type': 'image/png'});
    }
    if (path.endsWith(ApprovalApi.updatesPath)) {
      if (listStatus != 200) {
        return http.Response(errorBody(listStatus, 'Failed'), listStatus);
      }
      final status = q['status'] ?? 'PENDING';
      final size = int.parse(q['size'] ?? '20');
      final matching = updates.where((r) => r['status'] == status).toList();
      return http.Response(
        pagedJson(matching.take(size).toList(),
            total: matching.length, size: size),
        200,
      );
    }
    final failing = actionStatus;
    if (failing != null) {
      return http.Response(errorBody(failing, actionMessage, code: actionCode), failing);
    }
    if (onMember && path == ApprovalApi.kycStatusPath(route[1])) {
      final record = kyc.where((r) => r['memberId'] == route[1]).firstOrNull;
      if (record == null) return http.Response(errorBody(404, 'Nope'), 404);
      final sent = jsonDecode(request.body) as Map<String, dynamic>;
      record['status'] = sent['status'];
      if (sent['status'] == 'REJECTED') {
        record['reason'] = sent['reason'];
      }
      return http.Response('{"status":"success"}', 200);
    }
    if (path.startsWith('${ApprovalApi.updatesPath}/') &&
        segments.last == 'status') {
      final id = segments[segments.length - 2];
      final record = updates.where((r) => r['requestId'] == id).firstOrNull;
      if (record == null) return http.Response(errorBody(404, 'Nope'), 404);
      final sent = jsonDecode(request.body) as Map<String, dynamic>;
      record['status'] = sent['status'];
      record['reviewedByStaffId'] = 'STF0012';
      if (sent['status'] == 'REJECTED') {
        record['rejectionReason'] = sent['reason'];
      }
      return http.Response(jsonEncode(record), 200);
    }
    return http.Response(errorBody(404, 'Not found'), 404);
  });

  late final ApprovalApi api = ApprovalApi(baseUrl: testBaseUrl, client: _client);

  /// The JSON body of the last request to [pathPart].
  Map<String, dynamic> lastBody(String pathPart) => jsonDecode(
        requests.lastWhere((r) => r.url.path.contains(pathPart)).body,
      ) as Map<String, dynamic>;
}
