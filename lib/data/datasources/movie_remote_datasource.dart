import 'package:dio/dio.dart';

import '../../core/network/api_service.dart';
import '../models/credits_model.dart';
import '../models/movie_detail_model.dart';
import '../models/movie_model.dart';
import '../models/paged_response.dart';
import '../models/person_model.dart';
import '../models/video_model.dart';

class MovieRemoteDataSource {
  const MovieRemoteDataSource(this._apiService);

  final ApiService _apiService;

  Future<PagedResponse<MovieModel>> getTrendingMovies({int page = 1}) async {
    final json = await _apiService.getTrendingMovies(page: page);
    return PagedResponse.fromJson(json, MovieModel.fromJson);
  }

  Future<PagedResponse<MovieModel>> getPopularMovies({int page = 1}) async {
    final json = await _apiService.getPopularMovies(page: page);
    return PagedResponse.fromJson(json, MovieModel.fromJson);
  }

  Future<PagedResponse<MovieModel>> getNowPlayingMovies({int page = 1}) async {
    final json = await _apiService.getNowPlayingMovies(page: page);
    return PagedResponse.fromJson(json, MovieModel.fromJson);
  }

  Future<PagedResponse<MovieModel>> getUpcomingMovies({int page = 1}) async {
    final json = await _apiService.getUpcomingMovies(page: page);
    return PagedResponse.fromJson(json, MovieModel.fromJson);
  }

  Future<PagedResponse<MovieModel>> getTopRatedMovies({int page = 1}) async {
    final json = await _apiService.getTopRatedMovies(page: page);
    return PagedResponse.fromJson(json, MovieModel.fromJson);
  }

  Future<PagedResponse<MovieModel>> searchMovies(
    String query, {
    int page = 1,
    CancelToken? cancelToken,
  }) async {
    final json = await _apiService.searchMovies(
      query,
      page: page,
      cancelToken: cancelToken,
    );
    return PagedResponse.fromJson(json, MovieModel.fromJson);
  }

  Future<PagedResponse<PersonSummaryModel>> searchPeople(
    String query, {
    int page = 1,
    CancelToken? cancelToken,
  }) async {
    final json = await _apiService.searchPeople(
      query,
      page: page,
      cancelToken: cancelToken,
    );
    return PagedResponse.fromJson(json, PersonSummaryModel.fromJson);
  }

  Future<PagedResponse<MovieModel>> discoverMoviesByGenre(
    int genreId, {
    int page = 1,
  }) async {
    final json = await _apiService.discoverMoviesByGenre(genreId, page: page);
    return PagedResponse.fromJson(json, MovieModel.fromJson);
  }

  Future<List<GenreModel>> getGenres() async {
    final json = await _apiService.getMovieGenres();
    final raw = json['genres'];
    if (raw is! List) return const [];
    return raw
        .whereType<Map<String, dynamic>>()
        .map(GenreModel.fromJson)
        .toList();
  }

  Future<MovieDetailModel> getMovieDetail(int movieId) async {
    final json = await _apiService.getMovieDetail(movieId);
    return MovieDetailModel.fromJson(json);
  }

  Future<CreditsModel> getMovieCredits(int movieId) async {
    final json = await _apiService.getMovieCredits(movieId);
    return CreditsModel.fromJson(json);
  }

  Future<List<VideoModel>> getMovieVideos(int movieId) async {
    final json = await _apiService.getMovieVideos(movieId);
    final raw = json['results'];
    var videos = raw is List
        ? VideoModel.sortYoutubeVideos(
            raw
                .whereType<Map<String, dynamic>>()
                .map(VideoModel.fromJson)
                .toList(),
          )
        : <VideoModel>[];

    // Fallback: some TMDB entries only attach trailers without `en-US` tag.
    if (videos.isEmpty) {
      final fallbackJson = await _apiService.getMovieVideos(
        movieId,
        language: null,
      );
      final fallbackRaw = fallbackJson['results'];
      if (fallbackRaw is List) {
        videos = VideoModel.sortYoutubeVideos(
          fallbackRaw
              .whereType<Map<String, dynamic>>()
              .map(VideoModel.fromJson)
              .toList(),
        );
      }
    }
    return videos;
  }

  Future<PagedResponse<MovieModel>> getRecommendations(
    int movieId, {
    int page = 1,
  }) async {
    final json = await _apiService.getMovieRecommendations(movieId, page: page);
    return PagedResponse.fromJson(json, MovieModel.fromJson);
  }

  Future<PagedResponse<MovieModel>> getSimilarMovies(
    int movieId, {
    int page = 1,
  }) async {
    final json = await _apiService.getSimilarMovies(movieId, page: page);
    return PagedResponse.fromJson(json, MovieModel.fromJson);
  }

  Future<PersonDetailModel> getPersonDetail(int personId) async {
    final json = await _apiService.getPersonDetail(personId);
    return PersonDetailModel.fromJson(json);
  }

  Future<PersonMovieCreditsModel> getPersonMovieCredits(int personId) async {
    final json = await _apiService.getPersonMovieCredits(personId);
    return PersonMovieCreditsModel.fromJson(json);
  }
}
