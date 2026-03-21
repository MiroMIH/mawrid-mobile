import 'package:dio/dio.dart';
import '../../../core/api/api_endpoints.dart';
import '../../../core/api/dio_client.dart';
import '../../../core/auth/token_storage.dart';
import '../../../core/error/app_exception.dart';
import 'models/auth_response.dart';
import 'models/login_request.dart';
import 'models/register_request.dart';

class AuthRepository {
  final Dio _dio;

  AuthRepository(this._dio);

  Future<AuthResponse> login(LoginRequest request) async {
    try {
      final response = await _dio.post(
        ApiEndpoints.login,
        data: request.toJson(),
      );
      final auth = AuthResponse.fromJson(response.data as Map<String, dynamic>);
      if (!auth.role.contains('SUPPLIER')) {
        throw const AppException(
          'Accès refusé. Cette application est réservée aux fournisseurs.',
          statusCode: 403,
        );
      }
      await TokenStorage.saveTokens(
        accessToken: auth.accessToken,
        refreshToken: auth.refreshToken,
        userId: auth.userId,
        role: auth.role,
      );
      return auth;
    } on DioException catch (e) {
      throw dioErrorToAppException(e);
    }
  }

  Future<void> register(RegisterRequest request) async {
    try {
      await _dio.post(ApiEndpoints.register, data: request.toJson());
    } on DioException catch (e) {
      throw dioErrorToAppException(e);
    }
  }

  Future<void> logout() async {
    try {
      await _dio.post(ApiEndpoints.logout);
    } catch (_) {
      // best-effort logout
    } finally {
      await TokenStorage.clear();
    }
  }
}
