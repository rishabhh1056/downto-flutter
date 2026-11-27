class ShopProductSpec {
  final String label;
  final String value;

  const ShopProductSpec(this.label, this.value);
}

/// A product as managed by the shopkeeper (includes listing state).
class ShopProduct {
  final String id;
  final String name;
  final String categoryId;
  final String? subcategoryId;
  final double price;
  final double? mrp;
  final String description;
  final List<ShopProductSpec> specifications;
  final List<String> imageUrls;

  /// Hidden products are not shown to customers.
  final bool isActive;
  final DateTime createdAt;

  const ShopProduct({
    required this.id,
    required this.name,
    required this.categoryId,
    this.subcategoryId,
    required this.price,
    this.mrp,
    required this.description,
    this.specifications = const [],
    this.imageUrls = const [],
    this.isActive = true,
    required this.createdAt,
  });

  String? get primaryImage => imageUrls.isEmpty ? null : imageUrls.first;

  ShopProduct copyWith({bool? isActive}) => ShopProduct(
    id: id,
    name: name,
    categoryId: categoryId,
    subcategoryId: subcategoryId,
    price: price,
    mrp: mrp,
    description: description,
    specifications: specifications,
    imageUrls: imageUrls,
    isActive: isActive ?? this.isActive,
    createdAt: createdAt,
  );
}
