import 'package:dio/dio.dart';
import '../../../../core/network/api_client.dart';
import '../models/product_model.dart';
import '../../domain/entities/product.dart';

class ProductRemoteDataSource {
  ProductRemoteDataSource([Dio? dio]) : _dio = dio ?? ApiClient.dio;
  final Dio _dio;

  Future<List<ProductModel>> getProducts({String? search, String? type, bool? active}) async {
    final queryParameters = <String, dynamic>{
      'search': ?(search?.trim().isNotEmpty == true ? search!.trim() : null),
      'type': ?type,
      'active': ?active,
    };
    final response = await _dio.get(
      '/products',
      queryParameters: queryParameters,
    );
    return (response.data as List)
        .map((item) => ProductModel.fromJson(Map<String, dynamic>.from(item as Map)))
        .toList();
  }

  Future<List<ProductCategory>> getCategories() async {
    final response = await _dio.get('/product-categories');
    return (response.data as List).map((item) {
      final json = Map<String, dynamic>.from(item as Map);
      return ProductCategory(id: (json['id'] as num).toInt(), name: json['name'] as String,
          description: json['description'] as String? ?? '');
    }).toList();
  }

  Future<List<UnitOfMeasure>> getUnits() async {
    final response = await _dio.get('/units-of-measure');
    return (response.data as List).map((item) {
      final json = Map<String, dynamic>.from(item as Map);
      return UnitOfMeasure(id: (json['id'] as num).toInt(), name: json['name'] as String,
          abbreviation: json['abbreviation'] as String);
    }).toList();
  }

  Future<ProductModel> createProduct(Map<String, dynamic> data) async {
    final response = await _dio.post('/products', data: data);
    return ProductModel.fromJson(Map<String, dynamic>.from(response.data as Map));
  }

  Future<ProductModel> updateProduct(int id, Map<String, dynamic> data) async {
    final response = await _dio.put('/products/$id', data: data);
    return ProductModel.fromJson(Map<String, dynamic>.from(response.data as Map));
  }

  Future<void> setActive(int id, bool active) async {
    await _dio.patch('/products/$id/${active ? 'activate' : 'archive'}');
  }
}
