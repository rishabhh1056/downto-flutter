import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nukkad_mart/consumer/features/auth/presentation/providers/auth_provider.dart';
import 'package:nukkad_mart/consumer/features/profile/domain/customer_profile.dart';

/// The signed-in customer's profile (comes from the auth session).
class ProfileNotifier extends AsyncNotifier<CustomerProfile> {
  @override
  Future<CustomerProfile> build() async {
    final user = ref.watch(authProvider.select((s) => s.user));
    if (user == null) throw StateError('Not signed in');
    return user;
  }

  Future<void> save(CustomerProfile profile) =>
      ref.read(authProvider.notifier).updateProfile(profile);
}

final profileProvider = AsyncNotifierProvider<ProfileNotifier, CustomerProfile>(
  ProfileNotifier.new,
);
