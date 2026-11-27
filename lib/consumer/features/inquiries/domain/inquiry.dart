enum InquiryStatus {
  newInquiry('New'),
  contacted('Contacted'),
  converted('Converted'),
  rejected('Rejected');

  final String label;
  const InquiryStatus(this.label);
}

/// What the customer submits from the "Enquiry Now" form.
class InquiryRequest {
  final String productId;
  final String vendorId;
  final String customerName;
  final String mobile;
  final String city;
  final String message;

  const InquiryRequest({
    required this.productId,
    required this.vendorId,
    required this.customerName,
    required this.mobile,
    required this.city,
    required this.message,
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
  });
}
