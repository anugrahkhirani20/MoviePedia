import 'package:dio/dio.dart';

enum ApiErrorType {
  missingToken,
  unauthorized,
  notFound,
  rateLimited,
  timeout,
  noInternet,
  server,
  emptyResponse,
  cancelled,
  unknown,
}

class ApiException implements Exception {
  const ApiException({
    required this.type,
    required this.message,
    this.statusCode,
  });

  final ApiErrorType type;
  final String message;
  final int? statusCode;

  bool get isAuthIssue =>
      type == ApiErrorType.missingToken || type == ApiErrorType.unauthorized;

  factory ApiException.missingToken() => const ApiException(
        type: ApiErrorType.missingToken,
        message:
            'TMDB API Bearer Token is not configured. Add it via --dart-define=TMDB_BEARER_TOKEN=YOUR_TOKEN or configure it securely in Profile → TMDB API Token.',
      );

  factory ApiException.emptyResponse([String? detail]) => ApiException(
        type: ApiErrorType.emptyResponse,
        message: detail ?? 'The server returned an empty response.',
      );

  factory ApiException.fromDioException(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        return const ApiException(
          type: ApiErrorType.timeout,
          message:
              'Request timed out. Please check your connection and try again.',
        );
      case DioExceptionType.connectionError:
        return const ApiException(
          type: ApiErrorType.noInternet,
          message:
              'Unable to reach TMDB. Please check your internet connection.',
        );
      case DioExceptionType.cancel:
        return const ApiException(
          type: ApiErrorType.cancelled,
          message: 'Request was cancelled.',
        );
      case DioExceptionType.badResponse:
        final status = error.response?.statusCode;
        final serverMessage = _extractServerMessage(error.response?.data);
        if (status == 401) {
          return const ApiException(
            type: ApiErrorType.unauthorized,
            statusCode: 401,
            message:
                'Unauthorized (HTTP 401). Please verify your TMDB Bearer Token.',
          );
        }
        if (status == 404) {
          return ApiException(
            type: ApiErrorType.notFound,
            statusCode: 404,
            message: serverMessage ?? 'The requested movie data was not found.',
          );
        }
        if (status == 429) {
          return const ApiException(
            type: ApiErrorType.rateLimited,
            statusCode: 429,
            message:
                'Too many requests (HTTP 429). Please wait a moment and try again.',
          );
        }
        if (status != null && status >= 500) {
          return ApiException(
            type: ApiErrorType.server,
            statusCode: status,
            message: 'TMDB server error (HTTP $status). Please try again later.',
          );
        }
        return ApiException(
          type: ApiErrorType.unknown,
          statusCode: status,
          message: serverMessage ?? 'Unexpected API error occurred.',
        );
      case DioExceptionType.badCertificate:
      case DioExceptionType.unknown:
        final raw = error.message?.toLowerCase() ?? '';
        if (raw.contains('socketexception') ||
            raw.contains('failed host lookup') ||
            raw.contains('network is unreachable')) {
          return const ApiException(
            type: ApiErrorType.noInternet,
            message:
                'No internet connection. Please reconnect and pull to refresh.',
          );
        }
        return const ApiException(
          type: ApiErrorType.unknown,
          message: 'Something went wrong while loading data from TMDB.',
        );
    }
  }

  static String? _extractServerMessage(dynamic data) {
    if (data is Map<String, dynamic>) {
      final msg = data['status_message'];
      if (msg is String && msg.trim().isNotEmpty) return msg.trim();
    }
    return null;
  }

  @override
  String toString() => message;
}
