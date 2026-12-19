import '../../domain/entities/product.dart';

class ProductModel extends Product {
  const ProductModel({
    required super.id,
    required super.name,
    required super.sku,
    super.barcode,
    super.description,
    required super.productType,
    super.categoryId,
    super.categoryName,
    required super.unitId,
    required super.unitName,
    required super.unitAbbreviation,
    required super.costPrice,
    required super.sellingPrice,
    super.imageUrl,
    required super.active,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) => ProductModel(
        id: (json['id'] as num).toInt(),
        name: json['name'] as String? ?? '',
        sku: json['sku'] as String? ?? '',
        barcode: json['barcode'] as String?,
        description: json['description'] as String?,
        productType: json['productType'] as String? ?? 'GOODS',
        categoryId: (json['categoryId'] as num?)?.toInt(),
        categoryName: json['categoryName'] as String?,
        unitId: (json['unitId'] as num).toInt(),
        unitName: json['unitName'] as String? ?? '',
        unitAbbreviation: json['unitAbbreviation'] as String? ?? '',
        costPrice: (json['costPrice'] as num).toDouble(),
        sellingPrice: (json['sellingPrice'] as num).toDouble(),
        imageUrl: json['imageUrl'] as String?,
        active: json['active'] as bool? ?? true,
      );

  Map<String, dynamic> toRequestJson() => {
        'name': name,
        'sku': sku,
        'barcode': barcode,
        'description': description,
        'productType': productType,
        'categoryId': categoryId,
        'unitId': unitId,
        'costPrice': costPrice,
        'sellingPrice': sellingPrice,
        'imageUrl': imageUrl,
      };
}
