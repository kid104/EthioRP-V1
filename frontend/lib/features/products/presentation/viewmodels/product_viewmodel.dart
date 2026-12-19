import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/datasources/product_remote_datasource.dart';
import '../../data/repositories/product_repository_impl.dart';
import '../../domain/entities/product.dart';
import '../../domain/repositories/product_repository.dart';

final productRepositoryProvider = Provider<ProductRepository>((ref) {
  return ProductRepositoryImpl(ProductRemoteDataSource());
});

final productViewModelProvider = StateNotifierProvider<ProductViewModel, ProductState>((ref) {
  return ProductViewModel(ref.watch(productRepositoryProvider))..load();
});

class ProductState {
  const ProductState({this.products = const [], this.categories = const [], this.units = const [],
    this.isLoading = false, this.isSaving = false, this.error});
  final List<Product> products;
  final List<ProductCategory> categories;
  final List<UnitOfMeasure> units;
  final bool isLoading;
  final bool isSaving;
  final String? error;

  ProductState copyWith({List<Product>? products, List<ProductCategory>? categories,
    List<UnitOfMeasure>? units, bool? isLoading, bool? isSaving, String? error, bool clearError = false}) =>
      ProductState(products: products ?? this.products, categories: categories ?? this.categories,
        units: units ?? this.units, isLoading: isLoading ?? this.isLoading,
        isSaving: isSaving ?? this.isSaving, error: clearError ? null : error ?? this.error);
}

class ProductViewModel extends StateNotifier<ProductState> {
  ProductViewModel(this._repository) : super(const ProductState());
  final ProductRepository _repository;

  Future<void> load() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final results = await Future.wait([
        _repository.getProducts(),
        _repository.getCategories(),
        _repository.getUnits(),
      ]);
      state = state.copyWith(products: results[0] as List<Product>,
        categories: results[1] as List<ProductCategory>, units: results[2] as List<UnitOfMeasure>,
        isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: _message(e));
    }
  }

  Future<void> save(Map<String, dynamic> data, {int? id}) async {
    state = state.copyWith(isSaving: true, clearError: true);
    try {
      if (id == null) {
        await _repository.createProduct(data);
      } else {
        await _repository.updateProduct(id, data);
      }
      await load();
      state = state.copyWith(isSaving: false);
    } catch (e) {
      state = state.copyWith(isSaving: false, error: _message(e));
      rethrow;
    }
  }

  Future<void> toggleActive(Product product) async {
    try {
      await _repository.setActive(product.id, !product.active);
      await load();
    } catch (e) {
      state = state.copyWith(error: _message(e));
      rethrow;
    }
  }

  String _message(Object error) {
    if (error is DioException) {
      final data = error.response?.data;
      if (data is Map && data['message'] != null) return data['message'].toString();
      if (error.response?.statusCode != null) return 'Server error (${error.response!.statusCode}).';
      return error.message ?? 'Could not connect to the backend.';
    }
    return error.toString().replaceFirst('Exception: ', '');
  }
}
