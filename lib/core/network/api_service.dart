import 'package:dio/dio.dart';

import '../config/api_config.dart';
import 'api_client.dart';

/// Low-level service mapping all required TMDB REST API v3 endpoints.
class ApiService {
  const ApiService(this._client);

  final ApiClient _client;

  Future<Map<String, dynamic>> getTrendingMovies({int page = 1}) {
    return _client.get(
      ApiConfig.trendingMoviesDay,
      queryParameters: {'page': page, 'language': ApiConfig.defaultLanguage},
    );
  }

  Future<Map<String, dynamic>> getPopularMovies({int page = 1}) {
    return _client.get(
      ApiConfig.popularMovies,
      queryParameters: {'page': page, 'language': ApiConfig.defaultLanguage},
    );
  }

  Future<Map<String, dynamic>> getNowPlayingMovies({int page = 1}) {
    return _client.get(
      ApiConfig.nowPlayingMovies,
      queryParameters: {'page': page, 'language': ApiConfig.defaultLanguage},
    );
  }

  Future<Map<String, dynamic>> getUpcomingMovies({int page = 1}) {
    return _client.get(
      ApiConfig.upcomingMovies,
      queryParameters: {'page': page, 'language': ApiConfig.defaultLanguage},
    );
  }

  Future<Map<String, dynamic>> getTopRatedMovies({int page = 1}) {
    return _client.get(
      ApiConfig.topRatedMovies,
      queryParameters: {'page': page, 'language': ApiConfig.defaultLanguage},
    );
  }

  Future<Map<String, dynamic>> searchMovies(
    String query, {
    int page = 1,
    CancelToken? cancelToken,
  }) {
    return _client.get(
      ApiConfig.searchMovies,
      queryParameters: {
        'query': query,
        'page': page,
        'include_adult': false,
        'language': ApiConfig.defaultLanguage,
      },
      cancelToken: cancelToken,
    );
  }

  Future<Map<String, dynamic>> searchPeople(
    String query, {
    int page = 1,
    CancelToken? cancelToken,
  }) {
    return _client.get(
      ApiConfig.searchPeople,
      queryParameters: {
        'query': query,
        'page': page,
        'include_adult': false,
        'language': ApiConfig.defaultLanguage,
      },
      cancelToken: cancelToken,
    );
  }

  Future<Map<String, dynamic>> discoverMoviesByGenre(
    int genreId, {
    int page = 1,
  }) {
    return _client.get(
      ApiConfig.discoverMovies,
      queryParameters: {
        'with_genres': genreId,
        'sort_by': 'popularity.desc',
        'page': page,
        'include_adult': false,
        'language': ApiConfig.defaultLanguage,
      },
    );
  }

  Future<Map<String, dynamic>> getMovieDetail(int movieId) {
    return _client.get(
      ApiConfig.movieDetail(movieId),
      queryParameters: {'language': ApiConfig.defaultLanguage},
    );
  }

  Future<Map<String, dynamic>> getMovieCredits(int movieId) {
    return _client.get(
      ApiConfig.movieCredits(movieId),
      queryParameters: {'language': ApiConfig.defaultLanguage},
    );
  }

  Future<Map<String, dynamic>> getMovieVideos(
    int movieId, {
    String? language = ApiConfig.defaultLanguage,
  }) {
    return _client.get(
      ApiConfig.movieVideos(movieId),
      queryParameters: language == null ? null : {'language': language},
    );
  }

  Future<Map<String, dynamic>> getMovieRecommendations(
    int movieId, {
    int page = 1,
  }) {
    return _client.get(
      ApiConfig.movieRecommendations(movieId),
      queryParameters: {'page': page, 'language': ApiConfig.defaultLanguage},
    );
  }

  Future<Map<String, dynamic>> getSimilarMovies(
    int movieId, {
    int page = 1,
  }) {
    return _client.get(
      ApiConfig.movieSimilar(movieId),
      queryParameters: {'page': page, 'language': ApiConfig.defaultLanguage},
    );
  }

  Future<Map<String, dynamic>> getMovieGenres() {
    return _client.get(
      ApiConfig.movieGenres,
      queryParameters: {'language': ApiConfig.defaultLanguage},
    );
  }

  Future<Map<String, dynamic>> getPersonDetail(int personId) {
    return _client.get(
      ApiConfig.personDetail(personId),
      queryParameters: {'language': ApiConfig.defaultLanguage},
    );
  }

  Future<Map<String, dynamic>> getPersonMovieCredits(int personId) {
    return _client.get(
      ApiConfig.personMovieCredits(personId),
      queryParameters: {'language': ApiConfig.defaultLanguage},
    );
  }
}
