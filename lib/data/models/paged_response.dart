import 'package:equatable/equatable.dart';

class PagedResponse<T> extends Equatable {
  const PagedResponse({
    required this.page,
    required this.results,
    required this.totalPages,
    required this.totalResults,
  });

  final int page;
  final List<T> results;
  final int totalPages;
  final int totalResults;

  bool get hasMore => page < totalPages;

  factory PagedResponse.fromJson(
    Map<String, dynamic> json,
    T Function(Map<String, dynamic> item) fromItem,
  ) {
    final rawResults = json['results'];
    final items = rawResults is List
        ? rawResults
            .whereType<Map<String, dynamic>>()
            .map(fromItem)
            .toList()
        : <T>[];

    return PagedResponse<T>(
      page: (json['page'] as num?)?.toInt() ?? 1,
      results: items,
      totalPages: (json['total_pages'] as num?)?.toInt() ?? 1,
      totalResults: (json['total_results'] as num?)?.toInt() ?? items.length,
    );
  }

  @override
  List<Object?> get props => [page, results, totalPages, totalResults];
}
