enum ProductSort {
  relevance('Relevance'),
  newest('Newest first'),
  priceLowToHigh('Price: Low to High'),
  priceHighToLow('Price: High to Low');

  final String label;
  const ProductSort(this.label);
}

/// Preset price buckets used by the filter sheet.
enum PriceRange {
  under1k('Under ₹1,000', null, 1000),
  from1kTo5k('₹1,000 - ₹5,000', 1000, 5000),
  from5kTo20k('₹5,000 - ₹20,000', 5000, 20000),
  above20k('Above ₹20,000', 20000, null);

  final String label;
  final double? min;
  final double? max;
  const PriceRange(this.label, this.min, this.max);

  bool contains(double price) =>
      (min == null || price >= min!) && (max == null || price <= max!);
}

/// Immutable query for product lists. Used as a Riverpod family key,
/// so it implements value equality.
class ProductFilter {
  final String query;
  final String? categoryId;
  final String? subcategoryId;
  final String? vendorId;
  final PriceRange? priceRange;
  final String? city;
  final ProductSort sort;

  const ProductFilter({
    this.query = '',
    this.categoryId,
    this.subcategoryId,
    this.vendorId,
    this.priceRange,
    this.city,
    this.sort = ProductSort.relevance,
  });

  /// Number of filters set from the filter sheet (for the badge on the button).
  int get activeFilterCount =>
      [
        subcategoryId,
        vendorId,
        priceRange,
        city,
      ].where((e) => e != null).length +
      (categoryId != null ? 1 : 0);

  ProductFilter copyWith({
    String? query,
    String? Function()? categoryId,
    String? Function()? subcategoryId,
    String? Function()? vendorId,
    PriceRange? Function()? priceRange,
    String? Function()? city,
    ProductSort? sort,
  }) {
    return ProductFilter(
      query: query ?? this.query,
      categoryId: categoryId != null ? categoryId() : this.categoryId,
      subcategoryId: subcategoryId != null
          ? subcategoryId()
          : this.subcategoryId,
      vendorId: vendorId != null ? vendorId() : this.vendorId,
      priceRange: priceRange != null ? priceRange() : this.priceRange,
      city: city != null ? city() : this.city,
      sort: sort ?? this.sort,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is ProductFilter &&
      other.query == query &&
      other.categoryId == categoryId &&
      other.subcategoryId == subcategoryId &&
      other.vendorId == vendorId &&
      other.priceRange == priceRange &&
      other.city == city &&
      other.sort == sort;

  @override
  int get hashCode => Object.hash(
    query,
    categoryId,
    subcategoryId,
    vendorId,
    priceRange,
    city,
    sort,
  );
}
