/// Why setup or the status check failed, in terms the setup screen can act
/// on. The first five come from the company backend's specific `code`
/// values once it sends them, and until then from what each status means
/// at that endpoint ("Company Backend — Session Log", Part C.1.3).
enum ProvisioningFailure {
  /// Activate 400 (`INVALID_SETUP_CODE`): no credit union has this code.
  invalidSetupCode,

  /// Activate 401 (`INVALID_TOKEN`): the registration token expired or is
  /// invalid.
  invalidToken,

  /// Activate 403 (`CREDIT_UNION_INACTIVE`): the credit union is suspended.
  creditUnionInactive,

  /// Activate 409 twice in a row (`DEVICE_ALREADY_TIED`): this computer
  /// belongs to another credit union.
  deviceAlreadyTied,

  /// Status check 401 (`INVALID_CONFIG`), or a config that fails the app's
  /// own checks: tampered, foreign or unreadable.
  invalidConfig,

  /// Register 400: a field was rejected.
  validation,

  /// A first 409 at activate: two activations may have met at the same
  /// moment, so it is tried once more.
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
