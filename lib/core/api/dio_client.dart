import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../api/api_endpoints.dart';
import '../auth/token_storage.dart';
import '../error/app_exception.dart';

Dio createDio() {
  final dio = Dio(BaseOptions(
    baseUrl: ApiEndpoints.baseUrl,
    connectTimeout: const Duration(seconds: 15),
    receiveTimeout: const Duration(seconds: 15),
    headers: {'Content-Type': 'application/json'},
  ));

  dio.interceptors.add(AuthInterceptor(dio));

  if (kDebugMode) {
    dio.interceptors.add(LogInterceptor(
      requestBody: true,
      responseBody: true,
      error: true,
    ));
  }

  return dio;
}

class AuthInterceptor extends Interceptor {
  final Dio _dio;
  bool _isRefreshing = false;

  AuthInterceptor(this._dio);

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    final token = await TokenStorage.getAccessToken();
    if (token != null) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    if (err.response?.statusCode == 401 && !_isRefreshing) {
      _isRefreshing = true;
      try {
        final refreshToken = await TokenStorage.getRefreshToken();
        if (refreshToken == null) {
          await TokenStorage.clear();
          handler.next(err);
          return;
        }

        final response = await _dio.post(
          ApiEndpoints.refresh,
          data: {'refreshToken': refreshToken},
          options: Options(headers: {'Authorization': null}),
        );

        final newAccessToken = response.data['data']?['accessToken'] ??
            response.data['accessToken'] as String?;
        final newRefreshToken = response.data['data']?['refreshToken'] ??
            response.data['refreshToken'] as String?;

        if (newAccessToken != null) {
          await TokenStorage.updateAccessToken(newAccessToken);
          if (newRefreshToken != null) {
            final userId = await TokenStorage.getUserId() ?? '';
            final role = await TokenStorage.getRole() ?? '';
            await TokenStorage.saveTokens(
              accessToken: newAccessToken,
              refreshToken: newRefreshToken,
              userId: userId,
              role: role,
            );
          }

          err.requestOptions.headers['Authorization'] = 'Bearer $newAccessToken';
          final retryResponse = await _dio.fetch(err.requestOptions);
          handler.resolve(retryResponse);
          return;
        }
      } catch (_) {
        await TokenStorage.clear();
      } finally {
        _isRefreshing = false;
      }
    }

    handler.next(err);
  }
}

AppException dioErrorToAppException(DioException e) {
  if (e.type == DioExceptionType.connectionError ||
      e.type == DioExceptionType.connectionTimeout ||
      e.type == DioExceptionType.receiveTimeout) {
    return AppException.network();
  }

  final statusCode = e.response?.statusCode;
  final serverMessage = e.response?.data is Map
      ? (e.response!.data['message'] as String?)
      : null;

  if (statusCode != null) {
    return AppException.fromStatusCode(statusCode, serverMessage);
  }

  return AppException.network();
}
