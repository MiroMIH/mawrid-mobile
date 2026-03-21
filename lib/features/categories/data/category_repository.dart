import 'package:dio/dio.dart';
import '../../../core/api/api_endpoints.dart';
import '../../../core/api/dio_client.dart';
import 'models/category_tree.dart';

class CategoryRepository {
  final Dio _dio;

  CategoryRepository(this._dio);

  Future<List<CategoryNode>> getCategoryTree() async {
    try {
      final response = await _dio.get(ApiEndpoints.categoriesTree);
      final data = response.data['data'] ?? response.data;
      return (data as List)
          .map((e) => CategoryNode.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw dioErrorToAppException(e);
    }
  }

  Future<List<String>> getSubscribedIds() async {
    try {
      final response = await _dio.get(ApiEndpoints.subscribedCategories);
      final data = response.data['data'] ?? response.data;
      return (data as List).map((e) => e['id']?.toString() ?? '').toList();
    } on DioException catch (e) {
      throw dioErrorToAppException(e);
    }
  }

  Future<void> updateSubscriptions(List<String> categoryIds) async {
    try {
      await _dio.patch(
        ApiEndpoints.subscribedCategories,
        data: {'categoryIds': categoryIds},
      );
    } on DioException catch (e) {
      throw dioErrorToAppException(e);
    }
  }
}
