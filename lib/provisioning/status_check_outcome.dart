/// What a status check found, for the suspended screen's "Try again".
enum StatusCheckOutcome {
  /// Still tied and active; the app is (back) at sign-in.
  active,

  /// The credit union is still suspended.
  suspended,

  /// Released, or the config was refused: the app is back at setup.
  backToSetup,

  /// The company backend couldn't be reached or answered with an error;
  /// nothing changed.
  unreachable,

  /// Not run: no config, a developer build, or a foreground check too soon
  /// after the last one.
  skipped,
}
