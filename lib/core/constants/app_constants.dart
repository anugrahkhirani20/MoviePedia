class AppConstants {
  const AppConstants._();

  static const String appName = 'MoviePedia';
  static const String appTagline = 'Discover cinema, track your watchlist.';
  static const String tmdbAttributionText =
      'This product uses the TMDB API but is not endorsed or certified by TMDB.';
  static const String tmdbUrl = 'https://www.themoviedb.org/';
  static const String developerName = 'MoviePedia Team';
  static const String developerSubtitle = 'Senior Flutter Engineering';
  static const String developerContact = 'support@moviepedia.app';

  // Local storage keys
  static const String watchlistStorageKey = 'moviepedia_watchlist_v1';
  static const String recentSearchesStorageKey = 'moviepedia_recent_searches_v1';
  static const String themeModeStorageKey = 'moviepedia_theme_mode_v1';
  static const String secureTmdbTokenKey = 'moviepedia_tmdb_bearer_token';

  // UX limits & timings
  static const int maxRecentSearches = 10;
  static const Duration searchDebounceDuration = Duration(milliseconds: 450);
  static const Duration splashDuration = Duration(milliseconds: 1900);
}
