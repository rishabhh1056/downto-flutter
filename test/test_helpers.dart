import 'dart:convert';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:nukkad_mart/consumer/features/categories/data/category_repository.dart';
import 'package:nukkad_mart/consumer/features/categories/presentation/providers/category_providers.dart';
import 'package:nukkad_mart/consumer/features/vendors/data/vendor_repository.dart';
import 'package:nukkad_mart/consumer/features/vendors/presentation/providers/vendor_providers.dart';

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

/// Offline mock repositories so widget tests never hit the live API.
List<Override> mockRepoOverrides() => [
  categoryRepositoryProvider.overrideWith(
    (ref) => const MockCategoryRepository(),
  ),
  vendorRepositoryProvider.overrideWith((ref) => const MockVendorRepository()),
];
