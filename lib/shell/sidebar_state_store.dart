export 'prefs_sidebar_state_store.dart';

/// Saves the sidebar's collapsed/expanded state and whether to remember it.
///
/// Like the light/dark choice, this is a setting for the computer rather than
/// for the signed-in staff member, and it isn't sensitive.
abstract interface class SidebarStateStore {
  /// Whether to remember the sidebar state, or null if never chosen.
  Future<bool?> readRemember();
  Future<void> saveRemember(bool remember);

  /// The last saved state (true = expanded), or null if none is saved.
  Future<bool?> readExpanded();
  Future<void> saveExpanded(bool expanded);
  Future<void> clearExpanded();
}
