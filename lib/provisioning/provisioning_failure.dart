/// Why setup or the status check failed, in terms the setup screen can act
/// on. The first six come from the company backend's error `code`
/// ("Company Backend — Session Log", Part D.5).
enum ProvisioningFailure {
  /// Activate 400 (`INVALID_SETUP_CODE`): no credit union has this code.
  invalidSetupCode,

  /// Activate 401 (`INVALID_REGISTRATION_TOKEN`): the registration token
  /// expired or is invalid.
  invalidToken,

  /// Activate 403 (`CREDIT_UNION_INACTIVE`): the credit union is suspended.
  creditUnionInactive,

  /// Activate 409 (`DEVICE_ALREADY_TIED`): this computer belongs to another
  /// credit union.
  deviceAlreadyTied,

  /// Status check 401 (`INVALID_CONFIG`), or a config that fails the app's
  /// own checks: tampered, foreign or unreadable.
  invalidConfig,

  /// Activate 409 (`DATA_CONFLICT`): two activations met at the same
  /// moment, so it is tried once more.
  conflict,

  /// A 400 without a code: a field was rejected.
  validation,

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
