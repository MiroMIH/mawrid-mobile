import 'package:dio/dio.dart';
import '../../../core/api/api_endpoints.dart';
import '../../../core/api/dio_client.dart';
import 'models/demande_summary.dart';

class FeedRepository {
  final Dio _dio;

  FeedRepository(this._dio);

  Future<PagedResponse<DemandeSummary>> getFeed({
    int page = 0,
    int size = 20,
    String? wilaya,
    String? sortBy,
  }) async {
    try {
      final response = await _dio.get(
        ApiEndpoints.feed,
        queryParameters: {
          'page': page,
          'size': size,
          if (wilaya != null) 'wilaya': wilaya,
          if (sortBy != null) 'sortBy': sortBy,
        },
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

  Future<DemandeSummary> getFeedDetail(String id) async {
    try {
      final response = await _dio.get(ApiEndpoints.feedDetail(id));
      final data = response.data['data'] ?? response.data;
      return DemandeSummary.fromJson(data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw dioErrorToAppException(e);
    }
  }
}
