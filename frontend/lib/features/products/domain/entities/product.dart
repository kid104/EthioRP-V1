class Product {
  const Product({
    required this.id,
    required this.name,
    required this.sku,
    this.barcode,
    this.description,
    required this.productType,
    this.categoryId,
    this.categoryName,
    required this.unitId,
    required this.unitName,
    required this.unitAbbreviation,
    required this.costPrice,
    required this.sellingPrice,
    this.imageUrl,
    required this.active,
  });

  final int id;
  final String name;
  final String sku;
  final String? barcode;
  final String? description;
  final String productType;
  final int? categoryId;
  final String? categoryName;
  final int unitId;
  final String unitName;
  final String unitAbbreviation;
  final double costPrice;
  final double sellingPrice;
  final String? imageUrl;
  final bool active;

  bool get isService => productType.toUpperCase() == 'SERVICE';
}

class ProductCategory {
  const ProductCategory({required this.id, required this.name, this.description = ''});
  final int id;
  final String name;
  final String description;
}

class UnitOfMeasure {
  const UnitOfMeasure({required this.id, required this.name, required this.abbreviation});
  final int id;
  final String name;
  final String abbreviation;
}
