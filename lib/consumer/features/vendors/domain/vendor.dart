class Vendor {
  final String id;
  final String shopName;
  final String? logoUrl;

  /// Shop brand colour (`#RRGGBB`) chosen by the shopkeeper; null = default look.
  final String? colorHex;
  final String bannerUrl;

  /// All banner images of the shop (cover first). Empty when the shop only has
  /// [bannerUrl] (e.g. mock data).
  final List<String> bannerUrls;
  final String description;
  final String categoryId;
  final String categoryName;

  /// Subcategories the shop deals in (e.g. Mobiles, Audio). Used to list
  /// shops for a subcategory and to group the shop's products.
  final List<String> subcategoryIds;

  /// Street / building part of the address (area, city, state are separate).
  final String addressLine;
  final String area;
  final String city;
  final String state;
  final String pincode;

  /// Contact numbers come from vendor data only (never hard-coded in services).
  final String phone;
  final String whatsapp;
  final double rating;
  final int yearsInBusiness;
  final bool isVerified;
  final bool isFeatured;
  final String openHours;

  /// Optional online presence; buttons are shown only when present.
  final String? website;
  final String? instagram; // handle without '@'

  /// Distance from the customer, filled by the backend once location is
  /// available. null = unknown (not shown).
  final double? distanceKm;

  /// Shop coordinates when the backend sends them (else the address is
  /// geocoded on the device to measure the distance).
  final double? latitude;
  final double? longitude;

  const Vendor({
    required this.id,
    required this.shopName,
    this.logoUrl,
    this.colorHex,
    required this.bannerUrl,
    this.bannerUrls = const [],
    required this.description,
    required this.categoryId,
    required this.categoryName,
    this.subcategoryIds = const [],
    this.addressLine = '',
    required this.area,
    required this.city,
    required this.state,
    this.pincode = '',
    required this.phone,
    required this.whatsapp,
    this.rating = 0,
    this.yearsInBusiness = 0,
    this.isVerified = false,
    this.isFeatured = false,
    this.openHours = '',
    this.website,
    this.instagram,
    this.distanceKm,
    this.latitude,
    this.longitude,
  });

  /// Banner images to show on the shop page (at least the cover, if any).
  List<String> get banners => bannerUrls.isNotEmpty
      ? bannerUrls
      : [if (bannerUrl.isNotEmpty) bannerUrl];

  String get location => '$area, $city';

  /// Full postal address, e.g. "Shop 12, MI Road, Malviya Nagar, Jaipur, Rajasthan 302017".
  String get fullAddress {
    final parts = [
      addressLine,
      area,
      city,
    ].where((p) => p.isNotEmpty).join(', ');
    final tail = [state, pincode].where((p) => p.isNotEmpty).join(' ');
    return tail.isEmpty ? parts : '$parts, $tail';
  }

  /// Text used to find the shop on a map.
  String get mapQuery => '$shopName, $fullAddress';
}
