enum InquiryStatus {
  newInquiry('New'),
  contacted('Contacted'),
  converted('Converted'),
  rejected('Rejected');

  final String label;
  const InquiryStatus(this.label);

  static InquiryStatus fromString(String? status) {
    if (status == null) return InquiryStatus.newInquiry;
    switch (status.toLowerCase()) {
      case 'contacted':
        return InquiryStatus.contacted;
      case 'converted':
        return InquiryStatus.converted;
      case 'rejected':
      case 'cancelled':
        return InquiryStatus.rejected;
      case 'new':
      default:
        return InquiryStatus.newInquiry;
    }
  }
}

/// One product line of an inquiry (an inquiry sent from the cart/wishlist has several).
class InquiryItem {
  final String productId;
  final String name;
  final String image;
  final double price;
  final int quantity;

  const InquiryItem({
    required this.productId,
    required this.name,
    this.image = '',
    required this.price,
    this.quantity = 1,
  });

  factory InquiryItem.fromJson(Map<String, dynamic> json) {
    final price =
        (json['sellingPrice'] as num?)?.toDouble() ??
        (json['price'] as num?)?.toDouble() ??
        0;
    return InquiryItem(
      productId: json['_id'] as String? ?? json['id'] as String? ?? '',
      name: json['name'] as String? ?? 'Product',
      image: json['image'] as String? ?? json['primaryImage'] as String? ?? '',
      price: price,
      quantity: (json['quantity'] as num?)?.toInt() ?? 1,
    );
  }
}

/// What the customer submits from the "Enquiry Now" form.
class InquiryRequest {
  final String productId;
  final String vendorId;
  final String customerName;
  final String mobile;
  final String city;
  final String message;

  /// Products of a cart enquiry (one shop). Empty for a single-product enquiry.
  final List<InquiryItem> items;

  /// Shop name used if the shop cannot be looked up.
  final String vendorName;

  const InquiryRequest({
    required this.productId,
    required this.vendorId,
    required this.customerName,
    required this.mobile,
    required this.city,
    required this.message,
    this.items = const [],
    this.vendorName = 'Vendor',
  });
}

/// A submitted inquiry as shown in "My Inquiries".
class Inquiry {
  final String id;
  final String productId;
  final String productName;
  final String productImage;
  final double productPrice;
  final String vendorId;
  final String vendorName;
  final String customerName;
  final String mobile;
  final String city;
  final String message;
  final DateTime createdAt;
  final InquiryStatus status;

  /// All product lines. For a cart enquiry [productName] / [productImage] are
  /// the first line and [productPrice] is the total.
  final List<InquiryItem> items;

  /// Product lines to display (a single-product inquiry has one line).
  List<InquiryItem> get lineItems => items.isNotEmpty
      ? items
      : [
          InquiryItem(
            productId: productId,
            name: productName,
            image: productImage,
            price: productPrice,
          ),
        ];

  const Inquiry({
    required this.id,
    required this.productId,
    required this.productName,
    required this.productImage,
    required this.productPrice,
    required this.vendorId,
    required this.vendorName,
    required this.customerName,
    required this.mobile,
    required this.city,
    required this.message,
    required this.createdAt,
    this.status = InquiryStatus.newInquiry,
    this.items = const [],
  });

  factory Inquiry.fromJson(Map<String, dynamic> json) {
    final shop = json['shop'] as Map<String, dynamic>? ?? const {};
    final shopId =
        shop['_id'] as String? ??
        shop['id'] as String? ??
        json['shopId'] as String? ??
        '';
    final shopName =
        shop['name'] as String? ?? json['shopName'] as String? ?? 'Vendor';

    final productsJson = json['products'] as List? ?? const [];
    final items = productsJson
        .map((p) => InquiryItem.fromJson(p as Map<String, dynamic>))
        .toList();

    final first = items.isNotEmpty ? items.first : null;
    final pName = items.isEmpty
        ? (json['productName'] as String? ?? 'Inquiry Item')
        : items.length == 1
        ? first!.name
        : '${first!.name} +${items.length - 1} more';

    final totalPrice = items.fold<double>(
      0,
      (sum, item) => sum + (item.price * item.quantity),
    );

    final createdAtStr = json['createdAt'] as String? ?? '';
    final createdAt = DateTime.tryParse(createdAtStr) ?? DateTime.now();

    return Inquiry(
      id: json['_id'] as String? ?? json['id'] as String? ?? '',
      productId: first?.productId ?? json['productId'] as String? ?? '',
      productName: pName,
      productImage: first?.image ?? json['productImage'] as String? ?? '',
      productPrice: totalPrice > 0
          ? totalPrice
          : (json['productPrice'] as num?)?.toDouble() ?? 0,
      vendorId: shopId,
      vendorName: shopName,
      customerName:
          json['name'] as String? ?? json['customerName'] as String? ?? '',
      mobile: json['phone'] as String? ?? json['mobile'] as String? ?? '',
      city: json['city'] as String? ?? '',
      message: json['message'] as String? ?? '',
      createdAt: createdAt,
      status: InquiryStatus.fromString(json['status'] as String?),
      items: items,
    );
  }
}
