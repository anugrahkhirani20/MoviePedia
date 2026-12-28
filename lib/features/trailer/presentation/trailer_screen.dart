import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/models/video_model.dart';
import '../../../shared/widgets/app_network_image.dart';
import '../../../shared/widgets/state_views.dart';

final movieVideosProvider =
    FutureProvider.family<List<VideoModel>, int>((ref, movieId) async {
  ref.watch(tokenRevisionProvider);
  return ref.watch(movieRepositoryProvider).getMovieVideos(movieId);
});

class TrailerScreen extends ConsumerStatefulWidget {
  const TrailerScreen({
    super.key,
    required this.movieId,
    required this.movieTitle,
  });

  final int movieId;
  final String movieTitle;

  @override
  ConsumerState<TrailerScreen> createState() => _TrailerScreenState();
}

class _TrailerScreenState extends ConsumerState<TrailerScreen> {
  YoutubePlayerController? _playerController;
  StreamSubscription<YoutubePlayerValue>? _playerSub;
  String? _activeVideoKey;
  bool _hasPlayerError = false;

  @override
  void initState() {
    super.initState();
    // Initialize controller outside build when cached data is already available.
    final initial = ref.read(movieVideosProvider(widget.movieId)).value;
    if (initial != null && initial.isNotEmpty) {
      _activateVideo(initial.first, shouldSetState: false);
    }
  }

  @override
  void dispose() {
    _playerSub?.cancel();
    _playerController?.close();
    super.dispose();
  }

  void _activateVideo(VideoModel video, {bool shouldSetState = true}) {
    if (_activeVideoKey == video.key && _playerController != null) return;
    _activeVideoKey = video.key;
    _hasPlayerError = false;

    if (_playerController == null) {
      final controller = YoutubePlayerController.fromVideoId(
        videoId: video.key,
        autoPlay: false,
        params: const YoutubePlayerParams(
          showFullscreenButton: true,
          mute: false,
        ),
      );
      _playerSub = controller.listen((value) {
        if (!mounted) return;
        final errored = value.error != YoutubeError.none;
        if (errored != _hasPlayerError) {
          setState(() => _hasPlayerError = errored);
        }
      });
      _playerController = controller;
      if (shouldSetState && mounted) setState(() {});
    } else {
      _playerController!.loadVideoById(videoId: video.key);
      if (shouldSetState && mounted) setState(() {});
    }
  }

