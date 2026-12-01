import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Roles a phone number can have. The same number can be a consumer AND a
/// shopkeeper: the backend keeps one user per (phone, role) and issues one
/// token per role.
class SessionRole {
  SessionRole._();

  static const String consumer = 'consumer';
  static const String shopkeeper = 'shopkeeper';
}

/// Bumped after any login / logout / role-session change so state that depends
/// on the session (e.g. the shop account) reloads itself.
class SessionEpoch extends Notifier<int> {
  @override
  int build() => 0;

  void bump() => state++;
}

final sessionEpochProvider = NotifierProvider<SessionEpoch, int>(
  SessionEpoch.new,
);

/// Set by the HTTP layer when the server rejects the token of [role] (401),
/// so the auth layer can end that session and send the user to log in again.
class SessionExpiry extends Notifier<({String role, int count})?> {
  @override
  ({String role, int count})? build() => null;

  void expire(String role) =>
      state = (role: role, count: (state?.count ?? 0) + 1);
}

final sessionExpiryProvider =
    NotifierProvider<SessionExpiry, ({String role, int count})?>(
      SessionExpiry.new,
    );

/// Bumped when a session ends abnormally (token rejected) so the router
/// re-runs its access rules and moves the user off screens they can no
/// longer use. Normal login / logout navigate explicitly instead.
class SessionReset extends Notifier<int> {
  @override
  int build() => 0;

  void bump() => state++;
}

final sessionResetProvider = NotifierProvider<SessionReset, int>(
  SessionReset.new,
);
