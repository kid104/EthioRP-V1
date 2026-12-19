import '../../domain/entities/product.dart';
import '../../domain/repositories/product_repository.dart';
import '../datasources/product_remote_datasource.dart';

class ProductRepositoryImpl implements ProductRepository {
  ProductRepositoryImpl(this.remote);
  final ProductRemoteDataSource remote;

  @override
  Future<List<Product>> getProducts({String? search, String? type, bool? active}) =>
      remote.getProducts(search: search, type: type, active: active);
  @override
  Future<List<ProductCategory>> getCategories() => remote.getCategories();
  @override
  Future<List<UnitOfMeasure>> getUnits() => remote.getUnits();
  @override
  Future<Product> createProduct(Map<String, dynamic> data) => remote.createProduct(data);
  @override
  Future<Product> updateProduct(int id, Map<String, dynamic> data) => remote.updateProduct(id, data);
  @override
  Future<void> setActive(int id, bool active) => remote.setActive(id, active);
}