  Future<void> _openExternally(VideoModel video) async {
    try {
      final uri = Uri.parse(Formatters.youtubeWatchUrl(video.key));
      final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!ok && mounted) {
        ScaffoldMessenger.of(context)
          ..clearSnackBars()
          ..showSnackBar(
            const SnackBar(
              content: Text('Could not open YouTube link on this device.'),
            ),
          );
      }
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(
          const SnackBar(
            content: Text('Could not open YouTube link on this device.'),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<AsyncValue<List<VideoModel>>>(
      movieVideosProvider(widget.movieId),
      (_, next) {
        final videos = next.value;
        if (videos != null && videos.isNotEmpty && _activeVideoKey == null) {
          _activateVideo(videos.first);
        }
      },
    );

    final videosAsync = ref.watch(movieVideosProvider(widget.movieId));
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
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
          widget.movieTitle.isNotEmpty ? widget.movieTitle : 'Trailers',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
      body: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: () async {
          ref.invalidate(movieVideosProvider(widget.movieId));
          await ref.read(movieVideosProvider(widget.movieId).future);
        },
        child: videosAsync.when(
          loading: () => const Center(
            child: CircularProgressIndicator(color: AppColors.primary),
          ),
          error: (error, _) => ListView(
            children: [
              ErrorStateView(
                error: error,
                onRetry: () =>
                    ref.invalidate(movieVideosProvider(widget.movieId)),
              ),
            ],
          ),
          data: (videos) {
            if (videos.isEmpty) {
              return ListView(
                children: const [
                  EmptyStateView(
                    icon: Icons.videocam_off_outlined,
                    title: 'Trailer Not Available',
                    subtitle:
                        'TMDB does not currently have any YouTube trailers or video clips available for this movie.',
                  ),
                ],
              );
            }

            final selected = _activeVideoKey == null
                ? videos.first
                : videos.firstWhere(
                    (v) => v.key == _activeVideoKey,
                    orElse: () => videos.first,
                  );

            return ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.only(bottom: 28),
              children: [
                if (_playerController != null && !_hasPlayerError)
                  AspectRatio(
                    aspectRatio: 16 / 9,
                    child: YoutubePlayer(
                      controller: _playerController!,
                      aspectRatio: 16 / 9,
                      enableFullScreenOnVerticalDrag: false,
                    ),
                  )
                else
                  _PlayerFallbackBanner(
                    video: selected,
                    isError: _hasPlayerError,
                    onOpenExternal: () => _openExternally(selected),
                  ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.primary.withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              selected.type.toUpperCase(),
                              style: const TextStyle(
                                color: AppColors.primary,
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          if (selected.official)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color:
                                    AppColors.secondary.withValues(alpha: 0.16),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Text(
                                'OFFICIAL',
                                style: TextStyle(
                                  color: AppColors.secondary,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(selected.name, style: textTheme.titleLarge),
                      const SizedBox(height: 14),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: () => _openExternally(selected),
                          icon: const Icon(Icons.open_in_new_rounded, size: 18),
                          label: const Text('Open in YouTube App / Browser'),
                        ),
                      ),
                    ],
                  ),
                ),
                if (videos.length > 1) ...[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 18, 16, 10),
                    child: Text(
                      'More Videos (${videos.length})',
                      style: textTheme.titleMedium,
                    ),
                  ),
                  ...videos.map((video) {
                    final isSelected = video.key == selected.key;
                    return Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                      child: Card(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                          side: BorderSide(
                            color: isSelected
                                ? AppColors.primary
                                : (isDark
                                    ? AppColors.darkBorder
                                    : AppColors.lightBorder),
                            width: isSelected ? 1.5 : 1,
                          ),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: () => _activateVideo(video),
                          child: Padding(
                            padding: const EdgeInsets.all(10),
                            child: Row(
                              children: [
                                SizedBox(
                                  width: 116,
                                  child: AspectRatio(
                                    aspectRatio: 16 / 9,
                                    child: Stack(
                                      fit: StackFit.expand,
                                      children: [
                                        AppNetworkImage(
                                          imageUrl:
                                              Formatters.youtubeThumbnailUrl(
                                            video.key,
                                          ),
                                          borderRadius:
                                              BorderRadius.circular(8),
                                          placeholderIcon:
                                              Icons.play_circle_outline_rounded,
                                        ),
                                        Center(
                                          child: Container(
                                            padding: const EdgeInsets.all(6),
                                            decoration: BoxDecoration(
                                              color: Colors.black
                                                  .withValues(alpha: 0.65),
                                              shape: BoxShape.circle,
                                            ),
                                            child: Icon(
                                              isSelected
                                                  ? Icons.graphic_eq_rounded
                                                  : Icons.play_arrow_rounded,
                                              color: isSelected
                                                  ? AppColors.primary
                                                  : Colors.white,
                                              size: 20,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        video.name,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: textTheme.bodyMedium?.copyWith(
                                          color: isDark
                                              ? AppColors.textPrimaryDark
                                              : AppColors.textPrimaryLight,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        '${video.type}${video.official ? ' • Official' : ''}',
                                        style: textTheme.bodySmall,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}

class _PlayerFallbackBanner extends StatelessWidget {
  const _PlayerFallbackBanner({
    required this.video,
    required this.isError,
    required this.onOpenExternal,
  });

  final VideoModel video;
  final bool isError;
  final VoidCallback onOpenExternal;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 16 / 9,
      child: Stack(
        fit: StackFit.expand,
        children: [
          AppNetworkImage(
            imageUrl: Formatters.youtubeThumbnailUrl(video.key),
            fit: BoxFit.cover,
            placeholderIcon: Icons.play_circle_outline_rounded,
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.68),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  isError
                      ? Icons.ondemand_video_rounded
                      : Icons.play_circle_fill_rounded,
                  color: AppColors.primary,
                  size: 46,
                ),
                const SizedBox(height: 10),
                Text(
                  isError
                      ? 'Embedded playback is restricted for this video.'
                      : 'Loading trailer player…',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
                if (isError) ...[
                  const SizedBox(height: 12),
                  ElevatedButton.icon(
                    onPressed: onOpenExternal,
                    icon: const Icon(Icons.open_in_new_rounded, size: 18),
                    label: const Text('Watch on YouTube'),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
