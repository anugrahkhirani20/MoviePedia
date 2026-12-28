import 'package:equatable/equatable.dart';

import '../../core/config/api_config.dart';
import 'movie_model.dart';

class ProductionCompanyModel extends Equatable {
  const ProductionCompanyModel({
    required this.id,
    required this.name,
    this.logoPath,
    this.originCountry,
  });

  final int id;
  final String name;
  final String? logoPath;
  final String? originCountry;

  String? get logoUrl => ApiConfig.buildProfileUrl(logoPath);

  factory ProductionCompanyModel.fromJson(Map<String, dynamic> json) {
    return ProductionCompanyModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: (json['name'] as String?)?.trim() ?? 'Unknown Studio',
      logoPath: json['logo_path'] as String?,
      originCountry: json['origin_country'] as String?,
    );
  }

  @override
  List<Object?> get props => [id, name, logoPath, originCountry];
}

class MovieDetailModel extends Equatable {
  const MovieDetailModel({
    required this.id,
    required this.title,
    required this.overview,
    this.tagline = '',
    this.posterPath,
    this.backdropPath,
    this.releaseDate,
    this.runtime,
    this.voteAverage = 0.0,
    this.voteCount = 0,
    this.status = 'Unknown',
    this.budget = 0,
    this.revenue = 0,
    this.genres = const [],
    this.productionCompanies = const [],
    this.homepage,
    this.originalLanguage,
  });

  final int id;
  final String title;
  final String overview;
  final String tagline;
  final String? posterPath;
  final String? backdropPath;
  final String? releaseDate;
  final int? runtime;
  final double voteAverage;
  final int voteCount;
  final String status;
  final int budget;
  final int revenue;
  final List<GenreModel> genres;
  final List<ProductionCompanyModel> productionCompanies;
  final String? homepage;
  final String? originalLanguage;

  String? get posterUrl => ApiConfig.buildPosterUrl(posterPath);
  String? get backdropUrl => ApiConfig.buildBackdropUrl(backdropPath);

  /// Converts detail to lightweight [MovieModel] for watchlist storage.
  MovieModel toMovieModel() => MovieModel(
        id: id,
        title: title,
        overview: overview,
        posterPath: posterPath,
        backdropPath: backdropPath,
        releaseDate: releaseDate,
        voteAverage: voteAverage,
        voteCount: voteCount,
        genreIds: genres.map((g) => g.id).toList(),
        originalLanguage: originalLanguage,
      );

  factory MovieDetailModel.fromJson(Map<String, dynamic> json) {
    final rawGenres = json['genres'];
    final genres = rawGenres is List
        ? rawGenres
            .whereType<Map<String, dynamic>>()
            .map(GenreModel.fromJson)
            .toList()
        : <GenreModel>[];

    final rawCompanies = json['production_companies'];
    final companies = rawCompanies is List
        ? rawCompanies
            .whereType<Map<String, dynamic>>()
            .map(ProductionCompanyModel.fromJson)
            .toList()
        : <ProductionCompanyModel>[];

    return MovieDetailModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      title: ((json['title'] as String?) ??
              (json['original_title'] as String?) ??
              'Untitled')
          .trim(),
      overview: (json['overview'] as String?)?.trim() ?? '',
      tagline: (json['tagline'] as String?)?.trim() ?? '',
      posterPath: json['poster_path'] as String?,
      backdropPath: json['backdrop_path'] as String?,
      releaseDate: json['release_date'] as String?,
      runtime: (json['runtime'] as num?)?.toInt(),
      voteAverage: (json['vote_average'] as num?)?.toDouble() ?? 0.0,
      voteCount: (json['vote_count'] as num?)?.toInt() ?? 0,
      status: (json['status'] as String?)?.trim() ?? 'Unknown',
      budget: (json['budget'] as num?)?.toInt() ?? 0,
      revenue: (json['revenue'] as num?)?.toInt() ?? 0,
      genres: genres,
      productionCompanies: companies,
      homepage: json['homepage'] as String?,
      originalLanguage: json['original_language'] as String?,
    );
  }

  @override
  List<Object?> get props => [
        id,
        title,
        tagline,
        posterPath,
        backdropPath,
        releaseDate,
        runtime,
        voteAverage,
        status,
        budget,
        revenue,
      ];
}
