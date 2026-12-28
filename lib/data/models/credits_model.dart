import 'package:equatable/equatable.dart';

import '../../core/config/api_config.dart';

class CastMemberModel extends Equatable {
  const CastMemberModel({
    required this.id,
    required this.name,
    this.character = '',
    this.profilePath,
    this.order = 999,
    this.knownForDepartment,
  });

  final int id;
  final String name;
  final String character;
  final String? profilePath;
  final int order;
  final String? knownForDepartment;

  String? get profileUrl => ApiConfig.buildProfileUrl(profilePath);

  factory CastMemberModel.fromJson(Map<String, dynamic> json) {
    return CastMemberModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: (json['name'] as String?)?.trim() ?? 'Unknown Actor',
      character: (json['character'] as String?)?.trim() ?? '',
      profilePath: json['profile_path'] as String?,
      order: (json['order'] as num?)?.toInt() ?? 999,
      knownForDepartment: json['known_for_department'] as String?,
    );
  }

  @override
  List<Object?> get props => [id, name, character, profilePath, order];
}

class CrewMemberModel extends Equatable {
  const CrewMemberModel({
    required this.id,
    required this.name,
    this.job = '',
    this.department = '',
    this.profilePath,
  });

  final int id;
  final String name;
  final String job;
  final String department;
  final String? profilePath;

  String? get profileUrl => ApiConfig.buildProfileUrl(profilePath);

  factory CrewMemberModel.fromJson(Map<String, dynamic> json) {
    return CrewMemberModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: (json['name'] as String?)?.trim() ?? 'Unknown Crew',
      job: (json['job'] as String?)?.trim() ?? '',
      department: (json['department'] as String?)?.trim() ?? '',
      profilePath: json['profile_path'] as String?,
    );
  }

  @override
  List<Object?> get props => [id, name, job, department, profilePath];
}

class CreditsModel extends Equatable {
  const CreditsModel({
    required this.cast,
    required this.crew,
  });

  final List<CastMemberModel> cast;
  final List<CrewMemberModel> crew;

  List<CrewMemberModel> get directors =>
      crew.where((c) => c.job.toLowerCase() == 'director').toList();

  factory CreditsModel.fromJson(Map<String, dynamic> json) {
    final rawCast = json['cast'];
    final castList = rawCast is List
        ? (rawCast
                .whereType<Map<String, dynamic>>()
                .map(CastMemberModel.fromJson)
                .toList()
              ..sort((a, b) => a.order.compareTo(b.order)))
        : <CastMemberModel>[];

    final rawCrew = json['crew'];
    final crewList = rawCrew is List
        ? rawCrew
            .whereType<Map<String, dynamic>>()
            .map(CrewMemberModel.fromJson)
            .toList()
        : <CrewMemberModel>[];

    return CreditsModel(cast: castList, crew: crewList);
  }

  @override
  List<Object?> get props => [cast, crew];
}
