/// What the company backend says about this computer (Company Backend doc,
/// Part 3.4).
enum DeviceStatus {
  /// Still tied to its credit union.
  active,

  /// Released by Bynex Labs, or the config belongs to an older install.
  released,

  /// The credit union was deactivated by Bynex Labs. The computer keeps its
  /// config and app ID and works again once the credit union is active.
  suspended,
}
