import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moviepedia/core/config/api_config.dart';
import 'package:moviepedia/core/constants/app_constants.dart';
import 'package:moviepedia/core/network/api_exception.dart';
import 'package:moviepedia/core/providers/app_providers.dart';
import 'package:moviepedia/core/storage/token_storage_service.dart';
import 'package:moviepedia/core/utils/formatters.dart';
import 'package:moviepedia/data/models/credits_model.dart';
import 'package:moviepedia/data/models/movie_detail_model.dart';
import 'package:moviepedia/data/models/movie_model.dart';
import 'package:moviepedia/data/models/person_model.dart';
import 'package:moviepedia/data/models/video_model.dart';
import 'package:moviepedia/features/watchlist/presentation/watchlist_provider.dart';
import 'package:moviepedia/shared/components/tmdb_attribution_badge.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('ApiConfig', () {
    test('builds valid poster and backdrop URLs', () {
      expect(
        ApiConfig.buildPosterUrl('/abc123.jpg'),
        'https://image.tmdb.org/t/p/w500/abc123.jpg',
      );
      expect(
        ApiConfig.buildBackdropUrl('bg.jpg'),
        'https://image.tmdb.org/t/p/w780/bg.jpg',
      );
      expect(ApiConfig.buildPosterUrl(null), isNull);
      expect(ApiConfig.buildPosterUrl(''), isNull);
      expect(ApiConfig.buildPosterUrl('null'), isNull);
    });

    test('validates token placeholder format', () {
      expect(ApiConfig.hasValidFormat(''), isFalse);
      expect(
        ApiConfig.hasValidFormat('YOUR_TMDB_READ_ACCESS_TOKEN_V4_HERE'),
        isFalse,
      );
      expect(ApiConfig.hasValidFormat('eyJhbGciOiJIUzI1NiJ9.token'), isTrue);
    });

    test('normalizes bearer token and detects v3 API key', () {
      expect(
        TokenStorageService.normalizeToken('  Bearer abc.def.ghi  '),
        'abc.def.ghi',
      );
      expect(
        TokenStorageService.looksLikeV3ApiKey(
          '1234567890abcdef1234567890abcdef',
        ),
        isTrue,
      );
      expect(
        TokenStorageService.looksLikeV3ApiKey('eyJhbGciOiJIUzI1NiJ9.payload'),
        isFalse,
      );
    });
  });

  group('ApiException', () {
    DioException buildBadResponse(int statusCode, [String? msg]) {
      final opts = RequestOptions(path: '/movie/popular');
      return DioException(
        requestOptions: opts,
        type: DioExceptionType.badResponse,
        response: Response(
          requestOptions: opts,
          statusCode: statusCode,
          data: msg != null ? {'status_message': msg} : null,
        ),
      );
    }

    test('maps HTTP 401, 404, 429 properly', () {
      final e401 = ApiException.fromDioException(buildBadResponse(401));
      expect(e401.type, ApiErrorType.unauthorized);
      expect(e401.isAuthIssue, isTrue);

      final e404 = ApiException.fromDioException(
        buildBadResponse(404, 'Movie not found'),
      );
      expect(e404.type, ApiErrorType.notFound);
      expect(e404.message, 'Movie not found');

      final e429 = ApiException.fromDioException(buildBadResponse(429));
      expect(e429.type, ApiErrorType.rateLimited);
    });

    test('maps timeout and connection errors', () {
      final opts = RequestOptions(path: '/trending/movie/day');
      final timeout = ApiException.fromDioException(
        DioException(
          requestOptions: opts,
          type: DioExceptionType.receiveTimeout,
        ),
      );
      expect(timeout.type, ApiErrorType.timeout);

      final noNet = ApiException.fromDioException(
        DioException(
          requestOptions: opts,
          type: DioExceptionType.connectionError,
        ),
      );
      expect(noNet.type, ApiErrorType.noInternet);
    });
  });

  group('Formatters', () {
    test('formats runtime, currency, rating, and year', () {
      expect(Formatters.runtime(148), '2h 28m');
      expect(Formatters.runtime(45), '45m');
      expect(Formatters.runtime(120), '2h');
      expect(Formatters.runtime(0), 'N/A');

      expect(Formatters.currency(160000000), r'$160,000,000');
      expect(Formatters.currency(0), 'N/A');

      expect(Formatters.rating(8.756), '8.8');
      expect(Formatters.rating(0), 'NR');

      expect(Formatters.releaseYear('2024-05-14'), '2024');
      expect(Formatters.releaseYear(''), 'TBA');
    });
  });

  group('Models', () {
    test('prioritizes official YouTube Trailer', () {
      final videos = [
        const VideoModel(
          id: '1',
          key: 'vimeo1',
          name: 'Vimeo Trailer',
          site: 'Vimeo',
          type: 'Trailer',
          official: true,
        ),
        const VideoModel(
          id: '2',
          key: 'ytClip',
          name: 'Behind the Scenes',
          site: 'YouTube',
          type: 'Featurette',
          official: true,
        ),
        const VideoModel(
          id: '3',
          key: 'ytUnofficial',
          name: 'Fan Trailer',
          site: 'YouTube',
          type: 'Trailer',
          official: false,
        ),
        const VideoModel(
          id: '4',
          key: 'ytOfficial',
          name: 'Official Trailer',
          site: 'YouTube',
          type: 'Trailer',
          official: true,
        ),
      ];

      final best = VideoModel.pickBestTrailer(videos);
      expect(best?.key, 'ytOfficial');
    });

    test('parses MovieDetailModel and CreditsModel', () {
      final detail = MovieDetailModel.fromJson({
        'id': 550,
        'title': 'Fight Club',
        'tagline': 'Mischief. Mayhem. Soap.',
        'overview': 'An insomniac office worker...',
        'poster_path': '/poster.jpg',
        'runtime': 139,
        'vote_average': 8.4,
        'vote_count': 25000,
        'status': 'Released',
        'budget': 63000000,
        'revenue': 100853753,
        'genres': [
          {'id': 18, 'name': 'Drama'},
        ],
        'production_companies': [
          {'id': 508, 'name': 'Regency Enterprises'},
        ],
      });

      expect(detail.id, 550);
      expect(detail.genres.first.name, 'Drama');
      expect(detail.productionCompanies.first.name, 'Regency Enterprises');

      final credits = CreditsModel.fromJson({
        'cast': [
          {'id': 2, 'name': 'Second', 'character': 'B', 'order': 1},
          {'id': 1, 'name': 'First', 'character': 'A', 'order': 0},
        ],
        'crew': [
          {'id': 10, 'name': 'David Fincher', 'job': 'Director'},
        ],
      });

      expect(credits.cast.first.name, 'First');
      expect(credits.directors.first.name, 'David Fincher');

      final person = PersonSummaryModel.fromJson({
        'id': 819,
        'name': 'Edward Norton',
        'known_for_department': 'Acting',
        'profile_path': '/edward.jpg',
        'known_for': [
          {'title': 'Fight Club'},
          {'name': 'American History X'},
        ],
      });
      expect(person.name, 'Edward Norton');
      expect(person.knownForTitles, ['Fight Club', 'American History X']);
    });
  });

  group('WatchlistNotifier', () {
    test('persists add, toggle, and remove in SharedPreferences', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();

      final container = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      );
      addTearDown(container.dispose);

      const sample = MovieModel(
        id: 42,
        title: 'Test Movie',
        overview: 'Overview',
        voteAverage: 7.9,
      );

      final notifier = container.read(watchlistProvider.notifier);
      expect(container.read(watchlistProvider), isEmpty);

      await notifier.addToWatchlist(sample);
      expect(container.read(watchlistProvider).length, 1);

      final raw = prefs.getString(AppConstants.watchlistStorageKey);
      expect(raw, isNotNull);
      final decoded = jsonDecode(raw!) as List<dynamic>;
      expect(decoded.length, 1);

      final addedAgain = await notifier.toggleWatchlist(sample);
      expect(addedAgain, isFalse);
      expect(container.read(watchlistProvider), isEmpty);
    });
  });

  group('Widgets', () {
    testWidgets('TmdbAttributionBadge displays required attribution text',
        (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: TmdbAttributionBadge()),
        ),
      );
      expect(find.text(AppConstants.tmdbAttributionText), findsOneWidget);
    });
  });
}
