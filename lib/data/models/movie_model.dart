import 'package:equatable/equatable.dart';

import '../../core/config/api_config.dart';

class GenreModel extends Equatable {
  const GenreModel({
    required this.id,
    required this.name,
  });

  final int id;
  final String name;

  factory GenreModel.fromJson(Map<String, dynamic> json) {
    return GenreModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: (json['name'] as String?)?.trim() ?? 'Unknown',
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
      };

  @override
  List<Object?> get props => [id, name];
}

class MovieModel extends Equatable {
  const MovieModel({
    required this.id,
    required this.title,
    required this.overview,
    this.posterPath,
    this.backdropPath,
    this.releaseDate,
    this.voteAverage = 0.0,
    this.voteCount = 0,
    this.popularity = 0.0,
    this.genreIds = const [],
    this.originalLanguage,
  });

  final int id;
  final String title;
  final String overview;
  final String? posterPath;
  final String? backdropPath;
  final String? releaseDate;
  final double voteAverage;
  final int voteCount;
  final double popularity;
  final List<int> genreIds;
  final String? originalLanguage;

  String? get posterUrl => ApiConfig.buildPosterUrl(posterPath);
  String? get backdropUrl => ApiConfig.buildBackdropUrl(backdropPath);

  factory MovieModel.fromJson(Map<String, dynamic> json) {
    final rawGenres = json['genre_ids'];
    final genreList = rawGenres is List
        ? rawGenres.map((e) => (e as num?)?.toInt()).whereType<int>().toList()
        : <int>[];

    return MovieModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      title: ((json['title'] as String?) ??
              (json['original_title'] as String?) ??
              'Untitled')
          .trim(),
      overview: (json['overview'] as String?)?.trim() ?? '',
      posterPath: json['poster_path'] as String?,
      backdropPath: json['backdrop_path'] as String?,
      releaseDate: json['release_date'] as String?,
      voteAverage: (json['vote_average'] as num?)?.toDouble() ?? 0.0,
      voteCount: (json['vote_count'] as num?)?.toInt() ?? 0,
      popularity: (json['popularity'] as num?)?.toDouble() ?? 0.0,
      genreIds: genreList,
      originalLanguage: json['original_language'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'overview': overview,
        'poster_path': posterPath,
        'backdrop_path': backdropPath,
        'release_date': releaseDate,
        'vote_average': voteAverage,
        'vote_count': voteCount,
        'popularity': popularity,
        'genre_ids': genreIds,
        'original_language': originalLanguage,
      };

  @override
  List<Object?> get props => [
        id,
        title,
        posterPath,
        backdropPath,
        releaseDate,
        voteAverage,
        voteCount,
      ];
}
