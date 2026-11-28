/// Account roles the backend knows about (`role` field of the auth APIs).
class AccountRole {
  AccountRole._();

  static const String consumer = 'consumer';

  /// NOTE: the backend's value for shop owners is not documented yet; confirm
  /// with the API team (e.g. `vendor`) and change it here only.
  static const String shopkeeper = 'shopkeeper';
}

class CustomerProfile {
  final String? id;
  final String name;
  final String mobile;
  final String email;
  final String city;
  final String pincode;
  final String role;
  final String? avatarUrl;

  const CustomerProfile({
    this.id,
    required this.name,
    required this.mobile,
    this.email = '',
    this.city = '',
    this.pincode = '',
    this.role = AccountRole.consumer,
    this.avatarUrl,
  });

  bool get isShopkeeper => role == AccountRole.shopkeeper;

  CustomerProfile copyWith({
    String? name,
    String? email,
    String? city,
    String? pincode,
  }) => CustomerProfile(
    id: id,
    name: name ?? this.name,
    mobile: mobile,
    email: email ?? this.email,
    city: city ?? this.city,
    pincode: pincode ?? this.pincode,
    role: role,
    avatarUrl: avatarUrl,
  );

  Map<String, dynamic> toJson() => {
    'id': ?id,
    'name': name,
    'mobile': mobile,
    'email': email,
    'city': city,
    'pincode': pincode,
    'role': role,
    'avatarUrl': ?avatarUrl,
  };

  factory CustomerProfile.fromJson(Map<String, dynamic> json) =>
      CustomerProfile(
        id: json['id'] as String?,
        name: json['name'] as String,
        mobile: json['mobile'] as String,
        email: json['email'] as String? ?? '',
        city: json['city'] as String? ?? '',
        pincode: json['pincode'] as String? ?? '',
        role: json['role'] as String? ?? AccountRole.consumer,
        avatarUrl: json['avatarUrl'] as String?,
      );

  /// Parses the `user` object returned by the auth APIs (`phone`, not `mobile`).
  factory CustomerProfile.fromApi(Map<String, dynamic> json) => CustomerProfile(
    id: json['id']?.toString(),
    name: json['name'] as String? ?? '',
    mobile: json['phone'] as String? ?? '',
    email: json['email'] as String? ?? '',
    city: json['city'] as String? ?? '',
    pincode: json['pincode']?.toString() ?? '',
    role: json['role'] as String? ?? AccountRole.consumer,
    avatarUrl: json['avatar'] as String?,
  );
}
