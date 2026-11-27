import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nukkad_mart/core/constants/app_constants.dart';

/// Shared Dio client for future API repositories.
///
/// No endpoints are defined yet: API repositories will be added (next to the
/// mock repositories, behind the same interfaces) once API documentation is
/// available. Auth headers / interceptors will be attached here.
final dioProvider = Provider<Dio>((ref) {
  return Dio(
    BaseOptions(
      baseUrl: AppConfig.apiBaseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 20),
      headers: const {'Accept': 'application/json'},
    ),
  );
});
