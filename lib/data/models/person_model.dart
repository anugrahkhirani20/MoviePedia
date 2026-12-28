import 'package:equatable/equatable.dart';

import '../../core/config/api_config.dart';
import 'movie_model.dart';

/// Lightweight person model returned by `/search/person`.
class PersonSummaryModel extends Equatable {
  const PersonSummaryModel({
    required this.id,
    required this.name,
    this.profilePath,
    this.knownForDepartment,
    this.popularity = 0.0,
    this.knownForTitles = const [],
  });

  final int id;
  final String name;
  final String? profilePath;
  final String? knownForDepartment;
  final double popularity;
  final List<String> knownForTitles;

  String? get profileUrl => ApiConfig.buildProfileUrl(profilePath);

  factory PersonSummaryModel.fromJson(Map<String, dynamic> json) {
    final rawKnownFor = json['known_for'];
    final titles = rawKnownFor is List
        ? rawKnownFor
            .whereType<Map<String, dynamic>>()
            .map(
              (item) =>
                  ((item['title'] as String?) ?? (item['name'] as String?) ?? '')
                      .trim(),
            )
            .where((t) => t.isNotEmpty)
            .toList()
        : <String>[];

    return PersonSummaryModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: (json['name'] as String?)?.trim() ?? 'Unknown Person',
      profilePath: json['profile_path'] as String?,
      knownForDepartment: json['known_for_department'] as String?,
      popularity: (json['popularity'] as num?)?.toDouble() ?? 0.0,
      knownForTitles: titles,
    );
  }

  @override
  List<Object?> get props => [id, name, profilePath, knownForDepartment];
}

class PersonDetailModel extends Equatable {
  const PersonDetailModel({
    required this.id,
    required this.name,
    this.biography = '',
    this.birthday,
    this.deathday,
    this.placeOfBirth,
    this.profilePath,
    this.knownForDepartment,
    this.popularity = 0.0,
  });

  final int id;
  final String name;
  final String biography;
  final String? birthday;
  final String? deathday;
  final String? placeOfBirth;
  final String? profilePath;
  final String? knownForDepartment;
  final double popularity;

  String? get profileUrl => ApiConfig.buildPosterUrl(profilePath);

  factory PersonDetailModel.fromJson(Map<String, dynamic> json) {
    return PersonDetailModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: (json['name'] as String?)?.trim() ?? 'Unknown Person',
      biography: (json['biography'] as String?)?.trim() ?? '',
      birthday: json['birthday'] as String?,
      deathday: json['deathday'] as String?,
      placeOfBirth: json['place_of_birth'] as String?,
      profilePath: json['profile_path'] as String?,
      knownForDepartment: json['known_for_department'] as String?,
      popularity: (json['popularity'] as num?)?.toDouble() ?? 0.0,
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        biography,
        birthday,
        placeOfBirth,
        profilePath,
        knownForDepartment,
      ];
}

class PersonMovieCreditModel extends Equatable {
  const PersonMovieCreditModel({
    required this.movie,
    this.character = '',
    this.job = '',
  });

  final MovieModel movie;
  final String character;
  final String job;

  factory PersonMovieCreditModel.fromCastJson(Map<String, dynamic> json) {
    return PersonMovieCreditModel(
      movie: MovieModel.fromJson(json),
      character: (json['character'] as String?)?.trim() ?? '',
    );
  }

  factory PersonMovieCreditModel.fromCrewJson(Map<String, dynamic> json) {
    return PersonMovieCreditModel(
      movie: MovieModel.fromJson(json),
      job: (json['job'] as String?)?.trim() ?? '',
    );
  }

  @override
  List<Object?> get props => [movie, character, job];
}

class PersonMovieCreditsModel extends Equatable {
  const PersonMovieCreditsModel({
    required this.cast,
    required this.crew,
  });

  final List<PersonMovieCreditModel> cast;
  final List<PersonMovieCreditModel> crew;

  factory PersonMovieCreditsModel.fromJson(Map<String, dynamic> json) {
    final rawCast = json['cast'];
    final castList = rawCast is List
        ? (rawCast
                .whereType<Map<String, dynamic>>()
                .map(PersonMovieCreditModel.fromCastJson)
                .toList()
              ..sort(
                (a, b) => b.movie.popularity.compareTo(a.movie.popularity),
              ))
        : <PersonMovieCreditModel>[];

    final rawCrew = json['crew'];
    final crewList = rawCrew is List
        ? (rawCrew
                .whereType<Map<String, dynamic>>()
                .map(PersonMovieCreditModel.fromCrewJson)
                .toList()
              ..sort(
                (a, b) => b.movie.popularity.compareTo(a.movie.popularity),
              ))
        : <PersonMovieCreditModel>[];

    return PersonMovieCreditsModel(cast: castList, crew: crewList);
  }

  @override
  List<Object?> get props => [cast, crew];
}
