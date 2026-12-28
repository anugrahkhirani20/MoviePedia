import 'package:dio/dio.dart';

import '../config/api_config.dart';
import '../storage/token_storage_service.dart';
import 'api_exception.dart';

/// Configured Dio HTTP client for TMDB API requests.
///
/// Automatically attaches the Bearer Token without logging credentials.
class ApiClient {
  ApiClient({
    required this._tokenStorage,
    Dio? dio,
  })  : _dio = dio ??
            Dio(
              BaseOptions(
                baseUrl: ApiConfig.baseUrl,
                connectTimeout: ApiConfig.connectTimeout,
                receiveTimeout: ApiConfig.receiveTimeout,
                sendTimeout: ApiConfig.sendTimeout,
                headers: const <String, String>{
                  'Accept': 'application/json',
                  'Content-Type': 'application/json',
                },
              ),
            ) {
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await _tokenStorage.getActiveToken();
          if (token.isEmpty) {
            return handler.reject(
              DioException(
                requestOptions: options,
                type: DioExceptionType.unknown,
                error: ApiException.missingToken(),
              ),
            );
          }
          options.headers['Authorization'] = 'Bearer $token';
          return handler.next(options);
        },
      ),
    );
  }

  final TokenStorageService _tokenStorage;
  final Dio _dio;

  Future<Map<String, dynamic>> get(
    String path, {
    Map<String, dynamic>? queryParameters,
    CancelToken? cancelToken,
  }) async {
    try {
      final response = await _dio.get<dynamic>(
        path,
        queryParameters: queryParameters,
        cancelToken: cancelToken,
      );
      final data = response.data;
      if (data == null) {
        throw ApiException.emptyResponse();
      }
      if (data is Map<String, dynamic>) {
        if (data.isEmpty) {
          throw ApiException.emptyResponse();
        }
        return data;
      }
      throw ApiException.emptyResponse('Unexpected response format from TMDB.');
    } on ApiException {
      rethrow;
    } on DioException catch (e) {
      if (e.error is ApiException) {
        throw e.error! as ApiException;
      }
      throw ApiException.fromDioException(e);
    } catch (_) {
      throw const ApiException(
        type: ApiErrorType.unknown,
        message: 'An unexpected error occurred while processing data.',
      );
    }
  }
}
