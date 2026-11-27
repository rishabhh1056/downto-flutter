import 'dart:convert';

import 'package:nukkad_mart/consumer/features/profile/domain/customer_profile.dart';
import 'package:nukkad_mart/core/storage/preferences_provider.dart';

const testCustomer = CustomerProfile(
  name: 'Rohit Sharma',
  mobile: '9876500000',
  email: 'rohit.sharma@example.com',
  city: 'Jaipur',
  pincode: '302001',
);

/// SharedPreferences values for a signed-in customer (skips the OTP flow).
Map<String, Object> signedInPrefs([Map<String, Object> extra = const {}]) => {
  PrefKeys.customerAccounts: jsonEncode({
    testCustomer.mobile: testCustomer.toJson(),
  }),
  PrefKeys.customerSession: testCustomer.mobile,
  ...extra,
};
