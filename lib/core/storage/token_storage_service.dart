import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../config/api_config.dart';
import '../constants/app_constants.dart';
import '../network/api_exception.dart';

/// Manages secure storage for the optional runtime TMDB Bearer Token override.
///
/// Precedence:
/// 1. Token saved securely in [FlutterSecureStorage] (if user entered one).
/// 2. Compile-time token from `--dart-define=TMDB_BEARER_TOKEN=...`.
///
/// Tokens are never logged or exposed in UI text.
class TokenStorageService {
  TokenStorageService({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;
  String? _cachedToken;
  bool _cacheInitialized = false;

  /// Normalizes a pasted token by trimming whitespace and stripping `Bearer `.
  static String normalizeToken(String raw) {
    return raw
        .trim()
        .replaceFirst(RegExp(r'^Bearer\s+', caseSensitive: false), '')
        .trim();
  }

  /// Detects a typical 32-character hexadecimal TMDB v3 API Key.
  static bool looksLikeV3ApiKey(String token) {
    return RegExp(r'^[a-fA-F0-9]{32}$').hasMatch(normalizeToken(token));
  }

  Future<String> getActiveToken() async {
    if (_cacheInitialized && _cachedToken != null && _cachedToken!.isNotEmpty) {
      return _cachedToken!;
    }
    try {
      final stored = await _storage.read(key: AppConstants.secureTmdbTokenKey);
      _cacheInitialized = true;
      if (stored != null && stored.trim().isNotEmpty) {
        _cachedToken = normalizeToken(stored);
        return _cachedToken!;
      }
    } catch (_) {
      _cacheInitialized = true;
    }

    final env = normalizeToken(ApiConfig.envBearerToken);
    if (env.isNotEmpty && env != 'YOUR_TMDB_READ_ACCESS_TOKEN_V4_HERE') {
      _cachedToken = env;
      return env;
    }
    _cachedToken = '';
    return '';
  }

  Future<bool> hasStoredCustomToken() async {
    try {
      final stored = await _storage.read(key: AppConstants.secureTmdbTokenKey);
      return stored != null && stored.trim().isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  /// Validates a candidate TMDB v4 Bearer Token against a lightweight endpoint.
  /// Returns `null` if valid, or a user-friendly error message otherwise.
  Future<String?> validateToken(String rawToken, {Dio? dio}) async {
    final cleaned = normalizeToken(rawToken);
    if (cleaned.isEmpty) {
      return 'Please paste your TMDB API Read Access Token.';
    }
    if (looksLikeV3ApiKey(cleaned)) {
      return 'That looks like a TMDB v3 API Key (32 characters). Please paste the longer "API Read Access Token" (v4 Bearer Token) from TMDB Settings → API.';
    }

    final client = dio ??
        Dio(
          BaseOptions(
            baseUrl: ApiConfig.baseUrl,
            connectTimeout: const Duration(seconds: 10),
            receiveTimeout: const Duration(seconds: 10),
            headers: const {'Accept': 'application/json'},
          ),
        );

    try {
      await client.get<dynamic>(
        ApiConfig.movieGenres,
        options: Options(headers: {'Authorization': 'Bearer $cleaned'}),
      );
      return null;
    } on DioException catch (e) {
      final apiError = ApiException.fromDioException(e);
      if (apiError.type == ApiErrorType.unauthorized) {
        return 'Invalid TMDB Bearer Token (HTTP 401). Please double-check your API Read Access Token.';
      }
      return apiError.message;
    } catch (_) {
      return 'Could not verify token right now. Please try again.';
    }
  }

  Future<void> saveCustomToken(String token) async {
    final cleaned = normalizeToken(token);
    await _storage.write(
      key: AppConstants.secureTmdbTokenKey,
      value: cleaned,
    );
    _cachedToken = cleaned;
    _cacheInitialized = true;
  }

  Future<void> clearCustomToken() async {
    try {
      await _storage.delete(key: AppConstants.secureTmdbTokenKey);
    } catch (_) {
      // Ignore deletion errors when keystore entry does not exist.
    }
    _cachedToken = null;
    _cacheInitialized = false;
  }

  Future<bool> hasAnyToken() async {
    final token = await getActiveToken();
    return token.isNotEmpty;
  }
}
