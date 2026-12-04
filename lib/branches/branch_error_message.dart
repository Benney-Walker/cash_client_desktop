import '../api/api_exception.dart';
import '../members/member_api.dart' show commonFailureMessage;

/// A message for a failed branch call. The backend's 400 and 409 reasons
/// ("A branch with this name already exists", "Branch name can't be
/// empty") are written for staff, so they're shown as they are (owner
/// decision 4 December 2026, also after a lost answer).
String branchErrorMessage(Object error) {
  if (error is! ApiException) {
    return 'Something went wrong. Try again.';
  }
  final message = (error.message ?? '').trim();
  switch (error.failure) {
    case ApiFailure.conflict:
    case ApiFailure.validation:
      if (message.isNotEmpty) {
        return message.endsWith('.') ? message : '$message.';
      }
    case ApiFailure.forbidden:
      return 'Only administrators can add branches.';
    case ApiFailure.network:
      return "Couldn't reach the server, so it isn't clear whether the "
          'branch was added. Refresh the list before trying again.';
    default:
      break;
  }
  return commonFailureMessage(error, action: 'manage branches');
}
