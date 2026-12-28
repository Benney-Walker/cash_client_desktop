import 'dart:convert';

import 'package:cash_client_desktop/members/member_models.dart';
import 'package:cash_client_desktop/members/member_profile.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fakes.dart';

void main() {
  group('MemberProfile.fromJson', () {
    test('reads the full details and accounts', () {
      final member =
          MemberProfile.fromJson(FakeMemberBackend.profileJson())!;

      expect(member.fullName, 'Ama Mensah');
      expect(member.limited, isFalse);
      expect(member.dateOfBirth, DateTime(1990, 7, 4));
      expect(member.registeredBy, 'STF0012');
      expect(member.registeredOn, DateTime(2026, 11, 16, 10, 15, 30, 123));
      expect(member.branchName, 'Tarkwa');
      expect(member.status, MembershipStatus.pending);
      expect(member.accounts.map((a) => a.typeLabel), ['Shares', 'Savings']);
      expect(member.accounts.first.status, AccountState.inactive);
    });

    test('a limited view has no personal details', () {
      final member = MemberProfile.fromJson(
          FakeMemberBackend.profileJson(limited: true))!;

      expect(member.limited, isTrue);
      expect(member.phoneNumber, '0241234567');
      expect(member.dateOfBirth, isNull);
      expect(member.residentialAddress, isNull);
      expect(member.accounts, hasLength(2));
    });

    test("today's backend, without branch or detail level, still reads", () {
      final json = FakeMemberBackend.profileJson()
        ..remove('branchId')
        ..remove('branchName')
        ..remove('detailLevel');

      final member = MemberProfile.fromJson(json)!;

      expect(member.limited, isFalse);
      expect(member.branchName, isNull);
    });

    test('a body without an id or name is refused', () {
      expect(MemberProfile.fromJson({'memberId': 'x'}), isNull);
      expect(MemberProfile.fromJson('nope'), isNull);
    });
  });

  group('MemberKyc.fromRecord', () {
    test('a rejected ID may be re-uploaded by who registered the member', () {
      final record = kycRecordJson('m1', 'Ama',
          status: 'REJECTED', reason: 'The picture is blurred');

      final mine = MemberKyc.fromRecord(record, signedInStaffId: 'STF0020')!;
      final theirs =
          MemberKyc.fromRecord(record, signedInStaffId: 'STF0099')!;

      expect(mine.state, KycState.rejected);
      expect(mine.documentType, KycDocumentType.ghanaCard);
      expect(mine.rejectionReason, 'The picture is blurred');
      expect(mine.canUpload, isTrue);
      expect(theirs.canUpload, isFalse);
    });

    test('an ID under review offers no upload and no reason', () {
      final kyc = MemberKyc.fromRecord(
        kycRecordJson('m1', 'Ama', status: 'MANUAL_REVIEW'),
        signedInStaffId: 'STF0020',
      )!;

      expect(kyc.state, KycState.underReview);
      expect(kyc.canUpload, isFalse);
      expect(kyc.rejectionReason, isNull);
    });

    test('an unknown status or body is not read', () {
      expect(
        MemberKyc.fromRecord({'status': 'SOMETHING_NEW'},
            signedInStaffId: 'STF0020'),
        isNull,
      );
      expect(MemberKyc.fromRecord('nope', signedInStaffId: 'STF0020'),
          isNull);
    });

    test('no record yet means anyone may upload the first ID', () {
      expect(MemberKyc.notSubmitted.state, KycState.notSubmitted);
      expect(MemberKyc.notSubmitted.canUpload, isTrue);
    });
  });

  group('member search page', () {
    test('reads the backend\'s PagedModel and skips broken rows', () {
      final page = PagedResult.fromJson(
        jsonDecode(pagedJson([
          FakeMemberBackend.summaryJson('m1', 'Ama', phone: null),
          {'firstName': 'No id'},
        ], total: 45)),
        MemberSummary.fromJson,
      )!;

      final ama = page.items.single;
      expect(ama.fullName, 'Ama Mensah');
      expect(ama.status, MembershipStatus.active);
      expect(ama.phoneNumber, isNull, reason: 'hidden for another branch');
      expect(ama.branchId, 'b-tarkwa');
      expect(ama.accounts.single.typeLabel, 'Shares');
      expect(page.totalElements, 45);
      expect(page.totalPages, 3);
      expect(page.hasMore, isTrue);
    });

    test('the last page has no more', () {
      final page = PagedResult.fromJson(
        jsonDecode(pagedJson(const [], page: 2, total: 45)),
        MemberSummary.fromJson,
      )!;

      expect(page.hasMore, isFalse);
    });

    test('a body that is not a page is refused', () {
      expect(
        PagedResult.fromJson({'items': [], 'total': 0}, MemberSummary.fromJson),
        isNull,
      );
      expect(
        PagedResult.fromJson(
          {'content': [], 'page': {'number': 0}},
          MemberSummary.fromJson,
        ),
        isNull,
      );
    });
  });
}
