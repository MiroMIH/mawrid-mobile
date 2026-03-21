import 'package:dio/dio.dart';
import '../../../core/api/api_endpoints.dart';
import '../../../core/api/dio_client.dart';
import '../../feed/data/models/demande_summary.dart';
import 'models/reponse_request.dart';

class ReponseRepository {
  final Dio _dio;

  ReponseRepository(this._dio);

  Future<void> submitReponse(String demandeId, ReponseRequest request) async {
    try {
      await _dio.post(ApiEndpoints.reponse(demandeId), data: request.toJson());
    } on DioException catch (e) {
      throw dioErrorToAppException(e);
    }
  }

  Future<void> updateReponse(String demandeId, ReponseRequest request) async {
    try {
      await _dio.patch(ApiEndpoints.reponse(demandeId), data: request.toJson());
    } on DioException catch (e) {
      throw dioErrorToAppException(e);
    }
  }

  Future<PagedResponse<DemandeSummary>> getMyReponses({
    int page = 0,
    int size = 20,
  }) async {
    try {
      final response = await _dio.get(
        ApiEndpoints.myReponses,
        queryParameters: {'page': page, 'size': size},
      );
      final data = response.data['data'] ?? response.data;
      final content = (data['content'] as List)
          .map((e) => DemandeSummary.fromJson(e as Map<String, dynamic>))
          .toList();
      return PagedResponse(
        content: content,
        totalElements: (data['totalElements'] as num?)?.toInt() ?? 0,
        totalPages: (data['totalPages'] as num?)?.toInt() ?? 1,
        page: page,
      );
    } on DioException catch (e) {
      throw dioErrorToAppException(e);
    }
  }
}
