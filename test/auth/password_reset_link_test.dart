import 'package:cash_client_desktop/auth/password_reset_link.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const resetSite = 'https://reset.tarkwacu.com/password-reset';

  test('opens the reset website with the staff ID filled in', () {
    final uri = passwordResetUri(resetSite, staffId: ' STF0012 ');

    expect(uri.toString(), '$resetSite?staffId=STF0012');
  });

  test('leaves the staff ID out when none was typed', () {
    expect(passwordResetUri(resetSite).toString(), resetSite);
  });

  test('keeps a query the address already has', () {
    expect(
      passwordResetUri('https://reset.tarkwacu.com/?lang=en', staffId: 'STF1')
          .toString(),
      'https://reset.tarkwacu.com/?lang=en&staffId=STF1',
    );
  });
}
