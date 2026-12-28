import 'package:shared_preferences/shared_preferences.dart';

import '../constants/app_constants.dart';

/// Persistent local storage backed by SharedPreferences.
class LocalStorageService {
  LocalStorageService(this._prefs);

  final SharedPreferences _prefs;

  String? getWatchlistJson() =>
      _prefs.getString(AppConstants.watchlistStorageKey);

  Future<void> saveWatchlistJson(String jsonString) =>
      _prefs.setString(AppConstants.watchlistStorageKey, jsonString);

  List<String> getRecentSearches() =>
      _prefs.getStringList(AppConstants.recentSearchesStorageKey) ?? <String>[];

  Future<void> saveRecentSearches(List<String> searches) =>
      _prefs.setStringList(AppConstants.recentSearchesStorageKey, searches);

  String? getThemeMode() => _prefs.getString(AppConstants.themeModeStorageKey);

  Future<void> saveThemeMode(String mode) =>
      _prefs.setString(AppConstants.themeModeStorageKey, mode);
}
