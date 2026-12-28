import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/models/credits_model.dart';
import '../../../data/models/movie_detail_model.dart';
import '../../../data/models/video_model.dart';
import '../../../shared/components/section_header.dart';
import '../../../shared/widgets/app_network_image.dart';
import '../../../shared/widgets/shimmer_widgets.dart';
import '../../../shared/widgets/state_views.dart';
import '../../home/presentation/widgets/movie_carousel_section.dart';
import '../../watchlist/presentation/watchlist_provider.dart';
import 'movie_detail_provider.dart';

class MovieDetailScreen extends ConsumerWidget {
  const MovieDetailScreen({super.key, required this.movieId});

  final int movieId;

  Future<void> _shareMovie(
    BuildContext context,
    MovieDetailModel movie,
  ) async {
    final year = Formatters.releaseYear(movie.releaseDate);
    final rating = Formatters.rating(movie.voteAverage);
    final url = Formatters.tmdbMovieUrl(movie.id);
    final box = context.findRenderObject() as RenderBox?;
    final origin =
        box != null ? box.localToGlobal(Offset.zero) & box.size : null;
    try {
      await SharePlus.instance.share(
        ShareParams(
          text:
              'Check out "${movie.title}" ($year) — TMDB Rating: $rating/10\n$url',
          subject: movie.title,
          sharePositionOrigin: origin,
        ),
      );
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(
          const SnackBar(
            content: Text('Could not open share dialog on this device.'),
          ),
        );
    }
  }

