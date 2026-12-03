/// Lifecycle of a custom enquiry (the server accepts exactly these values).
enum CustomEnquiryStatus {
  open('Open', 'open'),
  responded('Responded', 'responded'),
  closed('Closed', 'closed');

  final String label;
  final String apiValue;
  const CustomEnquiryStatus(this.label, this.apiValue);

  static CustomEnquiryStatus fromApi(String? value) =>
      switch (value?.toLowerCase()) {
        'responded' => responded,
        'closed' => closed,
        _ => open,
      };
}

/// "I am looking for this product": a customer's free-text request (with an
/// optional photo / video) sent to every shop that sells in the chosen
/// category or subcategory. Shared by the Consumer and Shopkeeper dashboards.
class CustomEnquiry {
  final String id;

  // The customer (as shown to a shopkeeper).
  final String consumerName;
  final String consumerPhone;
  final String consumerCity;

  final String categoryId;
  final String categoryName;
  final String? subcategoryId;
  final String? subcategoryName;
  final String message;

  /// Optional media the customer attached (URLs).
  final String imageUrl;
  final String videoUrl;
  final CustomEnquiryStatus status;
  final DateTime createdAt;

  const CustomEnquiry({
    required this.id,
    this.consumerName = '',
    this.consumerPhone = '',
    this.consumerCity = '',
    this.categoryId = '',
    this.categoryName = '',
    this.subcategoryId,
    this.subcategoryName,
    required this.message,
    this.imageUrl = '',
    this.videoUrl = '',
    this.status = CustomEnquiryStatus.open,
    required this.createdAt,
  });

  bool get hasImage => imageUrl.isNotEmpty;
  bool get hasVideo => videoUrl.isNotEmpty;

  /// "Electronics › Smartphones"
  String get categoryLabel => [
    categoryName,
    if (subcategoryName != null && subcategoryName!.isNotEmpty)
      subcategoryName!,
  ].where((e) => e.isNotEmpty).join(' › ');

  /// Still frame of the video (Cloudinary serves `.jpg` for a video URL).
  String get videoThumbnailUrl {
    if (!videoUrl.contains('res.cloudinary.com') ||
        !videoUrl.contains('/video/upload/')) {
      return '';
    }
    final dot = videoUrl.lastIndexOf('.');
    return dot < 0 ? '' : '${videoUrl.substring(0, dot)}.jpg';
  }

  CustomEnquiry copyWith({CustomEnquiryStatus? status}) => CustomEnquiry(
    id: id,
    consumerName: consumerName,
    consumerPhone: consumerPhone,
    consumerCity: consumerCity,
    categoryId: categoryId,
    categoryName: categoryName,
    subcategoryId: subcategoryId,
    subcategoryName: subcategoryName,
    message: message,
    imageUrl: imageUrl,
    videoUrl: videoUrl,
    status: status ?? this.status,
    createdAt: createdAt,
  );

  /// Parses `customEnquiry` objects of the `/custom-enquiries` APIs. Every
  /// nested part (consumer, category, subcategory) may be an object or a bare
  /// id, so each is read defensively.
  factory CustomEnquiry.fromApi(Map<String, dynamic> json) {
    String s(Object? v) => v?.toString() ?? '';
    Map<String, dynamic> m(Object? v) =>
        v is Map ? Map<String, dynamic>.from(v) : const {};
    String idOf(Object? v) => v is Map ? s(v['_id']) : s(v);
    String nameOf(Object? v) => v is Map ? s(v['name']) : '';
    String url(Object? v) => s(v).startsWith('http') ? s(v) : '';

    final consumer = m(json['consumer']);
    final sub = json['subcategory'];
    return CustomEnquiry(
      id: s(json['_id']),
      consumerName: s(consumer['name']),
      consumerPhone: s(consumer['phone']),
      consumerCity: s(consumer['city']),
      categoryId: idOf(json['category']),
      categoryName: nameOf(json['category']),
      subcategoryId: idOf(sub).isEmpty ? null : idOf(sub),
      subcategoryName: nameOf(sub).isEmpty ? null : nameOf(sub),
      message: s(json['message']),
      imageUrl: url(json['image']),
      videoUrl: url(json['video']),
      status: CustomEnquiryStatus.fromApi(s(json['status'])),
      createdAt:
          DateTime.tryParse(s(json['createdAt']))?.toLocal() ?? DateTime.now(),
    );
  }
}

/// Result of posting a custom enquiry.
class CustomEnquiryResult {
  final CustomEnquiry? enquiry;

  /// How many shops it was routed to (shops selling in that category).
  final int matchedShops;

  const CustomEnquiryResult({this.enquiry, this.matchedShops = 0});
}
