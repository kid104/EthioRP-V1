import '../entities/product.dart';

abstract class ProductRepository {
  Future<List<Product>> getProducts({String? search, String? type, bool? active});
  Future<List<ProductCategory>> getCategories();
  Future<List<UnitOfMeasure>> getUnits();
  Future<Product> createProduct(Map<String, dynamic> data);
  Future<Product> updateProduct(int id, Map<String, dynamic> data);
  Future<void> setActive(int id, bool active);
}
