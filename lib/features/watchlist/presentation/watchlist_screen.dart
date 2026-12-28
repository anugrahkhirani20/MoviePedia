import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_colors.dart';
import '../../../data/models/movie_model.dart';
import '../../../shared/widgets/movie_card.dart';
import '../../../shared/widgets/state_views.dart';
import 'watchlist_provider.dart';

enum _WatchlistSort {
  recent('Recently Added'),
  rating('Highest Rated'),
  title('Title (A–Z)');

  const _WatchlistSort(this.label);
  final String label;
}

class WatchlistScreen extends ConsumerStatefulWidget {
  const WatchlistScreen({super.key});

  @override
  ConsumerState<WatchlistScreen> createState() => _WatchlistScreenState();
}

class _WatchlistScreenState extends ConsumerState<WatchlistScreen> {
  _WatchlistSort _sort = _WatchlistSort.recent;

  List<MovieModel> _sorted(List<MovieModel> movies) {
    final list = List<MovieModel>.from(movies);
    switch (_sort) {
      case _WatchlistSort.recent:
        return list;
      case _WatchlistSort.rating:
        list.sort((a, b) => b.voteAverage.compareTo(a.voteAverage));
        return list;
      case _WatchlistSort.title:
        list.sort(
          (a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()),
        );
        return list;
    }
  }

  void _removeMovie(BuildContext context, MovieModel movie) {
    ref.read(watchlistProvider.notifier).removeFromWatchlist(movie.id);
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text('Removed "${movie.title}" from Watchlist'),
          action: SnackBarAction(
            label: 'Undo',
            textColor: AppColors.secondary,
            onPressed: () {
              ref.read(watchlistProvider.notifier).addToWatchlist(movie);
            },
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final watchlist = _sorted(ref.watch(watchlistProvider));

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const Text('Watchlist'),
            if (watchlist.isNotEmpty) ...[
              const SizedBox(width: 10),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  '${watchlist.length}',
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ],
        ),
        actions: [
          if (watchlist.isNotEmpty) ...[
            PopupMenuButton<_WatchlistSort>(
              tooltip: 'Sort watchlist',
              icon: const Icon(Icons.sort_rounded),
              initialValue: _sort,
              onSelected: (value) => setState(() => _sort = value),
              itemBuilder: (_) => _WatchlistSort.values
                  .map(
                    (option) => PopupMenuItem(
                      value: option,
                      child: Row(
                        children: [
                          Icon(
                            option == _sort
                                ? Icons.check_rounded
                                : Icons.circle_outlined,
                            size: 16,
                            color: option == _sort ? AppColors.primary : null,
                          ),
                          const SizedBox(width: 8),
                          Text(option.label),
                        ],
                      ),
                    ),
                  )
                  .toList(),
            ),
            TextButton(
              onPressed: () async {
                final confirmed = await showDialog<bool>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text('Clear Watchlist?'),
                    content: const Text(
                      'This will remove all saved movies from your watchlist on this device.',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(ctx, false),
                        child: const Text('Cancel'),
                      ),
                      ElevatedButton(
                        onPressed: () => Navigator.pop(ctx, true),
                        child: const Text('Clear All'),
                      ),
                    ],
                  ),
                );
                if (confirmed == true) {
                  await ref.read(watchlistProvider.notifier).clearWatchlist();
                }
              },
              child: const Text(
                'Clear',
                style: TextStyle(color: AppColors.primary),
              ),
            ),
          ],
        ],
      ),
      body: watchlist.isEmpty
          ? EmptyStateView(
              icon: Icons.bookmark_border_rounded,
              title: 'Your Watchlist is Empty',
              subtitle:
                  'Tap the heart icon on any movie to save it here for later. Your list stays saved even when you close the app.',
              actionLabel: 'Explore Movies',
              onAction: () => context.go('/explore'),
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              itemCount: watchlist.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final movie = watchlist[index];
                return Dismissible(
                  key: ValueKey('watchlist_${movie.id}'),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 24),
                    decoration: BoxDecoration(
                      color: AppColors.error.withValues(alpha: 0.9),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.delete_outline_rounded, color: Colors.white),
                        SizedBox(width: 6),
                        Text(
                          'Remove',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  onDismissed: (_) => _removeMovie(context, movie),
                  child: MovieHorizontalCard(
                    movie: movie,
                    onTap: () => context.push('/movie/${movie.id}'),
                    trailing: IconButton(
                      tooltip: 'Remove from Watchlist',
                      onPressed: () => _removeMovie(context, movie),
                      icon: const Icon(
                        Icons.bookmark_remove_rounded,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
