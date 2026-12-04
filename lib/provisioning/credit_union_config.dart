/// The verified config this computer runs on: which credit union it belongs
/// to and where that credit union's backend is.
class CreditUnionConfig {
  const CreditUnionConfig({
    required this.signedConfig,
    required this.creditUnionId,
    required this.creditUnionName,
    required this.backendBaseUrl,
    this.isDeveloperOverride = false,
  });

  /// A developer build with `API_BASE_URL`: no setup, no status check.
  const CreditUnionConfig.developer({
    required this.creditUnionName,
    required this.backendBaseUrl,
  })  : signedConfig = '',
        creditUnionId = '',
        isDeveloperOverride = true;

  /// The config exactly as the company backend sent it, kept so it can be
  /// checked again at every start and sent back to the status check.
  final String signedConfig;

  final String creditUnionId;
  final String creditUnionName;

  /// The credit union's backend, without a trailing slash.
  final String backendBaseUrl;

  final bool isDeveloperOverride;
}
