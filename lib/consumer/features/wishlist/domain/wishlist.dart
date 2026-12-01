import 'package:nukkad_mart/consumer/features/products/domain/product.dart';

class WishlistShop {
  final String id;
  final String name;
  final String area;
  final String city;
  final String state;
  final String pincode;
  final String whatsAppNumber;

  const WishlistShop({
    required this.id,
    required this.name,
    this.area = '',
    this.city = '',
    this.state = '',
    this.pincode = '',
    this.whatsAppNumber = '',
  });

  String get fullAddress {
    final parts = [area, city, state, pincode].where((p) => p.isNotEmpty);
    return parts.join(', ');
  }

  factory WishlistShop.fromJson(Map<String, dynamic> json) {
    final address = json['address'] as Map<String, dynamic>? ?? const {};
    return WishlistShop(
      id: json['_id'] as String? ?? json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      area: address['area'] as String? ?? '',
      city: address['city'] as String? ?? '',
      state: address['state'] as String? ?? '',
      pincode: address['pincode'] as String? ?? '',
      whatsAppNumber:
          json['whatsAppNumber'] as String? ??
          json['whatsapp'] as String? ??
          '',
    );
  }
}

class WishlistItem {
  final String id;
  final Product product;

  const WishlistItem({required this.id, required this.product});

  factory WishlistItem.fromJson(Map<String, dynamic> json, WishlistShop? shop) {
    final productJson = json['product'] as Map<String, dynamic>? ?? const {};
    final price = (productJson['sellingPrice'] as num?)?.toDouble() ?? 0;
    final mrp = (productJson['mrp'] as num?)?.toDouble();
    final image = productJson['image'] as String? ?? '';
    final pId = productJson['_id'] as String? ?? json['_id'] as String? ?? '';

    return WishlistItem(
      id: json['_id'] as String? ?? pId,
      product: Product(
        id: pId,
        name: productJson['name'] as String? ?? '',
        description: productJson['description'] as String? ?? '',
        price: price,
        mrp: mrp != null && mrp > price ? mrp : null,
        imageUrls: image.startsWith('http') ? [image] : const [],
        categoryId: '',
        subcategoryId: '',
        vendorId: shop?.id ?? '',
        vendorName: shop?.name ?? '',
        city: shop?.city ?? '',
        specifications: const [],
        listedAt: DateTime.now(),
      ),
    );
  }
}

class WishlistData {
  final WishlistShop? shop;
  final List<WishlistItem> items;
  final int totalItems;

  const WishlistData({this.shop, this.items = const [], this.totalItems = 0});

  Set<String> get productIds => items.map((e) => e.product.id).toSet();
  List<Product> get products => items.map((e) => e.product).toList();

  factory WishlistData.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const WishlistData();
    final shop = json['shop'] != null
        ? WishlistShop.fromJson(json['shop'] as Map<String, dynamic>)
        : null;
    final itemsJson = json['items'] as List? ?? const [];
    final items = itemsJson
        .map((e) => WishlistItem.fromJson(e as Map<String, dynamic>, shop))
        .toList();
    final total = (json['totalItems'] as num?)?.toInt() ?? items.length;
    return WishlistData(shop: shop, items: items, totalItems: total);
  }
}

/// Exception thrown when user tries to add a product from a different shop to wishlist.
class DifferentShopWishlistException implements Exception {
  final String message;
  final String currentShopId;
  final String currentShopName;
  final String newShopId;
  final String newShopName;
  final String productId;

  DifferentShopWishlistException({
    required this.message,
    required this.currentShopId,
    required this.currentShopName,
    required this.newShopId,
    required this.newShopName,
    required this.productId,
  });

  factory DifferentShopWishlistException.fromJson(
    Map<String, dynamic> json,
    String productId,
  ) {
    final data = json['data'] as Map<String, dynamic>? ?? const {};
    final currentShop =
        data['currentShop'] as Map<String, dynamic>? ?? const {};
    final newShop = data['newShop'] as Map<String, dynamic>? ?? const {};

    return DifferentShopWishlistException(
      message:
          json['message'] as String? ??
          'Your wishlist contains items from another shop.',
      currentShopId: currentShop['id'] as String? ?? '',
      currentShopName: currentShop['name'] as String? ?? 'Previous Shop',
      newShopId: newShop['id'] as String? ?? '',
      newShopName: newShop['name'] as String? ?? 'New Shop',
      productId: productId,
    );
  }

  @override
  String toString() => message;
}
