import 'package:equatable/equatable.dart';

class VideoModel extends Equatable {
  const VideoModel({
    required this.id,
    required this.key,
    required this.name,
    required this.site,
    required this.type,
    this.official = false,
    this.publishedAt,
  });

  final String id;
  final String key;
  final String name;
  final String site;
  final String type;
  final bool official;
  final String? publishedAt;

  bool get isYouTube => site.toLowerCase() == 'youtube' && key.trim().isNotEmpty;
  bool get isTrailer => type.toLowerCase() == 'trailer';

  factory VideoModel.fromJson(Map<String, dynamic> json) {
    return VideoModel(
      id: (json['id'] as String?) ?? '',
      key: (json['key'] as String?)?.trim() ?? '',
      name: (json['name'] as String?)?.trim() ?? 'Video',
      site: (json['site'] as String?)?.trim() ?? '',
      type: (json['type'] as String?)?.trim() ?? '',
      official: (json['official'] as bool?) ?? false,
      publishedAt: json['published_at'] as String?,
    );
  }

  /// Prioritizes YouTube videos with type "Trailer" and official status.
  static List<VideoModel> sortYoutubeVideos(List<VideoModel> videos) {
    final youtube = videos.where((v) => v.isYouTube).toList();
    int score(VideoModel v) {
      var s = 0;
      if (v.isTrailer) s += 10;
      if (v.type.toLowerCase() == 'teaser') s += 5;
      if (v.official) s += 4;
      return s;
    }

    youtube.sort((a, b) => score(b).compareTo(score(a)));
    return youtube;
  }

  static VideoModel? pickBestTrailer(List<VideoModel> videos) {
    final sorted = sortYoutubeVideos(videos);
    return sorted.isEmpty ? null : sorted.first;
  }

  @override
  List<Object?> get props => [id, key, name, site, type, official];
}
