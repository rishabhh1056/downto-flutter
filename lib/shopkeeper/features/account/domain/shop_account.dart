import 'package:nukkad_mart/core/theme/shop_theme.dart';
import 'package:nukkad_mart/core/utils/image_urls.dart';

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

  /// Optional identity numbers: PAN and / or Voter ID (EPIC). Either one (or
  /// none) may be given; fixed once registered.
  final String panNumber;
  final String epicNumber;

  /// Where the shop is (for customers' directions); null = not set.
  final double? latitude;
  final double? longitude;

  /// Shop brand colour `#RRGGBB` (card / shop page theme) and logo URL.
  final String colorHex;
  final String logoUrl;

  /// Shop banner image (`detailimage`) and social links shown to customers.
  final String bannerUrl;

  /// All banner images of the shop (the first one is [bannerUrl]).
  final List<String> bannerUrls;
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
    this.panNumber = '',
    this.epicNumber = '',
    this.latitude,
    this.longitude,
    this.colorHex = '',
    this.logoUrl = '',
    this.bannerUrl = '',
    this.bannerUrls = const [],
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
    String? panNumber,
    String? epicNumber,
    double? latitude,
    double? longitude,
    String? colorHex,
    String? logoUrl,
    String? bannerUrl,
    List<String>? bannerUrls,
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
      panNumber: panNumber ?? this.panNumber,
      epicNumber: epicNumber ?? this.epicNumber,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      colorHex: colorHex ?? this.colorHex,
      logoUrl: logoUrl ?? this.logoUrl,
      bannerUrl: bannerUrl ?? this.bannerUrl,
      bannerUrls: bannerUrls ?? this.bannerUrls,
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
    'panNumber': panNumber,
    'epicNumber': epicNumber,
    'latitude': latitude,
    'longitude': longitude,
    'colorHex': colorHex,
    'logoUrl': logoUrl,
    'bannerUrl': bannerUrl,
    'bannerUrls': bannerUrls,
    'website': website,
    'instagram': instagram,
    'aadharCardPath': aadharCardPath,
    'panCardPath': panCardPath,
    'status': status.name,
    'createdAt': createdAt.toIso8601String(),
  };

  static double? _num(Object? v) =>
      v is num ? v.toDouble() : double.tryParse(v?.toString() ?? '');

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
    final banners = parseImageUrls(
      Map<String, dynamic>.from(shop),
      shopBannerKeys,
    );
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
      panNumber: s(shop['panNumber']),
      epicNumber: s(shop['epicNumber']),
      latitude: _num(shop['latitude']),
      longitude: _num(shop['longitude']),
      colorHex: ShopTheme.normalize(s(shop['color'])) ?? '',
      logoUrl: s(shop['image']).startsWith('http') ? s(shop['image']) : '',
      bannerUrl: banners.firstOrNull ?? '',
      bannerUrls: banners,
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
    panNumber: json['panNumber'] as String? ?? '',
    epicNumber: json['epicNumber'] as String? ?? '',
    latitude: (json['latitude'] as num?)?.toDouble(),
    longitude: (json['longitude'] as num?)?.toDouble(),
    colorHex: json['colorHex'] as String? ?? '',
    logoUrl: json['logoUrl'] as String? ?? '',
    bannerUrl: json['bannerUrl'] as String? ?? '',
    bannerUrls: [
      for (final u in (json['bannerUrls'] as List? ?? const []))
        if (u is String) u,
    ],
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

/// How many banner images a shop can have / one upload may carry. The backend
/// takes up to 10 repeated `detailimage` files per request (checked live: 10
/// pass, 11 answer "400 Unexpected file field"); the app keeps one below that
/// so the shop page stays quick to swipe through.
const kMaxShopBanners = 5;
