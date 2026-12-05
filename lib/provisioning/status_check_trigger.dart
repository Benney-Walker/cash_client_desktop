/// Why a status check runs (Company Backend doc, Part 3.6).
enum StatusCheckTrigger {
  /// The app started with a verified config.
  start,

  /// The window came back from being minimised, or the PC woke up. Skipped
  /// within five minutes of the last check that reached the server.
  foreground,

  /// The 30-minute timer.
  periodic,

  /// "Try again" on the suspended screen.
  retry,
}
