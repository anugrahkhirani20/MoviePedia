import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/providers/app_providers.dart';
import '../../../data/models/movie_model.dart';
import '../../../data/models/person_model.dart';
import '../../../shared/components/section_header.dart';
import '../../../shared/widgets/app_network_image.dart';
import '../../../shared/widgets/movie_card.dart';
import '../../../shared/widgets/shimmer_widgets.dart';
import '../../../shared/widgets/state_views.dart';
import '../../home/presentation/home_provider.dart';
import 'search_provider.dart';

enum _SearchMode { movies, people }

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({
    super.key,
    this.autoFocus = false,
  });

  final bool autoFocus;

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  final ScrollController _scrollController = ScrollController();

  Timer? _debounce;
  CancelToken? _cancelToken;

  _SearchMode _mode = _SearchMode.movies;
  String _activeQuery = '';
  List<MovieModel> _movieResults = const [];
  List<PersonSummaryModel> _personResults = const [];
  int _page = 0;
  int _totalPages = 1;
  bool _isLoading = false;
  bool _isLoadingMore = false;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    if (widget.autoFocus) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _focusNode.requestFocus();
      });
    }
  }

  @override
  void didUpdateWidget(covariant SearchScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.autoFocus && !oldWidget.autoFocus) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _focusNode.requestFocus();
      });
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _cancelToken?.cancel();
    _controller.dispose();
    _focusNode.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_activeQuery.isEmpty) return;
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 280) {
      if (!_isLoading && !_isLoadingMore && _page < _totalPages) {
        _performSearch(_activeQuery, page: _page + 1, append: true);
      }
    }
  }

  void _onModeChanged(_SearchMode nextMode) {
    if (_mode == nextMode) return;
    setState(() {
      _mode = nextMode;
      _movieResults = const [];
      _personResults = const [];
      _page = 0;
      _totalPages = 1;
      _error = null;
    });
    final trimmed = _controller.text.trim();
    if (trimmed.isNotEmpty) {
      _performSearch(trimmed, page: 1);
    }
  }

  void _onQueryChanged(String value) {
    _debounce?.cancel();
    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      _cancelToken?.cancel();
      setState(() {
        _activeQuery = '';
        _movieResults = const [];
        _personResults = const [];
        _error = null;
        _isLoading = false;
        _isLoadingMore = false;
        _page = 0;
        _totalPages = 1;
      });
      return;
    }

    _debounce = Timer(AppConstants.searchDebounceDuration, () {
      _performSearch(trimmed, page: 1, saveToHistory: true);
    });
  }

  void _submitSearch(String value) {
    _debounce?.cancel();
    final trimmed = value.trim();
    if (trimmed.isEmpty) return;
    _performSearch(trimmed, page: 1, saveToHistory: true);
  }

  Future<void> _performSearch(
    String query, {
    int page = 1,
    bool append = false,
    bool saveToHistory = false,
  }) async {
    _cancelToken?.cancel();
    final token = CancelToken();
    _cancelToken = token;

    setState(() {
      _activeQuery = query;
      if (append) {
        _isLoadingMore = true;
      } else {
        _isLoading = true;
        _error = null;
      }
    });

    try {
      final repo = ref.read(movieRepositoryProvider);
      if (_mode == _SearchMode.movies) {
        final response = await repo.searchMovies(
          query,
          page: page,
          cancelToken: token,
        );
        if (!mounted || token.isCancelled) return;
        if (saveToHistory) {
          ref.read(recentSearchesProvider.notifier).addSearch(query);
        }
        setState(() {
          if (append) {
            final ids = _movieResults.map((m) => m.id).toSet();
            _movieResults = [
              ..._movieResults,
              ...response.results.where((m) => !ids.contains(m.id)),
            ];
          } else {
            _movieResults = response.results;
          }
          _page = response.page;
          _totalPages = response.totalPages;
          _isLoading = false;
          _isLoadingMore = false;
          _error = null;
        });
      } else {
        final response = await repo.searchPeople(
          query,
          page: page,
          cancelToken: token,
        );
        if (!mounted || token.isCancelled) return;
        if (saveToHistory) {
          ref.read(recentSearchesProvider.notifier).addSearch(query);
        }
        setState(() {
          if (append) {
            final ids = _personResults.map((p) => p.id).toSet();
            _personResults = [
              ..._personResults,
              ...response.results.where((p) => !ids.contains(p.id)),
            ];
          } else {
            _personResults = response.results;
          }
          _page = response.page;
          _totalPages = response.totalPages;
          _isLoading = false;
          _isLoadingMore = false;
          _error = null;
        });
      }
    } on ApiException catch (e) {
      if (e.type == ApiErrorType.cancelled || !mounted) return;
      setState(() {
        _isLoading = false;
        _isLoadingMore = false;
        if (!append) _error = e;
      });
    } catch (e) {
      if (!mounted || token.isCancelled) return;
      setState(() {
        _isLoading = false;
        _isLoadingMore = false;
        if (!append) _error = e;
      });
    }
  }

  void _applyRecentSearch(String query) {
    _controller.text = query;
    _controller.selection = TextSelection.fromPosition(
      TextPosition(offset: query.length),
    );
    _focusNode.unfocus();
    _submitSearch(query);
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<int>(tokenRevisionProvider, (_, _) {
      if (_activeQuery.isNotEmpty) {
        _performSearch(_activeQuery, page: 1);
      }
    });

    final recentSearches = ref.watch(recentSearchesProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Explore')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
            child: TextField(
              controller: _controller,
              focusNode: _focusNode,
              textInputAction: TextInputAction.search,
              onChanged: (value) {
                setState(() {});
                _onQueryChanged(value);
              },
              onSubmitted: _submitSearch,
              decoration: InputDecoration(
                hintText: _mode == _SearchMode.movies
                    ? 'Search movie titles...'
                    : 'Search actors, directors, or crew...',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _controller.text.isNotEmpty
                    ? IconButton(
                        tooltip: 'Clear search',
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () {
                          _controller.clear();
                          _onQueryChanged('');
                          setState(() {});
                        },
                      )
                    : null,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
            child: SizedBox(
              width: double.infinity,
              child: SegmentedButton<_SearchMode>(
                segments: const [
                  ButtonSegment(
                    value: _SearchMode.movies,
                    icon: Icon(Icons.movie_outlined, size: 18),
                    label: Text('Movies'),
                  ),
                  ButtonSegment(
                    value: _SearchMode.people,
                    icon: Icon(Icons.person_search_outlined, size: 18),
                    label: Text('Actors & People'),
                  ),
                ],
                selected: {_mode},
                onSelectionChanged: (sel) => _onModeChanged(sel.first),
              ),
            ),
          ),
          Expanded(
            child: _activeQuery.isEmpty
                ? _buildIdleContent(recentSearches)
                : _buildSearchResults(),
          ),
        ],
      ),
    );
  }

  Widget _buildIdleContent(List<String> recentSearches) {
    final homeAsync = ref.watch(homeFeedProvider);

    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: () => ref.read(homeFeedProvider.notifier).refresh(),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          if (recentSearches.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 6, 8, 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Recent Searches',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  TextButton(
                    onPressed: () =>
                        ref.read(recentSearchesProvider.notifier).clearAll(),
                    child: const Text(
                      'Clear All',
                      style: TextStyle(color: AppColors.primary),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: recentSearches
                    .map(
                      (query) => InputChip(
                        label: Text(query),
                        avatar: const Icon(Icons.history_rounded, size: 16),
                        onPressed: () => _applyRecentSearch(query),
                        onDeleted: () => ref
                            .read(recentSearchesProvider.notifier)
                            .removeSearch(query),
                      ),
                    )
                    .toList(),
              ),
            ),
            const SizedBox(height: 24),
          ],
          const SectionHeader(
            title: 'Popular Right Now',
            subtitle: 'Discover trending titles on TMDB',
          ),
          const SizedBox(height: 12),
          homeAsync.when(
            loading: () => const MovieGridShimmer(itemCount: 6),
            error: (error, _) => ErrorStateView(
              error: error,
              onRetry: () => ref.read(homeFeedProvider.notifier).refresh(),
            ),
            data: (data) {
              final list = data.popular.isNotEmpty ? data.popular : data.trending;
              if (list.isEmpty) {
                return const EmptyStateView(
                  icon: Icons.search_rounded,
                  title: 'Start Exploring',
                  subtitle:
                      'Type a movie title or actor name above to search across TMDB.',
                );
              }
              return GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: list.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 16,
                  childAspectRatio: 0.45,
                ),
                itemBuilder: (context, index) {
                  final movie = list[index];
                  return MovieCard(
                    movie: movie,
                    width: double.infinity,
                    compact: true,
                    onTap: () => context.push('/movie/${movie.id}'),
                  );
                },
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSearchResults() {
    if (_isLoading) {
      return const MovieListShimmer();
    }
    if (_error != null) {
      return ErrorStateView(
        error: _error!,
        onRetry: () => _performSearch(_activeQuery, page: 1),
      );
    }

    if (_mode == _SearchMode.movies) {
      if (_movieResults.isEmpty) {
        return EmptyStateView(
          icon: Icons.search_off_rounded,
          title: 'No Movies Found',
          subtitle:
              'We could not find any movies matching "$_activeQuery". Try a different keyword.',
        );
      }

      return ListView.separated(
        controller: _scrollController,
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        itemCount: _movieResults.length + (_isLoadingMore ? 1 : 0),
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          if (index == _movieResults.length) {
            return const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Center(
                child: CircularProgressIndicator(color: AppColors.primary),
              ),
            );
          }
          final movie = _movieResults[index];
          return MovieHorizontalCard(
            movie: movie,
            onTap: () => context.push('/movie/${movie.id}'),
          );
        },
      );
    }

    if (_personResults.isEmpty) {
      return EmptyStateView(
        icon: Icons.person_off_outlined,
        title: 'No People Found',
        subtitle:
            'We could not find any actors or filmmakers matching "$_activeQuery".',
      );
    }

    return ListView.separated(
      controller: _scrollController,
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      itemCount: _personResults.length + (_isLoadingMore ? 1 : 0),
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        if (index == _personResults.length) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            ),
          );
        }
        final person = _personResults[index];
        return Card(
          clipBehavior: Clip.antiAlias,
          child: ListTile(
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            onTap: () => context.push('/person/${person.id}'),
            leading: AppNetworkImage(
              imageUrl: person.profileUrl,
              width: 52,
              height: 52,
              borderRadius: BorderRadius.circular(26),
              placeholderIcon: Icons.person_outline_rounded,
            ),
            title: Text(
              person.name,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontSize: 15,
                  ),
            ),
            subtitle: Text(
              [
                if (person.knownForDepartment != null &&
                    person.knownForDepartment!.isNotEmpty)
                  person.knownForDepartment!,
                if (person.knownForTitles.isNotEmpty)
                  person.knownForTitles.take(2).join(', '),
              ].join(' • '),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            trailing: const Icon(Icons.chevron_right_rounded),
          ),
        );
      },
    );
  }
}
