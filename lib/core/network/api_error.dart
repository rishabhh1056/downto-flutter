import 'package:dio/dio.dart';

/// Error with a user-presentable message (screens show their own retry UI).
class ApiException implements Exception {
  final String message;

  /// HTTP status when the server answered (null for network / parsing errors).
  final int? statusCode;

  const ApiException(this.message, {this.statusCode});

  @override
  String toString() => message;
}

/// First human-readable message in an error body. The backend sends
/// `{success:false, message}`; validation errors also carry `errors:[{message}]`.
String? _serverMessage(Object? data) {
  if (data is! Map) return null;
  final message = data['message'];
  if (message is String && message.isNotEmpty) {
    final errors = data['errors'];
    if (errors is List && errors.isNotEmpty && errors.first is Map) {
      final detail = (errors.first as Map)['message'];
      if (detail is String && detail.isNotEmpty) return '$message: $detail';
    }
    return message;
  }
  return null;
}

/// Maps any failure (Dio / parsing) to an [ApiException] with a clear message.
ApiException apiError(Object e) {
  if (e is ApiException) return e;
  // Debug builds only: show the real cause (parsing bug / HTTP status / body)
  // instead of just the friendly message.
  assert(() {
    final status = e is DioException ? e.response?.statusCode : null;
    final body = e is DioException ? e.response?.data : null;
    // ignore: avoid_print
    print('[api] $e ${status ?? ''} ${body ?? ''}');
    return true;
  }());
  if (e is DioException) {
    final status = e.response?.statusCode;
    final message = _serverMessage(e.response?.data);
    if (status == 401) {
      return ApiException(
        'Your session has expired. Please log in again.',
        statusCode: status,
      );
    }
    if (message != null) return ApiException(message, statusCode: status);
    if (e.response == null) {
      final timedOut =
          e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.sendTimeout;
      return ApiException(
        timedOut
            ? 'The server is taking too long to respond. Please try again.'
            : 'Could not reach the server. Check your internet and try again.',
      );
    }
    if (status != null && status >= 500) {
      return ApiException(
        'Server problem ($status). Please try again in a moment.',
        statusCode: status,
      );
    }
    return ApiException('Request failed ($status).', statusCode: status);
  }
  // Not a network error: the response had an unexpected shape (a bug on one
  // side). Keep the type so it is easy to spot in a report.
  return ApiException('Unexpected data from the server (${e.runtimeType}).');
}
