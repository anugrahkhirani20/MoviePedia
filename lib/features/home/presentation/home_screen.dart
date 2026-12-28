import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/components/moviepedia_logo.dart';
import '../../../shared/components/section_header.dart';
import '../../../shared/widgets/shimmer_widgets.dart';
import '../../../shared/widgets/state_views.dart';
import 'home_provider.dart';
import 'widgets/featured_hero_card.dart';
import 'widgets/movie_carousel_section.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final homeAsync = ref.watch(homeFeedProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.primary,
          backgroundColor: isDark ? AppColors.darkCard : Colors.white,
          onRefresh: () => ref.read(homeFeedProvider.notifier).refresh(),
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              // Greeting & brand header
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            Formatters.greeting(),
                            style: textTheme.bodySmall?.copyWith(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 2),
                          const MoviePediaLogo(size: 30, wordmarkSize: 21),
                        ],
                      ),
                      IconButton(
                        tooltip: 'Search movies',
                        style: IconButton.styleFrom(
                          backgroundColor: isDark
                              ? AppColors.darkCard
                              : AppColors.lightCard,
                        ),
                        onPressed: () => context.go('/explore?focus=1'),
                        icon: const Icon(Icons.search_rounded),
                      ),
                    ],
                  ),
                ),
              ),

              // Search bar shortcut
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: () => context.go('/explore?focus=1'),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 13,
                      ),
                      decoration: BoxDecoration(
                        color:
                            isDark ? AppColors.darkCard : AppColors.lightCard,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: isDark
                              ? AppColors.darkBorder
                              : AppColors.lightBorder,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.search_rounded,
                            color: isDark
                                ? AppColors.textSecondaryDark
                                : AppColors.textSecondaryLight,
                            size: 21,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Search movies, titles, or discoveries...',
                              style: textTheme.bodyMedium?.copyWith(
                                fontSize: 13.5,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.primary.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Text(
                              'TMDB',
                              style: TextStyle(
                                color: AppColors.primary,
                                fontSize: 10.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              // Main feed content
              ...homeAsync.when(
                loading: () => const [
                  SliverToBoxAdapter(child: HomeShimmer()),
                ],
                error: (error, _) => [
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: ErrorStateView(
                      error: error,
                      onRetry: () =>
                          ref.read(homeFeedProvider.notifier).refresh(),
                    ),
                  ),
                ],
                data: (data) {
                  if (data.isCompletelyEmpty) {
                    return [
                      SliverFillRemaining(
                        hasScrollBody: false,
                        child: EmptyStateView(
                          icon: Icons.movie_creation_outlined,
                          title: 'No Movies Found',
                          subtitle:
                              'TMDB returned an empty list. Pull down to refresh or try again later.',
                          actionLabel: 'Refresh',
                          onAction: () =>
                              ref.read(homeFeedProvider.notifier).refresh(),
                        ),
                      ),
                    ];
                  }

                  return [
                    if (data.featuredMovie != null)
                      SliverToBoxAdapter(
                        child: FeaturedHeroCard(movie: data.featuredMovie!),
                      ),

                    // Genre chips row
                    if (data.genres.isNotEmpty)
                      SliverToBoxAdapter(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 24),
                            SectionHeader(
                              title: 'Browse Genres',
                              actionLabel: 'All',
                              onAction: () => context.go('/genres'),
                            ),
                            const SizedBox(height: 12),
                            SizedBox(
                              height: 46,
                              child: ListView.separated(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 16),
                                scrollDirection: Axis.horizontal,
                                itemCount: data.genres.length,
                                separatorBuilder: (_, _) =>
                                    const SizedBox(width: 8),
                                itemBuilder: (context, index) {
                                  final genre = data.genres[index];
                                  return ActionChip(
                                    label: Text(genre.name),
                                    onPressed: () => context.push(
                                      '/genre/${genre.id}?name=${Uri.encodeComponent(genre.name)}',
                                    ),
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                      ),

                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.only(top: 26),
                        child: MovieCarouselSection(
                          title: 'Trending Movies',
                          subtitle: 'Most popular today on TMDB',
                          movies: data.trending,
                          onSeeAll: () => context.push('/category/trending'),
                        ),
                      ),
                    ),
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.only(top: 22),
                        child: MovieCarouselSection(
                          title: 'Popular Movies',
                          movies: data.popular,
                          onSeeAll: () => context.push('/category/popular'),
                        ),
                      ),
                    ),
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.only(top: 22),
                        child: MovieCarouselSection(
                          title: 'Now Playing',
                          subtitle: 'Currently in theaters',
                          movies: data.nowPlaying,
                          onSeeAll: () => context.push('/category/nowPlaying'),
                        ),
                      ),
                    ),
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.only(top: 22),
                        child: MovieCarouselSection(
                          title: 'Upcoming Movies',
                          movies: data.upcoming,
                          onSeeAll: () => context.push('/category/upcoming'),
                        ),
                      ),
                    ),
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.only(top: 22, bottom: 28),
                        child: MovieCarouselSection(
                          title: 'Top Rated Movies',
                          subtitle: 'All-time fan favorites',
                          movies: data.topRated,
                          onSeeAll: () => context.push('/category/topRated'),
                        ),
                      ),
                    ),
                  ];
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
