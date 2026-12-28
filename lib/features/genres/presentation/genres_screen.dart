import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_colors.dart';
import '../../../shared/widgets/state_views.dart';
import 'genres_provider.dart';

class GenresScreen extends ConsumerWidget {
  const GenresScreen({super.key});

  static const List<List<Color>> _cardGradients = [
    [Color(0xFFE50914), Color(0xFF8B0000)],
    [Color(0xFF1E3A8A), Color(0xFF3B82F6)],
    [Color(0xFF065F46), Color(0xFF10B981)],
    [Color(0xFF7C2D12), Color(0xFFF59E0B)],
    [Color(0xFF581C87), Color(0xFFA855F7)],
    [Color(0xFF0F766E), Color(0xFF14B8A6)],
    [Color(0xFF9D174D), Color(0xFFEC4899)],
    [Color(0xFF334155), Color(0xFF64748B)],
  ];

  static IconData _iconForGenre(String name) {
    final lower = name.toLowerCase();
    if (lower.contains('action')) return Icons.local_fire_department_rounded;
    if (lower.contains('adventure')) return Icons.explore_rounded;
    if (lower.contains('animation')) return Icons.animation_rounded;
    if (lower.contains('comedy')) return Icons.sentiment_very_satisfied_rounded;
    if (lower.contains('crime')) return Icons.gavel_rounded;
    if (lower.contains('documentary')) return Icons.videocam_rounded;
    if (lower.contains('drama')) return Icons.theater_comedy_rounded;
    if (lower.contains('family')) return Icons.family_restroom_rounded;
    if (lower.contains('fantasy')) return Icons.auto_awesome_rounded;
    if (lower.contains('history')) return Icons.account_balance_rounded;
    if (lower.contains('horror')) return Icons.nights_stay_rounded;
    if (lower.contains('music')) return Icons.music_note_rounded;
    if (lower.contains('mystery')) return Icons.psychology_alt_rounded;
    if (lower.contains('romance')) return Icons.favorite_rounded;
    if (lower.contains('science') || lower.contains('sci-fi')) {
      return Icons.rocket_launch_rounded;
    }
    if (lower.contains('thriller')) return Icons.flash_on_rounded;
    if (lower.contains('war')) return Icons.shield_rounded;
    if (lower.contains('western')) return Icons.landscape_rounded;
    return Icons.movie_filter_rounded;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final genresAsync = ref.watch(genresProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Genres')),
      body: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: () async {
          ref.invalidate(genresProvider);
          await ref.read(genresProvider.future);
        },
        child: genresAsync.when(
          loading: () => const Center(
            child: CircularProgressIndicator(color: AppColors.primary),
          ),
          error: (error, _) => ListView(
            children: [
              ErrorStateView(
                error: error,
                onRetry: () => ref.invalidate(genresProvider),
              ),
            ],
          ),
          data: (genres) {
            if (genres.isEmpty) {
              return ListView(
                children: [
                  EmptyStateView(
                    icon: Icons.category_outlined,
                    title: 'No Genres Available',
                    subtitle: 'Could not retrieve movie genres from TMDB.',
                    actionLabel: 'Retry',
                    onAction: () => ref.invalidate(genresProvider),
                  ),
                ],
              );
            }

            return GridView.builder(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
              itemCount: genres.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.42,
              ),
              itemBuilder: (context, index) {
                final genre = genres[index];
                final colors = _cardGradients[index % _cardGradients.length];
                return Material(
                  color: Colors.transparent,
                  borderRadius: BorderRadius.circular(18),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () => context.push(
                      '/genre/${genre.id}?name=${Uri.encodeComponent(genre.name)}',
                    ),
                    child: Ink(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: colors,
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                      ),
                      child: Stack(
                        children: [
                          Positioned(
                            right: -12,
                            bottom: -14,
                            child: Icon(
                              _iconForGenre(genre.name),
                              size: 86,
                              color: Colors.white.withValues(alpha: 0.18),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Icon(
                                  _iconForGenre(genre.name),
                                  color: Colors.white,
                                  size: 26,
                                ),
                                Text(
                                  genre.name,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 17,
                                    fontWeight: FontWeight.w800,
                                    height: 1.15,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
