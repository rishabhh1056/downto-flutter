class Subcategory {
  final String id;
  final String name;

  const Subcategory({required this.id, required this.name});
}

class Category {
  final String id;
  final String name;

  /// Stable key the UI maps to an icon/tint (keeps Flutter types out of the model).
  final String iconKey;

  /// Optional cover image (from the backend / CDN).
  final String? imageUrl;
  final List<Subcategory> subcategories;
  final int productCount;

  /// Number of shops listed in this category.
  final int shopCount;

  const Category({
    required this.id,
    required this.name,
    required this.iconKey,
    this.imageUrl,
    this.subcategories = const [],
    this.productCount = 0,
    this.shopCount = 0,
  });

  Subcategory? subcategoryById(String? id) {
    for (final s in subcategories) {
      if (s.id == id) return s;
    }
    return null;
  }

  Category copyWith({int? productCount, int? shopCount}) => Category(
    id: id,
    name: name,
    iconKey: iconKey,
    imageUrl: imageUrl,
    subcategories: subcategories,
    productCount: productCount ?? this.productCount,
    shopCount: shopCount ?? this.shopCount,
  );
}
