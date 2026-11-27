/// Review state of a newly registered shop. Approval is done by the admin
/// panel (later milestone), so the app never approves a shop by itself.
enum ShopStatus {
  underReview('Under review'),
  approved('Approved'),
  rejected('Rejected');

  final String label;
  const ShopStatus(this.label);
}

/// The shopkeeper's account + shop details captured at registration.
class ShopAccount {
  final String id;

  // Owner
  final String ownerName;
  final String mobile;
  final String email;

  // Shop
  final String shopName;
  final String categoryId;
  final String categoryName;
  final String description;
  final String openHours;

  // Location & contact
  final String area;
  final String city;
  final String state;
  final String pincode;
  final String whatsapp;

  final ShopStatus status;
  final DateTime createdAt;

  const ShopAccount({
    required this.id,
    required this.ownerName,
    required this.mobile,
    this.email = '',
    required this.shopName,
    required this.categoryId,
    required this.categoryName,
    required this.description,
    this.openHours = '',
    required this.area,
    required this.city,
    required this.state,
    required this.pincode,
    required this.whatsapp,
    this.status = ShopStatus.underReview,
    required this.createdAt,
  });

  String get location => '$area, $city';

  ShopAccount copyWith({
    String? ownerName,
    String? email,
    String? shopName,
    String? categoryId,
    String? categoryName,
    String? description,
    String? openHours,
    String? area,
    String? city,
    String? state,
    String? pincode,
    String? whatsapp,
  }) {
    return ShopAccount(
      id: id,
      ownerName: ownerName ?? this.ownerName,
      mobile: mobile,
      email: email ?? this.email,
      shopName: shopName ?? this.shopName,
      categoryId: categoryId ?? this.categoryId,
      categoryName: categoryName ?? this.categoryName,
      description: description ?? this.description,
      openHours: openHours ?? this.openHours,
      area: area ?? this.area,
      city: city ?? this.city,
      state: state ?? this.state,
      pincode: pincode ?? this.pincode,
      whatsapp: whatsapp ?? this.whatsapp,
      status: status,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'ownerName': ownerName,
    'mobile': mobile,
    'email': email,
    'shopName': shopName,
    'categoryId': categoryId,
    'categoryName': categoryName,
    'description': description,
    'openHours': openHours,
    'area': area,
    'city': city,
    'state': state,
    'pincode': pincode,
    'whatsapp': whatsapp,
    'status': status.name,
    'createdAt': createdAt.toIso8601String(),
  };

  factory ShopAccount.fromJson(Map<String, dynamic> json) => ShopAccount(
    id: json['id'] as String,
    ownerName: json['ownerName'] as String? ?? '',
    mobile: json['mobile'] as String? ?? '',
    email: json['email'] as String? ?? '',
    shopName: json['shopName'] as String? ?? '',
    categoryId: json['categoryId'] as String? ?? '',
    categoryName: json['categoryName'] as String? ?? '',
    description: json['description'] as String? ?? '',
    openHours: json['openHours'] as String? ?? '',
    area: json['area'] as String? ?? '',
    city: json['city'] as String? ?? '',
    state: json['state'] as String? ?? '',
    pincode: json['pincode'] as String? ?? '',
    whatsapp: json['whatsapp'] as String? ?? '',
    status:
        ShopStatus.values.asNameMap()[json['status']] ?? ShopStatus.underReview,
    createdAt:
        DateTime.tryParse(json['createdAt'] as String? ?? '') ?? DateTime.now(),
  );
}
