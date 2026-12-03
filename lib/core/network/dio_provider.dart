import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nukkad_mart/core/constants/app_constants.dart';
import 'package:nukkad_mart/core/session/session_providers.dart';
import 'package:nukkad_mart/core/storage/preferences_provider.dart';

/// Marks a request that carries the signed-in user's token, so a 401 on it
/// means "your session expired" (a 401 on send/verify OTP does not).
const _sessionRoleKey = 'sessionRole';

/// Shared Dio client for API repositories.
///
/// A number can be a consumer and a shopkeeper at once, with one token per
/// role. The token sent is the one of the ACTIVE role (set by the router
/// from the screen the user is on), unless a call sets its own
/// `Authorization` header (e.g. register uses the short-lived OTP token).
final dioProvider = Provider<Dio>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  final dio = Dio(
    BaseOptions(
      baseUrl: AppConfig.apiBaseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 20),
      headers: const {'Accept': 'application/json'},
    ),
  );
  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) {
        // Shop registration is a public call; a stale token must not break it.
        if (options.path == '/auth/register-shopkeeper') {
          options.headers.remove('Authorization');
        } else if (!options.headers.containsKey('Authorization')) {
          final role = prefs.getString(PrefKeys.activeRole);
          final isShop = role == SessionRole.shopkeeper;
          var token = prefs.getString(
            isShop ? PrefKeys.shopkeeperToken : PrefKeys.authToken,
          );
          // The category list is needed before a shopkeeper has a session of
          // their own (shop registration): any valid token of this device
          // will do for that read-only call.
          var usedRole = isShop;
          if (token == null &&
              options.method == 'GET' &&
              options.path.startsWith('/categories')) {
            token = prefs.getString(
              isShop ? PrefKeys.authToken : PrefKeys.shopkeeperToken,
            );
            usedRole = !isShop;
          }
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
            options.extra[_sessionRoleKey] = usedRole
                ? SessionRole.shopkeeper
                : SessionRole.consumer;
          }
        }
        handler.next(options);
      },
      onError: (error, handler) {
        final role = error.requestOptions.extra[_sessionRoleKey] as String?;
        if (error.response?.statusCode == 401 && role != null) {
          // The server no longer accepts this token (expired / user removed).
          ref.read(sessionExpiryProvider.notifier).expire(role);
        }
        handler.next(error);
      },
    ),
  );
  return dio;
});
