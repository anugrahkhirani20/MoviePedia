import 'package:flutter/foundation.dart';

/// Centralized configuration for The Movie Database (TMDB) REST API v3.
///
/// Provide your TMDB Read Access Token (Bearer Token) at build/run time via:
/// ```bash
/// flutter run --dart-define=TMDB_BEARER_TOKEN=your_token_here
/// ```
/// or using a JSON file ignored by git:
/// ```bash
/// flutter run --dart-define-from-file=.env.json
/// ```
///
/// Users can also configure the token at runtime from the Profile screen,
/// where it is persisted via FlutterSecureStorage. Never hardcode secret
/// tokens in source code or commit them to public repositories.
class ApiConfig {
  const ApiConfig._();

  static const String baseUrl = 'https://api.themoviedb.org/3';
  static const String imageBaseUrl = 'https://image.tmdb.org/t/p/w500';
  static const String backdropBaseUrl = 'https://image.tmdb.org/t/p/w780';
  static const String profileBaseUrl = 'https://image.tmdb.org/t/p/w185';
  static const String originalImageBaseUrl = 'https://image.tmdb.org/t/p/original';

  /// Compile-time TMDB Bearer Token passed via `--dart-define`.
  static const String envBearerToken = String.fromEnvironment(
    'TMDB_BEARER_TOKEN',
    defaultValue: '',
  );

  /// Default API language.
  static const String defaultLanguage = 'en-US';

  /// Default network timeouts.
  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 20);
  static const Duration sendTimeout = Duration(seconds: 15);

  /// Movie Discovery endpoints.
  static const String trendingMoviesDay = '/trending/movie/day';
  static const String popularMovies = '/movie/popular';
  static const String nowPlayingMovies = '/movie/now_playing';
  static const String upcomingMovies = '/movie/upcoming';
  static const String topRatedMovies = '/movie/top_rated';

  /// Search endpoints.
  static const String searchMovies = '/search/movie';
  static const String searchPeople = '/search/person';

  /// Discover endpoint (used for filtering movies by genre).
  static const String discoverMovies = '/discover/movie';

  /// Genre endpoint.
  static const String movieGenres = '/genre/movie/list';

  /// Movie Detail endpoints.
  static String movieDetail(int movieId) => '/movie/$movieId';
  static String movieCredits(int movieId) => '/movie/$movieId/credits';
  static String movieVideos(int movieId) => '/movie/$movieId/videos';
  static String movieRecommendations(int movieId) =>
      '/movie/$movieId/recommendations';
  static String movieSimilar(int movieId) => '/movie/$movieId/similar';

  /// Person endpoints.
  static String personDetail(int personId) => '/person/$personId';
  static String personMovieCredits(int personId) =>
      '/person/$personId/movie_credits';

  /// Safely builds a TMDB image URL from a relative path.
  /// Returns `null` if the path is empty or invalid.
  static String? buildPosterUrl(String? path) =>
      _buildImageUrl(imageBaseUrl, path);

  static String? buildBackdropUrl(String? path) =>
      _buildImageUrl(backdropBaseUrl, path);

  static String? buildProfileUrl(String? path) =>
      _buildImageUrl(profileBaseUrl, path);

  static String? buildOriginalImageUrl(String? path) =>
      _buildImageUrl(originalImageBaseUrl, path);

  static String? _buildImageUrl(String base, String? path) {
    if (path == null) return null;
    final trimmed = path.trim();
    if (trimmed.isEmpty || trimmed == 'null') return null;
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return Uri.tryParse(trimmed)?.hasAbsolutePath == true ? trimmed : null;
    }
    final normalized = trimmed.startsWith('/') ? trimmed : '/$trimmed';
    return '$base$normalized';
  }

  /// Checks whether a compile-time token appears configured (without exposing it).
  @visibleForTesting
  static bool hasValidFormat(String token) {
    final cleaned = token.trim();
    return cleaned.isNotEmpty &&
        cleaned != 'YOUR_TMDB_READ_ACCESS_TOKEN_V4_HERE';
  }

  static bool get hasEnvToken => hasValidFormat(envBearerToken);
}
