import 'package:cash_client_desktop/api/json_values.dart';
import 'package:cash_client_desktop/branches/branch.dart';
import 'package:cash_client_desktop/common/names.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('displayName', () {
    test('shows names saved in capitals in title case', () {
      expect(displayName('KOFI MENSAH'), 'Kofi Mensah');
      expect(displayName('AMA SERWAA MENSAH'), 'Ama Serwaa Mensah');
      expect(displayName('TARKWA'), 'Tarkwa');
      expect(displayName('TARKWA CREDIT UNION'), 'Tarkwa Credit Union');
    });

    test('starts each part again after a hyphen, apostrophe or full stop', () {
      expect(displayName('ABENA ADU-BOAHEN'), 'Abena Adu-Boahen');
      expect(displayName("O'NEIL"), "O'Neil");
      expect(displayName('K.B. ASANTE'), 'K.B. Asante');
    });

    test('leaves a word that already has small letters as typed', () {
      expect(displayName('Kwame McDonald'), 'Kwame McDonald');
      expect(displayName('Kofi MENSAH'), 'Kofi Mensah');
    });

    test('tidies the spaces', () {
      expect(displayName('  AMA   MENSAH '), 'Ama Mensah');
      expect(displayName('   '), '');
    });
  });

  test('jsonName reads a name for display', () {
    expect(jsonName('TARKWA'), 'Tarkwa');
    expect(jsonName(' '), isNull);
    expect(jsonName(null), isNull);
    expect(jsonName(7), isNull);
  });

  test('a branch from the backend shows its name in title case', () {
    final branch = Branch.fromJson({'id': 'b-1', 'name': 'WEST TARKWA'});

    expect(branch?.name, 'West Tarkwa');
  });

  test('initials stay capitals', () {
    expect(initials('Kofi Mensah'), 'KM');
    expect(initials('EFUA'), 'E');
  });
}
