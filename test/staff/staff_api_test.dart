import 'package:cash_client_desktop/api/api_exception.dart';
import 'package:cash_client_desktop/staff/staff_api.dart';
import 'package:cash_client_desktop/staff/staff_models.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fakes.dart';

void main() {
  final newStaff = NewStaff(
    firstName: 'Ama',
    lastName: 'Owusu',
    dateOfBirth: DateTime(1994, 3, 21),
    phoneNumber: '0241234567',
    email: 'ama@example.com',
    residentialAddress: 'Hse 12, Tarkwa',
    roles: const {StaffRoleOption.agent},
    branch: const Branch(id: 'b-tarkwa', name: 'Tarkwa'),
  );

  group('addStaff', () {
    test('posts the details as JSON and returns the new record', () async {
      final backend = FakeStaffBackend();

      final created = await backend.api.addStaff(newStaff);

      expect(created.staffId, 'STF0060');
      final request = backend.requests.single;
      expect(request.method, 'POST');
      expect(request.url.toString(), '$testBaseUrl/api/v1/staff');
      expect(request.headers['Content-Type'], startsWith('application/json'));
      expect(backend.lastAdd['branchId'], 'b-tarkwa');
      expect(backend.lastAdd['roles'], ['AGENT']);
      expect(backend.lastAdd.containsKey('password'), isFalse);
    });

    test('a 409 is a conflict carrying the backend message', () async {
      final backend = FakeStaffBackend(
        addStatus: 409,
        addBody: errorBody(409, 'Phone number already exist',
            code: 'STAFF_PHONE_TAKEN'),
      );

      await expectLater(
        backend.api.addStaff(newStaff),
        throwsA(isA<ApiException>()
            .having((e) => e.failure, 'failure', ApiFailure.conflict)
            .having((e) => e.message, 'message',
                'Phone number already exist')
            .having((e) => e.code, 'code', 'STAFF_PHONE_TAKEN')),
      );
    });
  });

  group('releaseDevice', () {
    test('returns the collector record the release answers with', () async {
      final backend = FakeStaffBackend();

      final collector = await backend.api.releaseDevice('STF0031');

      expect(collector.staffId, 'STF0031');
      expect(collector.hasRegisteredPhone, isFalse);
      expect(backend.actionPaths, ['DELETE /api/v1/collectors/STF0031/device']);
    });
  });

  group('addStaffErrorMessage', () {
    (String, AddStaffStep?) forConflict(String message, [String? code]) =>
        addStaffErrorMessage(
          ApiException(
            ApiFailure.conflict,
            message: message,
            statusCode: 409,
            code: code,
          ),
        );

    test('points duplicate contact details to the Contact step', () {
      expect(forConflict('Phone number already exist', 'STAFF_PHONE_TAKEN').$2,
          AddStaffStep.contact);
      expect(forConflict('Email already exist', 'STAFF_EMAIL_TAKEN').$2,
          AddStaffStep.contact);
    });

    test('points the one-agent rule to Role and branch', () {
      final (message, step) = forConflict(
          'Branch Tarkwa already has an active agent',
          'BRANCH_HAS_ACTIVE_AGENT');
      expect(message, contains('only one active agent'));
      expect(step, AddStaffStep.roleAndBranch);
    });

    test('explains an existing staff member', () {
      final (message, step) =
          forConflict('Staff already exist', 'STAFF_ALREADY_EXISTS');
      expect(message, contains('already exists'));
      expect(step, AddStaffStep.personal);
    });

    test('goes by the code, not the wording', () {
      expect(forConflict('Reworded by the backend', 'STAFF_PHONE_TAKEN').$2,
          AddStaffStep.contact);
      expect(forConflict('Phone number already exist').$2, isNull);
    });

    test('shows an unknown conflict as the backend wrote it', () {
      expect(forConflict('Something new').$1, 'Something new');
    });

    test('every failure has a message', () {
      for (final failure in ApiFailure.values) {
        expect(addStaffErrorMessage(ApiException(failure)).$1, isNotEmpty);
      }
    });
  });
}
