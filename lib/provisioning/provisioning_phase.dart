/// Where this computer is in first-run setup.
enum ProvisioningPhase {
  /// Reading the stored setup.
  starting,

  /// No valid config: the setup screen is shown.
  needsSetup,

  /// A verified config: the credit union's sign-in screen is shown.
  ready,

  /// The credit union was suspended by Bynex Labs: staff are signed out and
  /// the suspended screen is shown; the config is kept.
  suspended,

  /// The computer's ID or the stored setup couldn't be read, or the build
  /// can't do setup; the setup screen explains and offers to try again.
  failed,
}
