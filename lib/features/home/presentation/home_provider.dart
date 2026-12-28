import 'package:equatable/equatable.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/app_providers.dart';
import '../../../data/models/movie_model.dart';
import '../../../data/models/paged_response.dart';

enum MovieCategory {
  trending('Trending Today'),
  popular('Popular Movies'),
  nowPlaying('Now Playing'),
  upcoming('Upcoming Movies'),
  topRated('Top Rated Movies');

  const MovieCategory(this.title);
  final String title;

  static MovieCategory fromKey(String key) {
    return MovieCategory.values.firstWhere(
      (c) => c.name == key,
      orElse: () => MovieCategory.popular,
    );
  }
}

class HomeFeedData extends Equatable {
  const HomeFeedData({
    required this.trending,
    required this.popular,
    required this.nowPlaying,
    required this.upcoming,
    required this.topRated,
    required this.genres,
  });

  final List<MovieModel> trending;
  final List<MovieModel> popular;
  final List<MovieModel> nowPlaying;
  final List<MovieModel> upcoming;
  final List<MovieModel> topRated;
  final List<GenreModel> genres;

  MovieModel? get featuredMovie => trending.isNotEmpty
      ? trending.first
      : (popular.isNotEmpty ? popular.first : null);

  bool get isCompletelyEmpty =>
      trending.isEmpty &&
      popular.isEmpty &&
      nowPlaying.isEmpty &&
      upcoming.isEmpty &&
      topRated.isEmpty;

  @override
  List<Object?> get props =>
      [trending, popular, nowPlaying, upcoming, topRated, genres];
}

final homeFeedProvider =
    AsyncNotifierProvider<HomeFeedNotifier, HomeFeedData>(HomeFeedNotifier.new);

class HomeFeedNotifier extends AsyncNotifier<HomeFeedData> {
  @override
  Future<HomeFeedData> build() {
    ref.watch(tokenRevisionProvider);
    return _fetchAll();
  }

  Future<List<MovieModel>> _safeMovies(
    Future<PagedResponse<MovieModel>> future,
  ) async {
    try {
      return (await future).results;
    } catch (_) {
      return const [];
    }
  }

  Future<List<GenreModel>> _safeGenres(
    Future<List<GenreModel>> future,
  ) async {
    try {
      return await future;
    } catch (_) {
      return const [];
    }
  }

  Future<HomeFeedData> _fetchAll() async {
    final repo = ref.read(movieRepositoryProvider);

    // Primary request surfaces auth/network errors clearly instead of masking them.
    final trendingResp = await repo.getTrendingMovies();

    final extras = await Future.wait<dynamic>([
      _safeMovies(repo.getPopularMovies()),
      _safeMovies(repo.getNowPlayingMovies()),
      _safeMovies(repo.getUpcomingMovies()),
      _safeMovies(repo.getTopRatedMovies()),
      _safeGenres(repo.getGenres()),
    ]);

    return HomeFeedData(
      trending: trendingResp.results,
      popular: extras[0] as List<MovieModel>,
      nowPlaying: extras[1] as List<MovieModel>,
      upcoming: extras[2] as List<MovieModel>,
      topRated: extras[3] as List<MovieModel>,
      genres: extras[4] as List<GenreModel>,
    );
  }

  Future<void> refresh() async {
    if (!state.hasValue) {
      state = const AsyncLoading();
    }
    state = await AsyncValue.guard(_fetchAll);
  }
}

class PaginatedMoviesState extends Equatable {
  const PaginatedMoviesState({
    this.movies = const [],
    this.currentPage = 0,
    this.totalPages = 1,
    this.isInitialLoading = true,
    this.isLoadingMore = false,
    this.error,
  });

  final List<MovieModel> movies;
  final int currentPage;
  final int totalPages;
  final bool isInitialLoading;
  final bool isLoadingMore;
  final Object? error;

  bool get hasMore => currentPage < totalPages;

  PaginatedMoviesState copyWith({
    List<MovieModel>? movies,
    int? currentPage,
    int? totalPages,
    bool? isInitialLoading,
    bool? isLoadingMore,
    Object? error,
    bool clearError = false,
  }) {
    return PaginatedMoviesState(
      movies: movies ?? this.movies,
      currentPage: currentPage ?? this.currentPage,
      totalPages: totalPages ?? this.totalPages,
      isInitialLoading: isInitialLoading ?? this.isInitialLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      error: clearError ? null : (error ?? this.error),
    );
  }

  @override
  List<Object?> get props => [
        movies,
        currentPage,
        totalPages,
        isInitialLoading,
        isLoadingMore,
        error,
      ];
}
