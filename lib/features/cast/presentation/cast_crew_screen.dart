import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/providers/app_providers.dart';
import '../../../data/models/credits_model.dart';
import '../../../shared/widgets/app_network_image.dart';
import '../../../shared/widgets/state_views.dart';

final movieCreditsProvider =
    FutureProvider.family<CreditsModel, int>((ref, movieId) async {
  ref.watch(tokenRevisionProvider);
  return ref.watch(movieRepositoryProvider).getMovieCredits(movieId);
});

class CastCrewScreen extends ConsumerStatefulWidget {
  const CastCrewScreen({
    super.key,
    required this.movieId,
    required this.movieTitle,
  });

  final int movieId;
  final String movieTitle;

  @override
  ConsumerState<CastCrewScreen> createState() => _CastCrewScreenState();
}

class _CastCrewScreenState extends ConsumerState<CastCrewScreen> {
  final TextEditingController _filterController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _filterController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final creditsAsync = ref.watch(movieCreditsProvider(widget.movieId));
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_rounded),
            onPressed: () {
              if (context.canPop()) {
                context.pop();
              } else {
                context.go('/home');
              }
            },
          ),
          title: Text(
            widget.movieTitle.isNotEmpty ? widget.movieTitle : 'Cast & Crew',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          bottom: TabBar(
            indicatorColor: AppColors.primary,
            labelColor: AppColors.primary,
            unselectedLabelColor: isDark
                ? AppColors.textSecondaryDark
                : AppColors.textSecondaryLight,
            tabs: const [
              Tab(text: 'Cast'),
              Tab(text: 'Crew'),
            ],
          ),
        ),
        body: creditsAsync.when(
          loading: () => const Center(
            child: CircularProgressIndicator(color: AppColors.primary),
          ),
          error: (error, _) => ErrorStateView(
            error: error,
            onRetry: () => ref.invalidate(movieCreditsProvider(widget.movieId)),
          ),
          data: (credits) {
            final lower = _query.trim().toLowerCase();
            final filteredCast = lower.isEmpty
                ? credits.cast
                : credits.cast
                    .where(
                      (c) =>
                          c.name.toLowerCase().contains(lower) ||
                          c.character.toLowerCase().contains(lower),
                    )
                    .toList();
            final filteredCrew = lower.isEmpty
                ? credits.crew
                : credits.crew
                    .where(
                      (c) =>
                          c.name.toLowerCase().contains(lower) ||
                          c.job.toLowerCase().contains(lower) ||
                          c.department.toLowerCase().contains(lower),
                    )
                    .toList();

            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
                  child: TextField(
                    controller: _filterController,
                    onChanged: (v) => setState(() => _query = v),
                    decoration: InputDecoration(
                      hintText: 'Filter by name, character, or role...',
                      prefixIcon: const Icon(Icons.search_rounded),
                      isDense: true,
                      suffixIcon: _query.isNotEmpty
                          ? IconButton(
                              tooltip: 'Clear filter',
                              icon: const Icon(Icons.close_rounded),
                              onPressed: () {
                                _filterController.clear();
                                setState(() => _query = '');
                              },
                            )
                          : null,
                    ),
                  ),
                ),
                Expanded(
                  child: TabBarView(
                    children: [
                      _buildCastList(context, filteredCast),
                      _buildCrewList(context, filteredCrew),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildCastList(BuildContext context, List<CastMemberModel> cast) {
    if (cast.isEmpty) {
      return EmptyStateView(
        icon: Icons.people_outline_rounded,
        title: _query.isEmpty ? 'No Cast Information' : 'No Matching Cast',
        subtitle: _query.isEmpty
            ? 'TMDB has no cast credits listed for this movie.'
            : 'No cast members match "$_query".',
      );
    }

    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: () async {
        ref.invalidate(movieCreditsProvider(widget.movieId));
        await ref.read(movieCreditsProvider(widget.movieId).future);
      },
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        itemCount: cast.length,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          final member = cast[index];
          return Card(
            clipBehavior: Clip.antiAlias,
            child: ListTile(
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              onTap: () => context.push('/person/${member.id}'),
              leading: AppNetworkImage(
                imageUrl: member.profileUrl,
                width: 50,
                height: 50,
                borderRadius: BorderRadius.circular(25),
                placeholderIcon: Icons.person_outline_rounded,
              ),
              title: Text(
                member.name,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontSize: 15,
                    ),
              ),
              subtitle: Text(
                member.character.isNotEmpty
                    ? 'as ${member.character}'
                    : 'Cast Member',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              trailing: const Icon(Icons.chevron_right_rounded),
            ),
          );
        },
      ),
    );
  }

  Widget _buildCrewList(BuildContext context, List<CrewMemberModel> crew) {
    if (crew.isEmpty) {
      return EmptyStateView(
        icon: Icons.work_outline_rounded,
        title: _query.isEmpty ? 'No Crew Information' : 'No Matching Crew',
        subtitle: _query.isEmpty
            ? 'TMDB has no crew credits listed for this movie.'
            : 'No crew members match "$_query".',
      );
    }

    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: () async {
        ref.invalidate(movieCreditsProvider(widget.movieId));
        await ref.read(movieCreditsProvider(widget.movieId).future);
      },
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        itemCount: crew.length,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          final member = crew[index];
          return Card(
            clipBehavior: Clip.antiAlias,
            child: ListTile(
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              onTap: () => context.push('/person/${member.id}'),
              leading: AppNetworkImage(
                imageUrl: member.profileUrl,
                width: 50,
                height: 50,
                borderRadius: BorderRadius.circular(25),
                placeholderIcon: Icons.person_outline_rounded,
              ),
              title: Text(
                member.name,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontSize: 15,
                    ),
              ),
              subtitle: Text(
                [member.job, member.department]
                    .where((s) => s.isNotEmpty)
                    .join(' • '),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              trailing: const Icon(Icons.chevron_right_rounded),
            ),
          );
        },
      ),
    );
  }
}
