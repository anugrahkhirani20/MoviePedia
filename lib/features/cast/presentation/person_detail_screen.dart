import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/models/person_model.dart';
import '../../../shared/components/section_header.dart';
import '../../../shared/widgets/app_network_image.dart';
import '../../../shared/widgets/movie_card.dart';
import '../../../shared/widgets/state_views.dart';

class PersonBundle extends Equatable {
  const PersonBundle({
    required this.detail,
    required this.credits,
  });

  final PersonDetailModel detail;
  final PersonMovieCreditsModel credits;

  @override
  List<Object?> get props => [detail, credits];
}

final personBundleProvider =
    FutureProvider.family<PersonBundle, int>((ref, personId) async {
  ref.watch(tokenRevisionProvider);
  final repo = ref.watch(movieRepositoryProvider);
  final results = await Future.wait<dynamic>([
    repo.getPersonDetail(personId),
    repo.getPersonMovieCredits(personId),
  ]);
  return PersonBundle(
    detail: results[0] as PersonDetailModel,
    credits: results[1] as PersonMovieCreditsModel,
  );
});

class PersonDetailScreen extends ConsumerWidget {
  const PersonDetailScreen({super.key, required this.personId});

  final int personId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final personAsync = ref.watch(personBundleProvider(personId));
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Person Profile')),
      body: personAsync.when(
        loading: () => const Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
        error: (error, _) => ErrorStateView(
          error: error,
          onRetry: () => ref.invalidate(personBundleProvider(personId)),
        ),
        data: (bundle) {
          final person = bundle.detail;
          final actingCredits = bundle.credits.cast.take(20).toList();
          final crewCredits = bundle.credits.crew.take(15).toList();

          return RefreshIndicator(
            color: AppColors.primary,
            onRefresh: () async {
              ref.invalidate(personBundleProvider(personId));
              await ref.read(personBundleProvider(personId).future);
            },
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.only(bottom: 32),
              children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 120,
                      child: AspectRatio(
                        aspectRatio: 2 / 3,
                        child: AppNetworkImage(
                          imageUrl: person.profileUrl,
                          borderRadius: BorderRadius.circular(16),
                          placeholderIcon: Icons.person_outline_rounded,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(person.name, style: textTheme.headlineSmall),
                          if (person.knownForDepartment != null &&
                              person.knownForDepartment!.isNotEmpty) ...[
                            const SizedBox(height: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color:
                                    AppColors.primary.withValues(alpha: 0.16),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                person.knownForDepartment!,
                                style: const TextStyle(
                                  color: AppColors.primary,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                          const SizedBox(height: 12),
                          if (person.birthday != null &&
                              person.birthday!.isNotEmpty)
                            _InfoLine(
                              icon: Icons.cake_outlined,
                              text: Formatters.releaseDate(person.birthday),
                            ),
                          if (person.placeOfBirth != null &&
                              person.placeOfBirth!.isNotEmpty) ...[
                            const SizedBox(height: 6),
                            _InfoLine(
                              icon: Icons.location_on_outlined,
                              text: person.placeOfBirth!,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              if (person.biography.isNotEmpty) ...[
                const SectionHeader(title: 'Biography'),
                const SizedBox(height: 8),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Text(
                    person.biography,
                    style: textTheme.bodyMedium?.copyWith(height: 1.55),
                  ),
                ),
                const SizedBox(height: 24),
              ],
              if (actingCredits.isNotEmpty) ...[
                SectionHeader(
                  title: 'Known For (Acting)',
                  subtitle: '${bundle.credits.cast.length} movie credits',
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 296,
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    scrollDirection: Axis.horizontal,
                    itemCount: actingCredits.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 12),
                    itemBuilder: (context, index) {
                      final credit = actingCredits[index];
                      return MovieCard(
                        movie: credit.movie,
                        onTap: () => context.push('/movie/${credit.movie.id}'),
                      );
                    },
                  ),
                ),
              ],
              if (crewCredits.isNotEmpty) ...[
                const SizedBox(height: 22),
                SectionHeader(
                  title: 'Crew Credits',
                  subtitle: '${bundle.credits.crew.length} movie credits',
                ),
                const SizedBox(height: 10),
                ...crewCredits.take(8).map(
                      (credit) => Padding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                        child: Card(
                          child: ListTile(
                            onTap: () =>
                                context.push('/movie/${credit.movie.id}'),
                            title: Text(
                              credit.movie.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            subtitle: Text(
                              '${credit.job.isNotEmpty ? credit.job : 'Crew'} • ${Formatters.releaseYear(credit.movie.releaseDate)}',
                            ),
                            trailing: const Icon(Icons.chevron_right_rounded),
                          ),
                        ),
                      ),
                    ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}

class _InfoLine extends StatelessWidget {
  const _InfoLine({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          size: 16,
          color: isDark
              ? AppColors.textSecondaryDark
              : AppColors.textSecondaryLight,
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            text,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(height: 1.35),
          ),
        ),
      ],
    );
  }
}
