class CustomerProfile {
  final String name;
  final String mobile;
  final String email;
  final String city;
  final String pincode;
  final String? avatarUrl;

  const CustomerProfile({
    required this.name,
    required this.mobile,
    this.email = '',
    this.city = '',
    this.pincode = '',
    this.avatarUrl,
  });

  CustomerProfile copyWith({
    String? name,
    String? email,
    String? city,
    String? pincode,
  }) => CustomerProfile(
    name: name ?? this.name,
    mobile: mobile,
    email: email ?? this.email,
    city: city ?? this.city,
    pincode: pincode ?? this.pincode,
    avatarUrl: avatarUrl,
  );

  Map<String, dynamic> toJson() => {
    'name': name,
    'mobile': mobile,
    'email': email,
    'city': city,
    'pincode': pincode,
    'avatarUrl': ?avatarUrl,
  };

  factory CustomerProfile.fromJson(Map<String, dynamic> json) =>
      CustomerProfile(
        name: json['name'] as String,
        mobile: json['mobile'] as String,
        email: json['email'] as String? ?? '',
        city: json['city'] as String? ?? '',
        pincode: json['pincode'] as String? ?? '',
        avatarUrl: json['avatarUrl'] as String?,
      );
}
