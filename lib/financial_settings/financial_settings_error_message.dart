import '../api/api_exception.dart';
import '../api/error_codes.dart';
import '../members/member_api.dart' show commonFailureMessage;

/// A message for a failed read, or with [saving] a failed save, of the
/// financial settings.
String financialSettingsErrorMessage(Object error, {bool saving = false}) {
  if (error is! ApiException) return 'Something went wrong. Try again.';
  if (error.hasCode(ErrorCodes.settingsChanged)) {
    return 'Someone else changed the settings while you were editing. '
        'Reload them, then make your change again.';
  }
  if (error.hasCode(ErrorCodes.minFirstDepositBelowShareAmount)) {
    return "The minimum first deposit can't be less than the share amount.";
  }
  if (error.hasCode(ErrorCodes.withdrawalFeePercentTooHigh)) {
    return "A percentage withdrawal fee can't be more than 100%.";
  }
  return switch (error.failure) {
    ApiFailure.notFound =>
      "The server doesn't offer the financial settings yet. They'll appear "
          'here once it does.',
    ApiFailure.forbidden => 'Only managers can change the financial settings.',
    ApiFailure.network when saving =>
      "Couldn't reach the server, so it isn't clear whether the settings "
          'were saved. Reload them to check.',
    _ => commonFailureMessage(error, action: 'manage the financial settings'),
  };
}
