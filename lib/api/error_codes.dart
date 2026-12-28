/// The banking backend's error `code` values (its `ErrorCode` enum) that the
/// app acts on. The backend never renames a code (API Contract Changes,
/// 2026-12-22), so the app branches on these rather than on the English
/// message.
abstract final class ErrorCodes {
  // Sign-in.
  static const accountLocked = 'ACCOUNT_LOCKED';
  static const collectorMustUseApp = 'COLLECTOR_MUST_USE_APP';

  // Staff.
  static const staffAlreadyExists = 'STAFF_ALREADY_EXISTS';
  static const staffPhoneTaken = 'STAFF_PHONE_TAKEN';
  static const staffEmailTaken = 'STAFF_EMAIL_TAKEN';
  static const branchHasActiveAgent = 'BRANCH_HAS_ACTIVE_AGENT';
  static const branchNotFound = 'BRANCH_NOT_FOUND';

  // Members.
  static const memberPhoneTaken = 'MEMBER_PHONE_TAKEN';
  static const memberNotInYourBranch = 'MEMBER_NOT_IN_YOUR_BRANCH';
  static const invalidPhoneNumber = 'INVALID_PHONE_NUMBER';
  static const idNumberTaken = 'ID_NUMBER_TAKEN';
  static const nothingToChange = 'NOTHING_TO_CHANGE';
  static const invalidDateOfBirth = 'INVALID_DATE_OF_BIRTH';
  static const invalidAccountType = 'INVALID_ACCOUNT_TYPE';
  static const memberUpdatePending = 'MEMBER_UPDATE_PENDING';
  static const kycAlreadySubmitted = 'KYC_ALREADY_SUBMITTED';
  static const kycRecordNotFound = 'KYC_RECORD_NOT_FOUND';
  static const kycReuploadNotAllowed = 'KYC_REUPLOAD_NOT_ALLOWED';
  static const kycNotAwaitingReupload = 'KYC_NOT_AWAITING_REUPLOAD';

  // Reviews.
  static const kycNotReviewable = 'KYC_NOT_REVIEWABLE';
  static const updateRequestAlreadyReviewed = 'UPDATE_REQUEST_ALREADY_REVIEWED';

  // Financial settings.
  static const settingsChanged = 'SETTINGS_CHANGED';
  static const financialSettingsNotSet = 'FINANCIAL_SETTINGS_NOT_SET';
  static const minFirstDepositBelowShareAmount =
      'MIN_FIRST_DEPOSIT_BELOW_SHARE_AMOUNT';
  static const withdrawalFeePercentTooHigh = 'WITHDRAWAL_FEE_PERCENT_TOO_HIGH';

  // Loans.
  static const loanApplicationPending = 'LOAN_APPLICATION_PENDING';
  static const applicationAlreadyReviewed = 'APPLICATION_ALREADY_REVIEWED';

  // Every request while Bynex Labs has suspended the credit union.
  static const serviceSuspended = 'SERVICE_SUSPENDED';
}
