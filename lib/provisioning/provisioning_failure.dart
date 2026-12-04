/// Why setup or the status check failed, in terms the setup screen can act
/// on. The first five match the company backend's `code` values (project
/// doc "New feature", sections 3, 4 and 7).
enum ProvisioningFailure {
  /// 400 `INVALID_SETUP_CODE`: no credit union has this code.
  invalidSetupCode,

  /// 401 `INVALID_TOKEN`: the registration token expired or is invalid.
  invalidToken,

  /// 403 `CREDIT_UNION_INACTIVE`: the credit union is suspended.
  creditUnionInactive,

  /// 409 `DEVICE_ALREADY_TIED`: this computer belongs to another credit
  /// union.
  deviceAlreadyTied,

  /// 401 `INVALID_CONFIG` from the status check, or a config that fails
  /// the app's own checks: tampered, foreign or unreadable.
  invalidConfig,

  /// 400 without a code: a field was rejected.
  validation,

  /// 409 without a code: two activations at the same moment.
  conflict,

  /// 5xx.
  server,

  /// No connection, DNS failure, timeout and the like.
  network,

  /// The build has no company backend address or public key.
  notConfigured,

  /// This computer's ID couldn't be read, or its setup couldn't be saved.
  deviceUnavailable,

  /// Anything else.
  unexpected,
}
