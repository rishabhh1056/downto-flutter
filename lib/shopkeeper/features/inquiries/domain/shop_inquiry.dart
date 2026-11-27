/// Lead status as tracked by the shopkeeper (same lifecycle the customer sees).
enum ShopInquiryStatus {
  newInquiry('New'),
  contacted('Contacted'),
  converted('Converted'),
  rejected('Rejected');

  final String label;
  const ShopInquiryStatus(this.label);
}

/// An enquiry received from a customer.
class ShopInquiry {
  final String id;
  final String customerName;
  final String mobile;
  final String city;
  final String message;
  final String? productId;
  final String productName;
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
    createdAt: createdAt,
    status: status ?? this.status,
  );
}