  void _handleBack(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/home');
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bundleAsync = ref.watch(movieDetailBundleProvider(movieId));
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textTheme = Theme.of(context).textTheme;

    return bundleAsync.when(
      loading: () => const Scaffold(body: DetailShimmer()),
      error: (error, _) => Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_rounded),
            onPressed: () => _handleBack(context),
          ),
        ),
        body: ErrorStateView(
          error: error,
          onRetry: () => ref.invalidate(movieDetailBundleProvider(movieId)),
        ),
      ),
      data: (bundle) {
        final movie = bundle.detail;
        final isSaved = ref.watch(
          watchlistProvider.select((list) => list.any((m) => m.id == movie.id)),
        );
        final directors = bundle.credits.directors;

        return Scaffold(
          body: RefreshIndicator(
            color: AppColors.primary,
            onRefresh: () async {
              ref.invalidate(movieDetailBundleProvider(movieId));
              await ref.read(movieDetailBundleProvider(movieId).future);
            },
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                // Collapsing backdrop AppBar
                SliverAppBar(
                  expandedHeight: 290,
                  pinned: true,
                  stretch: true,
                  backgroundColor: isDark
                      ? AppColors.darkBackground
                      : AppColors.lightBackground,
                  leading: Padding(
                    padding: const EdgeInsets.all(8),
                    child: CircleAvatar(
                      backgroundColor: Colors.black.withValues(alpha: 0.55),
                      child: IconButton(
                        icon: const Icon(
                          Icons.arrow_back_rounded,
                          color: Colors.white,
                        ),
                        onPressed: () => _handleBack(context),
                      ),
                    ),
                  ),
                  actions: [
                    Padding(
                      padding: const EdgeInsets.all(8),
                      child: CircleAvatar(
                        backgroundColor: Colors.black.withValues(alpha: 0.55),
                        child: Builder(
                          builder: (btnCtx) => IconButton(
                            tooltip: 'Share movie',
                            icon: const Icon(
                              Icons.share_rounded,
                              color: Colors.white,
                              size: 20,
                            ),
                            onPressed: () => _shareMovie(btnCtx, movie),
                          ),
                        ),
                      ),
                    ),
                  ],
                flexibleSpace: FlexibleSpaceBar(
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      AppNetworkImage(
                        imageUrl: movie.backdropUrl ?? movie.posterUrl,
                        fit: BoxFit.cover,
                      ),
                      DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.black.withValues(alpha: 0.35),
                              Colors.transparent,
                              (isDark
                                      ? AppColors.darkBackground
                                      : AppColors.lightBackground)
                                  .withValues(alpha: 0.92),
                              isDark
                                  ? AppColors.darkBackground
                                  : AppColors.lightBackground,
                            ],
                            stops: const [0.0, 0.4, 0.88, 1.0],
                          ),
                        ),
                      ),
                      // Quick play trailer overlay button on backdrop
                      if (bundle.primaryTrailer != null)
                        Center(
                          child: Material(
                            color: AppColors.primary.withValues(alpha: 0.9),
                            shape: const CircleBorder(),
                            elevation: 6,
                            child: InkWell(
                              customBorder: const CircleBorder(),
                              onTap: () => context.push(
                                '/movie/${movie.id}/trailer?title=${Uri.encodeComponent(movie.title)}',
                              ),
                              child: const Padding(
                                padding: EdgeInsets.all(14),
                                child: Icon(
                                  Icons.play_arrow_rounded,
                                  color: Colors.white,
                                  size: 38,
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),

              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Poster 2:3
                      SizedBox(
                        width: 112,
                        child: AspectRatio(
                          aspectRatio: 2 / 3,
                          child: Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(14),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.4),
                                  blurRadius: 16,
                                  offset: const Offset(0, 6),
                                ),
                              ],
                            ),
                            child: AppNetworkImage(
                              imageUrl: movie.posterUrl,
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      // Core metadata
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              movie.title,
                              style: textTheme.headlineSmall?.copyWith(
                                fontSize: 22,
                                height: 1.2,
                              ),
                            ),
                            if (movie.tagline.isNotEmpty) ...[
                              const SizedBox(height: 6),
                              Text(
                                '"${movie.tagline}"',
                                style: textTheme.bodySmall?.copyWith(
                                  fontStyle: FontStyle.italic,
                                  fontSize: 12.5,
                                ),
                              ),
                            ],
                            const SizedBox(height: 10),
                            Wrap(
                              spacing: 8,
                              runSpacing: 6,
                              children: [
                                _MetaBadge(
                                  icon: Icons.star_rounded,
                                  iconColor: AppColors.secondary,
                                  text:
                                      '${Formatters.rating(movie.voteAverage)} (${movie.voteCount})',
                                ),
                                _MetaBadge(
                                  icon: Icons.schedule_rounded,
                                  text: Formatters.runtime(movie.runtime),
                                ),
                                _MetaBadge(
                                  icon: Icons.calendar_today_rounded,
                                  text: Formatters.releaseDate(
                                    movie.releaseDate,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Action Buttons: Play Trailer, Add to Watchlist, Share Movie
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 20, 16, 6),
                  child: Row(
                    children: [
                      Expanded(
                        flex: 3,
                        child: ElevatedButton.icon(
                          onPressed: () => context.push(
                            '/movie/${movie.id}/trailer?title=${Uri.encodeComponent(movie.title)}',
                          ),
                          icon: const Icon(Icons.play_arrow_rounded, size: 22),
                          label: const Text('Play Trailer'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        flex: 3,
                        child: OutlinedButton.icon(
                          onPressed: () async {
                            final added = await ref
                                .read(watchlistProvider.notifier)
                                .toggleWatchlist(movie.toMovieModel());
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  added
                                      ? 'Added "${movie.title}" to Watchlist'
                                      : 'Removed "${movie.title}" from Watchlist',
                                ),
                              ),
                            );
                          },
                          style: OutlinedButton.styleFrom(
                            side: BorderSide(
                              color: isSaved
                                  ? AppColors.secondary
                                  : (isDark
                                      ? AppColors.darkBorder
                                      : AppColors.lightBorder),
                            ),
                          ),
                          icon: Icon(
                            isSaved
                                ? Icons.bookmark_added_rounded
                                : Icons.bookmark_add_outlined,
                            color: isSaved ? AppColors.secondary : null,
                            size: 20,
                          ),
                          label: Text(
                            isSaved ? 'Watchlisted' : 'Watchlist',
                            style: TextStyle(
                              color: isSaved ? AppColors.secondary : null,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Builder(
                        builder: (btnCtx) => IconButton.outlined(
                          tooltip: 'Share Movie',
                          onPressed: () => _shareMovie(btnCtx, movie),
                          style: IconButton.styleFrom(
                            padding: const EdgeInsets.all(12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          icon: const Icon(Icons.share_rounded, size: 20),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Genre Chips
              if (movie.genres.isNotEmpty)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: movie.genres
                          .map(
                            (g) => ActionChip(
                              label: Text(g.name),
                              onPressed: () => context.push(
                                '/genre/${g.id}?name=${Uri.encodeComponent(g.name)}',
                              ),
                            ),
                          )
                          .toList(),
                    ),
                  ),
                ),

              // Overview
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 22, 16, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SectionHeader(
                        title: 'Overview',
                        padding: EdgeInsets.zero,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        movie.overview.isNotEmpty
                            ? movie.overview
                            : 'No synopsis is available for this movie yet.',
                        style: textTheme.bodyMedium?.copyWith(height: 1.55),
                      ),
                      if (directors.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        Text(
                          'Directed by ${directors.map((d) => d.name).join(', ')}',
                          style: textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: isDark
                                ? AppColors.textPrimaryDark
                                : AppColors.textPrimaryLight,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),

              // Movie Facts (Status, Budget, Revenue)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 22, 16, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SectionHeader(
                        title: 'Details',
                        padding: EdgeInsets.zero,
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color:
                              isDark ? AppColors.darkCard : AppColors.lightCard,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: isDark
                                ? AppColors.darkBorder
                                : AppColors.lightBorder,
                          ),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: _FactTile(
                                label: 'Status',
                                value: movie.status,
                              ),
                            ),
                            Expanded(
                              child: _FactTile(
                                label: 'Budget',
                                value: Formatters.currency(movie.budget),
                              ),
                            ),
                            Expanded(
                              child: _FactTile(
                                label: 'Revenue',
                                value: Formatters.currency(movie.revenue),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Production Companies
              if (movie.productionCompanies.isNotEmpty)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 22, 16, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SectionHeader(
                          title: 'Production Companies',
                          padding: EdgeInsets.zero,
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: movie.productionCompanies.map((studio) {
                            return Chip(
                              avatar: studio.logoUrl != null
                                  ? CircleAvatar(
                                      backgroundColor: Colors.white,
                                      child: Padding(
                                        padding: const EdgeInsets.all(2),
                                        child: AppNetworkImage(
                                          imageUrl: studio.logoUrl,
                                          fit: BoxFit.contain,
                                          placeholderIcon:
                                              Icons.business_outlined,
                                        ),
                                      ),
                                    )
                                  : const Icon(
                                      Icons.movie_creation_outlined,
                                      size: 16,
                                    ),
                              label: Text(studio.name),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),
                ),

              // Trailer preview card
              if (bundle.primaryTrailer != null)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 24, 16, 0),
                    child: _TrailerPreviewCard(
                      trailer: bundle.primaryTrailer!,
                      onTap: () => context.push(
                        '/movie/${movie.id}/trailer?title=${Uri.encodeComponent(movie.title)}',
                      ),
                    ),
                  ),
                ),

              // Cast & Crew Horizontal Carousel
              if (bundle.credits.cast.isNotEmpty)
                SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 26),
                      SectionHeader(
                        title: 'Cast & Crew',
                        actionLabel: 'See All',
                        onAction: () => context.push(
                          '/movie/${movie.id}/cast?title=${Uri.encodeComponent(movie.title)}',
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        height: 188,
                        child: ListView.separated(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          scrollDirection: Axis.horizontal,
                          itemCount: bundle.credits.cast.take(16).length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(width: 12),
                          itemBuilder: (context, index) {
                            final actor = bundle.credits.cast[index];
                            return _CastCard(actor: actor);
                          },
                        ),
                      ),
                    ],
                  ),
                ),

              // Recommended Movies
              if (bundle.recommendations.isNotEmpty)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 24),
                    child: MovieCarouselSection(
                      title: 'Recommended Movies',
                      movies: bundle.recommendations,
                    ),
                  ),
                ),

              // Similar Movies
              if (bundle.similar.isNotEmpty)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 22),
                    child: MovieCarouselSection(
                      title: 'Similar Movies',
                      movies: bundle.similar,
                    ),
                  ),
                ),

              const SliverToBoxAdapter(child: SizedBox(height: 36)),
            ],
          ),
        ),
      );
      },
    );
  }
}

