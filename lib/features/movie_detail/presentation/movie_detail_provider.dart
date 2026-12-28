import 'package:equatable/equatable.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/app_providers.dart';
import '../../../data/models/credits_model.dart';
import '../../../data/models/movie_detail_model.dart';
import '../../../data/models/movie_model.dart';
import '../../../data/models/paged_response.dart';
import '../../../data/models/video_model.dart';

class MovieDetailBundle extends Equatable {
  const MovieDetailBundle({
    required this.detail,
    required this.credits,
    required this.videos,
    required this.recommendations,
    required this.similar,
  });

  final MovieDetailModel detail;
  final CreditsModel credits;
  final List<VideoModel> videos;
  final List<MovieModel> recommendations;
  final List<MovieModel> similar;

  VideoModel? get primaryTrailer => VideoModel.pickBestTrailer(videos);

  @override
  List<Object?> get props => [
        detail,
        credits,
        videos,
        recommendations,
        similar,
      ];
}

final movieDetailBundleProvider =
    FutureProvider.family<MovieDetailBundle, int>((ref, movieId) async {
  ref.watch(tokenRevisionProvider);
  final repo = ref.watch(movieRepositoryProvider);

  // Fetch primary detail first so an invalid ID fails cleanly without wasted calls.
  final detail = await repo.getMovieDetail(movieId);

  final extras = await Future.wait<dynamic>([
    repo.getMovieCredits(movieId).catchError(
          (_) => const CreditsModel(cast: [], crew: []),
        ),
    repo.getMovieVideos(movieId).catchError((_) => const <VideoModel>[]),
    repo.getRecommendations(movieId).catchError(
          (_) => const PagedResponse<MovieModel>(
            page: 1,
            results: [],
            totalPages: 1,
            totalResults: 0,
          ),
        ),
    repo.getSimilarMovies(movieId).catchError(
          (_) => const PagedResponse<MovieModel>(
            page: 1,
            results: [],
            totalPages: 1,
            totalResults: 0,
          ),
        ),
  ]);

  return MovieDetailBundle(
    detail: detail,
    credits: extras[0] as CreditsModel,
    videos: extras[1] as List<VideoModel>,
    recommendations: (extras[2] as PagedResponse<MovieModel>).results,
    similar: (extras[3] as PagedResponse<MovieModel>).results,
  );
});
