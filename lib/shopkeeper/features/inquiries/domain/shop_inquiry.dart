/// Lead status as tracked by the shopkeeper (same lifecycle the customer sees).
///
/// The server accepts `new`, `contacted` and `converted` when a shop updates
/// an inquiry ([selectable]); [rejected] is only ever displayed (older data).
enum ShopInquiryStatus {
  newInquiry('New', 'new'),
  contacted('Contacted', 'contacted'),
  converted('Converted', 'converted'),
  rejected('Rejected', 'rejected');

  final String label;

  /// Value used by the API.
  final String apiValue;
  const ShopInquiryStatus(this.label, this.apiValue);

  /// Statuses a shopkeeper can set.
  static const selectable = [newInquiry, contacted, converted];

  static ShopInquiryStatus fromApi(String? value) =>
      switch (value?.toLowerCase()) {
        'contacted' || 'answered' => contacted,
        'converted' => converted,
        'rejected' || 'cancelled' => rejected,
        _ => newInquiry,
      };
}

/// One product asked about in an enquiry.
class ShopInquiryItem {
  final String? productId;
  final String name;
  final String image;
  final double price;

  const ShopInquiryItem({
    this.productId,
    required this.name,
    this.image = '',
    this.price = 0,
  });
}

/// An enquiry received from a customer.
class ShopInquiry {
  final String id;
  final String customerName;
  final String mobile;
  final String city;
  final String message;
  final String? productId;

  /// First product, with "+N more" when the customer asked about several.
  final String productName;

  /// All products of the enquiry (one for a single-product enquiry).
  final List<ShopInquiryItem> items;
  final DateTime createdAt;
  final ShopInquiryStatus status;

  const ShopInquiry({
    required this.id,
    required this.customerName,
    required this.mobile,
    required this.city,
    required this.message,
    this.productId,
    required this.productName,
    this.items = const [],
    required this.createdAt,
    this.status = ShopInquiryStatus.newInquiry,
  });

  ShopInquiry copyWith({ShopInquiryStatus? status}) => ShopInquiry(
    id: id,
    customerName: customerName,
    mobile: mobile,
    city: city,
    message: message,
    productId: productId,
    productName: productName,
    items: items,
    createdAt: createdAt,
    status: status ?? this.status,
  );

  /// Parses one entry of `GET /inquiries` (shopkeeper token).
  factory ShopInquiry.fromApi(Map<String, dynamic> json) {
    String s(Object? v) => v?.toString() ?? '';
    Map<String, dynamic> m(Object? v) =>
        v is Map ? Map<String, dynamic>.from(v) : const {};

    ShopInquiryItem item(Map<String, dynamic> p) {
      final image = s(p['image']);
      return ShopInquiryItem(
        productId: s(p['_id']).isEmpty ? null : s(p['_id']),
        name: s(p['name']),
        image: image.startsWith('http') ? image : '',
        price: (p['sellingPrice'] as num?)?.toDouble() ?? 0,
      );
    }

    final listed = [
      for (final p in (json['products'] as List? ?? const []))
        if (p is Map) item(Map<String, dynamic>.from(p)),
    ];
    final single = m(json['product']);
    final items = listed.isNotEmpty
        ? listed
        : [if (single.isNotEmpty) item(single)];

    final consumer = m(json['consumer']);
    final name = s(json['name']).isNotEmpty
        ? s(json['name'])
        : s(consumer['name']);
    final phone = s(json['phone']).isNotEmpty
        ? s(json['phone'])
        : s(consumer['phone']);
    final productName = items.isEmpty
        ? 'Product'
        : items.length == 1
        ? items.first.name
        : '${items.first.name} +${items.length - 1} more';
    final when = s(json['createdAt']).isNotEmpty
        ? s(json['createdAt'])
        : s(json['date']);

    return ShopInquiry(
      id: s(json['_id']),
      customerName: name,
      mobile: phone,
      city: s(json['city']),
      message: s(json['message']),
      productId: items.isEmpty ? null : items.first.productId,
      productName: productName,
      items: items,
      createdAt: DateTime.tryParse(when)?.toLocal() ?? DateTime.now(),
      status: ShopInquiryStatus.fromApi(s(json['status'])),
    );
  }
}
