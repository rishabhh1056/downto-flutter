import 'package:nukkad_mart/core/theme/shop_theme.dart';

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
  final String gstNumber;

  /// Shop brand colour `#RRGGBB` (card / shop page theme) and logo URL.
  final String colorHex;
  final String logoUrl;

  /// Shop banner image (`detailimage`) and social links shown to customers.
  final String bannerUrl;
  final String website;
  final String instagram;
  final String? aadharCardPath;
  final String? panCardPath;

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
    this.gstNumber = '',
    this.colorHex = '',
    this.logoUrl = '',
    this.bannerUrl = '',
    this.website = '',
    this.instagram = '',
    this.aadharCardPath,
    this.panCardPath,
    this.status = ShopStatus.underReview,
    required this.createdAt,
  });

  String get location => '$area, $city';

  ShopAccount copyWith({
    String? id,
    ShopStatus? status,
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
    String? gstNumber,
    String? colorHex,
    String? logoUrl,
    String? bannerUrl,
    String? website,
    String? instagram,
  }) {
    return ShopAccount(
      id: id ?? this.id,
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
      gstNumber: gstNumber ?? this.gstNumber,
      colorHex: colorHex ?? this.colorHex,
      logoUrl: logoUrl ?? this.logoUrl,
      bannerUrl: bannerUrl ?? this.bannerUrl,
      website: website ?? this.website,
      instagram: instagram ?? this.instagram,
      aadharCardPath: aadharCardPath,
      panCardPath: panCardPath,
      status: status ?? this.status,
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
    'gstNumber': gstNumber,
    'colorHex': colorHex,
    'logoUrl': logoUrl,
    'bannerUrl': bannerUrl,
    'website': website,
    'instagram': instagram,
    'aadharCardPath': aadharCardPath,
    'panCardPath': panCardPath,
    'status': status.name,
    'createdAt': createdAt.toIso8601String(),
  };

  /// Builds the account from `GET /auth/me` data: `{user, shop}`.
  /// Returns null when the user has no shop yet.
  static ShopAccount? fromMe(Map<String, dynamic> data) {
    final shop = data['shop'];
    if (shop is! Map) return null;
    final user = data['user'] is Map
        ? Map<String, dynamic>.from(data['user'] as Map)
        : const <String, dynamic>{};
    String s(Object? v) => v?.toString() ?? '';
    Map<String, dynamic> m(Object? v) =>
        v is Map ? Map<String, dynamic>.from(v) : const {};

    final address = m(shop['address']);
    final category = m(shop['category']);
    final phone = s(user['phone']);
    final whatsapp = s(shop['whatsAppNumber']);
    final hours = shop['openingHours'];
    final status = switch (s(shop['status'])) {
      'active' || 'approved' => ShopStatus.approved,
      'rejected' || 'blocked' || 'inactive' => ShopStatus.rejected,
      _ => ShopStatus.underReview,
    };
    return ShopAccount(
      id: s(shop['_id']),
      ownerName: s(user['name']),
      mobile: phone,
      email: s(shop['email']).isNotEmpty ? s(shop['email']) : s(user['email']),
      shopName: s(shop['name']),
      categoryId: s(category['_id']),
      categoryName: s(category['name']),
      description: s(shop['description']),
      openHours: hours is String
          ? hours
          : [
              if (m(hours)['open'] != null && m(hours)['close'] != null)
                '${m(hours)['open']} – ${m(hours)['close']}',
            ].join(),
      area: s(address['area']),
      city: s(address['city']),
      state: s(address['state']),
      pincode: s(address['pincode']),
      whatsapp: whatsapp.isNotEmpty ? whatsapp : phone,
      gstNumber: s(shop['gstNumber']),
      colorHex: ShopTheme.normalize(s(shop['color'])) ?? '',
      logoUrl: s(shop['image']).startsWith('http') ? s(shop['image']) : '',
      bannerUrl:
          [
            for (final k in ['detailimage', 'detailImage', 'bannerImage'])
              if (s(shop[k]).startsWith('http')) s(shop[k]),
          ].firstOrNull ??
          '',
      website: s(shop['website']),
      instagram: s(shop['instagram']),
      status: status,
      createdAt: DateTime.tryParse(s(shop['createdAt'])) ?? DateTime.now(),
    );
  }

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
    gstNumber: json['gstNumber'] as String? ?? '',
    colorHex: json['colorHex'] as String? ?? '',
    logoUrl: json['logoUrl'] as String? ?? '',
    bannerUrl: json['bannerUrl'] as String? ?? '',
    website: json['website'] as String? ?? '',
    instagram: json['instagram'] as String? ?? '',
    aadharCardPath: json['aadharCardPath'] as String?,
    panCardPath: json['panCardPath'] as String?,
    status:
        ShopStatus.values.asNameMap()[json['status']] ?? ShopStatus.underReview,
    createdAt:
        DateTime.tryParse(json['createdAt'] as String? ?? '') ?? DateTime.now(),
  );
}