class _MetaBadge extends StatelessWidget {
  const _MetaBadge({
    required this.icon,
    required this.text,
    this.iconColor,
  });

  final IconData icon;
  final String text;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : AppColors.lightCard,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 14,
            color: iconColor ??
                (isDark
                    ? AppColors.textSecondaryDark
                    : AppColors.textSecondaryLight),
          ),
          const SizedBox(width: 4),
          Text(
            text,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: isDark
                  ? AppColors.textPrimaryDark
                  : AppColors.textPrimaryLight,
            ),
          ),
        ],
      ),
    );
  }
}

class _FactTile extends StatelessWidget {
  const _FactTile({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: textTheme.bodySmall?.copyWith(fontSize: 11.5)),
        const SizedBox(height: 4),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: textTheme.titleMedium?.copyWith(
            fontSize: 13.5,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _CastCard extends StatelessWidget {
  const _CastCard({required this.actor});

  final CastMemberModel actor;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return SizedBox(
      width: 96,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => context.push('/person/${actor.id}'),
        child: Column(
          children: [
            AppNetworkImage(
              imageUrl: actor.profileUrl,
              width: 82,
              height: 82,
              borderRadius: BorderRadius.circular(41),
              placeholderIcon: Icons.person_outline_rounded,
            ),
            const SizedBox(height: 8),
            Text(
              actor.name,
              maxLines: 2,
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              style: textTheme.bodySmall?.copyWith(
                color: Theme.of(context).brightness == Brightness.dark
                    ? AppColors.textPrimaryDark
                    : AppColors.textPrimaryLight,
                fontWeight: FontWeight.w600,
                height: 1.2,
              ),
            ),
            if (actor.character.isNotEmpty) ...[
              const SizedBox(height: 2),
              Text(
                actor.character,
                maxLines: 1,
                textAlign: TextAlign.center,
                overflow: TextOverflow.ellipsis,
                style: textTheme.bodySmall?.copyWith(fontSize: 10.5),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _TrailerPreviewCard extends StatelessWidget {
  const _TrailerPreviewCard({required this.trailer, required this.onTap});

  final VideoModel trailer;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AspectRatio(
        aspectRatio: 16 / 9,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Stack(
            fit: StackFit.expand,
            children: [
              AppNetworkImage(
                imageUrl: Formatters.youtubeThumbnailUrl(trailer.key),
                fit: BoxFit.cover,
              ),
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black.withValues(alpha: 0.12),
                      Colors.black.withValues(alpha: 0.78),
                    ],
                  ),
                ),
              ),
              Center(
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.92),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.play_arrow_rounded,
                    color: Colors.white,
                    size: 32,
                  ),
                ),
              ),
              Positioned(
                left: 14,
                right: 14,
                bottom: 12,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      trailer.official ? 'OFFICIAL TRAILER' : 'TRAILER',
                      style: const TextStyle(
                        color: AppColors.secondary,
                        fontSize: 10.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.8,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      trailer.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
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
  }
}
