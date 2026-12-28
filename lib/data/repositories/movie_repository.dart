import 'package:dio/dio.dart';

import '../datasources/movie_remote_datasource.dart';
import '../models/credits_model.dart';
import '../models/movie_detail_model.dart';
import '../models/movie_model.dart';
import '../models/paged_response.dart';
import '../models/person_model.dart';
import '../models/video_model.dart';

abstract class MovieRepository {
  Future<PagedResponse<MovieModel>> getTrendingMovies({int page = 1});
  Future<PagedResponse<MovieModel>> getPopularMovies({int page = 1});
  Future<PagedResponse<MovieModel>> getNowPlayingMovies({int page = 1});
  Future<PagedResponse<MovieModel>> getUpcomingMovies({int page = 1});
  Future<PagedResponse<MovieModel>> getTopRatedMovies({int page = 1});
  Future<PagedResponse<MovieModel>> searchMovies(
    String query, {
    int page = 1,
    CancelToken? cancelToken,
  });
  Future<PagedResponse<PersonSummaryModel>> searchPeople(
    String query, {
    int page = 1,
    CancelToken? cancelToken,
  });
  Future<PagedResponse<MovieModel>> discoverMoviesByGenre(
    int genreId, {
    int page = 1,
  });
  Future<List<GenreModel>> getGenres({bool forceRefresh = false});
  Future<MovieDetailModel> getMovieDetail(int movieId);
  Future<CreditsModel> getMovieCredits(int movieId);
  Future<List<VideoModel>> getMovieVideos(int movieId);
  Future<PagedResponse<MovieModel>> getRecommendations(
    int movieId, {
    int page = 1,
  });
  Future<PagedResponse<MovieModel>> getSimilarMovies(
    int movieId, {
    int page = 1,
  });
  Future<PersonDetailModel> getPersonDetail(int personId);
  Future<PersonMovieCreditsModel> getPersonMovieCredits(int personId);
}

class MovieRepositoryImpl implements MovieRepository {
  MovieRepositoryImpl(this._remoteDataSource);

  final MovieRemoteDataSource _remoteDataSource;
  List<GenreModel>? _cachedGenres;

  @override
  Future<PagedResponse<MovieModel>> getTrendingMovies({int page = 1}) =>
      _remoteDataSource.getTrendingMovies(page: page);

  @override
  Future<PagedResponse<MovieModel>> getPopularMovies({int page = 1}) =>
      _remoteDataSource.getPopularMovies(page: page);

  @override
  Future<PagedResponse<MovieModel>> getNowPlayingMovies({int page = 1}) =>
      _remoteDataSource.getNowPlayingMovies(page: page);

  @override
  Future<PagedResponse<MovieModel>> getUpcomingMovies({int page = 1}) =>
      _remoteDataSource.getUpcomingMovies(page: page);

  @override
  Future<PagedResponse<MovieModel>> getTopRatedMovies({int page = 1}) =>
      _remoteDataSource.getTopRatedMovies(page: page);

  @override
  Future<PagedResponse<MovieModel>> searchMovies(
    String query, {
    int page = 1,
    CancelToken? cancelToken,
  }) =>
      _remoteDataSource.searchMovies(
        query,
        page: page,
        cancelToken: cancelToken,
      );

  @override
  Future<PagedResponse<PersonSummaryModel>> searchPeople(
    String query, {
    int page = 1,
    CancelToken? cancelToken,
  }) =>
      _remoteDataSource.searchPeople(
        query,
        page: page,
        cancelToken: cancelToken,
      );

  @override
  Future<PagedResponse<MovieModel>> discoverMoviesByGenre(
    int genreId, {
    int page = 1,
  }) =>
      _remoteDataSource.discoverMoviesByGenre(genreId, page: page);

  @override
  Future<List<GenreModel>> getGenres({bool forceRefresh = false}) async {
    if (!forceRefresh && _cachedGenres != null && _cachedGenres!.isNotEmpty) {
      return _cachedGenres!;
    }
    final genres = await _remoteDataSource.getGenres();
    _cachedGenres = genres;
    return genres;
  }

  @override
  Future<MovieDetailModel> getMovieDetail(int movieId) =>
      _remoteDataSource.getMovieDetail(movieId);

  @override
  Future<CreditsModel> getMovieCredits(int movieId) =>
      _remoteDataSource.getMovieCredits(movieId);

  @override
  Future<List<VideoModel>> getMovieVideos(int movieId) =>
      _remoteDataSource.getMovieVideos(movieId);

  @override
  Future<PagedResponse<MovieModel>> getRecommendations(
    int movieId, {
    int page = 1,
  }) =>
      _remoteDataSource.getRecommendations(movieId, page: page);

  @override
  Future<PagedResponse<MovieModel>> getSimilarMovies(
    int movieId, {
    int page = 1,
  }) =>
      _remoteDataSource.getSimilarMovies(movieId, page: page);

  @override
  Future<PersonDetailModel> getPersonDetail(int personId) =>
      _remoteDataSource.getPersonDetail(personId);

  @override
  Future<PersonMovieCreditsModel> getPersonMovieCredits(int personId) =>
      _remoteDataSource.getPersonMovieCredits(personId);
}
