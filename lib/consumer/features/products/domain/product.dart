class ProductSpec {
  final String label;
  final String value;

  const ProductSpec(this.label, this.value);
}

class Product {
  final String id;
  final String name;
  final String description;
  final double price;
  final double? mrp;
  final List<String> imageUrls;
  final String categoryId;
  final String subcategoryId;

  /// Vendor summary is denormalised the way list APIs usually return it,
  /// so cards don't need a second lookup.
  final String vendorId;
  final String vendorName;
  final String city;

  final List<ProductSpec> specifications;
  final bool isTrending;
  final bool isFeatured;
  final DateTime listedAt;

  const Product({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    this.mrp,
    required this.imageUrls,
    required this.categoryId,
    required this.subcategoryId,
    required this.vendorId,
    required this.vendorName,
    required this.city,
    this.specifications = const [],
    this.isTrending = false,
    this.isFeatured = false,
    required this.listedAt,
  });

  String get primaryImage => imageUrls.isEmpty ? '' : imageUrls.first;
}
