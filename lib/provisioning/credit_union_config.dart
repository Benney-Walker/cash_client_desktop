/// The verified config this computer runs on: which credit union it belongs
/// to and where that credit union's backend is.
class CreditUnionConfig {
  const CreditUnionConfig({
    required this.signedConfig,
    required this.creditUnionId,
    required this.creditUnionName,
    required this.backendBaseUrl,
    this.passwordResetUrl,
    this.isDeveloperOverride = false,
  });

  /// A developer build with `API_BASE_URL`: no setup, no status check.
  const CreditUnionConfig.developer({
    required this.creditUnionName,
    required this.backendBaseUrl,
  })  : signedConfig = '',
        creditUnionId = '',
        passwordResetUrl = null,
        isDeveloperOverride = true;

  /// The config exactly as the company backend sent it, kept so it can be
  /// checked again at every start and sent back to the status check.
  final String signedConfig;

  final String creditUnionId;
  final String creditUnionName;

  /// The credit union's backend, without a trailing slash.
  final String backendBaseUrl;

  /// The credit union's password reset website, which "Forgot password?"
  /// opens; null when the config has none or one the app can't use, and in
  /// developer builds (which have no config).
  final String? passwordResetUrl;

  final bool isDeveloperOverride;
}
