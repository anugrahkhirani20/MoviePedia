import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../data/models/movie_model.dart';
import '../../../../shared/components/section_header.dart';
import '../../../../shared/widgets/movie_card.dart';

class MovieCarouselSection extends StatelessWidget {
  const MovieCarouselSection({
    super.key,
    required this.title,
    required this.movies,
    this.onSeeAll,
    this.subtitle,
  });

  final String title;
  final String? subtitle;
  final List<MovieModel> movies;
  final VoidCallback? onSeeAll;

  @override
  Widget build(BuildContext context) {
    if (movies.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: title,
          subtitle: subtitle,
          actionLabel: onSeeAll != null ? 'See All' : null,
          onAction: onSeeAll,
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 296,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            scrollDirection: Axis.horizontal,
            itemCount: movies.length,
            separatorBuilder: (_, _) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              final movie = movies[index];
              return MovieCard(
                movie: movie,
                onTap: () => context.push('/movie/${movie.id}'),
              );
            },
          ),
        ),
      ],
    );
  }
}
