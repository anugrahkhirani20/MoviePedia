import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/providers/app_providers.dart';
import '../../../data/models/movie_model.dart';
import '../../../data/models/paged_response.dart';
import '../../../shared/widgets/movie_card.dart';
import '../../../shared/widgets/shimmer_widgets.dart';
import '../../../shared/widgets/state_views.dart';
import 'home_provider.dart';

/// Paginated movie grid screen for both categories (Trending, Popular, etc.)
/// and genre discovery.
class MovieCategoryScreen extends ConsumerStatefulWidget {
  const MovieCategoryScreen({
    super.key,
    required this.title,
    this.category,
    this.genreId,
  });

  final String title;
  final MovieCategory? category;
  final int? genreId;

  @override
  ConsumerState<MovieCategoryScreen> createState() =>
      _MovieCategoryScreenState();
}

class _MovieCategoryScreenState extends ConsumerState<MovieCategoryScreen> {
  final ScrollController _scrollController = ScrollController();
  final List<MovieModel> _movies = [];
  int _page = 0;
  int _totalPages = 1;
  bool _isInitialLoading = true;
  bool _isLoadingMore = false;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _loadNextPage(reset: true);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 320) {
      if (!_isLoadingMore && !_isInitialLoading && _page < _totalPages) {
        _loadNextPage();
      }
    }
  }

  Future<PagedResponse<MovieModel>> _fetchPage(int page) {
    final repo = ref.read(movieRepositoryProvider);
    if (widget.genreId != null) {
      return repo.discoverMoviesByGenre(widget.genreId!, page: page);
    }
    return switch (widget.category ?? MovieCategory.popular) {
      MovieCategory.trending => repo.getTrendingMovies(page: page),
      MovieCategory.popular => repo.getPopularMovies(page: page),
      MovieCategory.nowPlaying => repo.getNowPlayingMovies(page: page),
      MovieCategory.upcoming => repo.getUpcomingMovies(page: page),
      MovieCategory.topRated => repo.getTopRatedMovies(page: page),
    };
  }

  Future<void> _loadNextPage({bool reset = false}) async {
    if (reset) {
      setState(() {
        _isInitialLoading = true;
        _error = null;
        _page = 0;
        _totalPages = 1;
      });
    } else {
      setState(() => _isLoadingMore = true);
    }

    try {
      final targetPage = reset ? 1 : _page + 1;
      final response = await _fetchPage(targetPage);
      if (!mounted) return;
      setState(() {
        if (reset) {
          _movies
            ..clear()
            ..addAll(response.results);
        } else {
          final existingIds = _movies.map((m) => m.id).toSet();
          _movies.addAll(
            response.results.where((m) => !existingIds.contains(m.id)),
          );
        }
        _page = response.page;
        _totalPages = response.totalPages;
        _isInitialLoading = false;
        _isLoadingMore = false;
        _error = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isInitialLoading = false;
        _isLoadingMore = false;
        if (_movies.isEmpty) {
          _error = e;
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(e.toString())),
          );
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: () => _loadNextPage(reset: true),
        child: _buildBody(),
      ),
    );
  }

  Widget _buildBody() {
    if (_isInitialLoading) {
      return const SingleChildScrollView(child: MovieGridShimmer(itemCount: 12));
    }

    if (_error != null && _movies.isEmpty) {
      return ListView(
        children: [
          ErrorStateView(
            error: _error!,
            onRetry: () => _loadNextPage(reset: true),
          ),
        ],
      );
    }

    if (_movies.isEmpty) {
      return ListView(
        children: [
          EmptyStateView(
            icon: Icons.movie_outlined,
            title: 'No Movies Available',
            subtitle: 'No movies matched this category right now.',
            actionLabel: 'Refresh',
            onAction: () => _loadNextPage(reset: true),
          ),
        ],
      );
    }

    return CustomScrollView(
      controller: _scrollController,
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
          sliver: SliverGrid(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 10,
              mainAxisSpacing: 16,
              childAspectRatio: 0.45,
            ),
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                final movie = _movies[index];
                return MovieCard(
                  movie: movie,
                  width: double.infinity,
                  compact: true,
                  onTap: () => context.push('/movie/${movie.id}'),
                );
              },
              childCount: _movies.length,
            ),
          ),
        ),
        if (_isLoadingMore)
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 20),
              child: Center(
                child: CircularProgressIndicator(color: AppColors.primary),
              ),
            ),
          ),
        const SliverToBoxAdapter(child: SizedBox(height: 16)),
      ],
    );
  }
}
