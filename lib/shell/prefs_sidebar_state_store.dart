import 'package:shared_preferences/shared_preferences.dart';

import 'sidebar_state_store.dart';

class PrefsSidebarStateStore implements SidebarStateStore {
  PrefsSidebarStateStore([SharedPreferencesAsync? prefs])
      : _prefs = prefs ?? SharedPreferencesAsync();

  static const _rememberKey = 'sidebar_remember';
  static const _expandedKey = 'sidebar_expanded';

  final SharedPreferencesAsync _prefs;

  @override
  Future<bool?> readRemember() => _prefs.getBool(_rememberKey);

  @override
  Future<void> saveRemember(bool remember) =>
      _prefs.setBool(_rememberKey, remember);

  @override
  Future<bool?> readExpanded() => _prefs.getBool(_expandedKey);

  @override
  Future<void> saveExpanded(bool expanded) =>
      _prefs.setBool(_expandedKey, expanded);

  @override
  Future<void> clearExpanded() => _prefs.remove(_expandedKey);
}
