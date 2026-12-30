import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../utils/shared_preferences_helper.dart';
import 'api_exception.dart';

class ApiInterceptor extends Interceptor {
  static VoidCallback? onSessionExpired;
  static bool _isHandlingUnauthorized = false;

  static void resetSessionGuard() {
    _isHandlingUnauthorized = false;
  }

  static bool _isPublicAuthPath(String path) {
    return path == '/api/provider/login' ||
        path == '/api/provider/signup' ||
        path.endsWith('/api/provider/login') ||
        path.endsWith('/api/provider/signup');
  }

  static const Set<String> _sensitiveKeys = {
    'password',
    'confirmPassword',
    'token',
    'accessToken',
    'refreshToken',
  };

  /// Recursively redacts sensitive fields (`password`, `token`, etc.) before logging.
  static dynamic sanitizeForLog(dynamic data) {
    if (data is Map) {
      final masked = <String, dynamic>{};
      data.forEach((key, value) {
        final keyStr = key.toString();
        if (_sensitiveKeys.contains(keyStr)) {
          masked[keyStr] = '[REDACTED]';
        } else {
          masked[keyStr] = sanitizeForLog(value);
        }
      });
      return masked;
    }
    if (data is List) {
      return data.map(sanitizeForLog).toList();
    }
    return data;
  }

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    final path = options.uri.path.isNotEmpty ? options.uri.path : options.path;
    final isPublic = _isPublicAuthPath(path);

    // Ensure public auth routes never carry stale Authorization headers;
    // inject Authorization header for all protected endpoints.
    if (isPublic) {
      options.headers.remove('Authorization');
    } else if (!options.headers.containsKey('Authorization')) {
      final token = await SharedPreferencesHelper.getToken();
      if (token != null && token.isNotEmpty) {
        options.headers['Authorization'] = 'Bearer $token';
      } else {
        handler.reject(
          DioException(
            requestOptions: options,
            error: ApiException('Not authorized, no token provided', 401),
            type: DioExceptionType.badResponse,
            response: Response(
              requestOptions: options,
              statusCode: 401,
              statusMessage: 'Not authorized, no token provided',
              data: {
                'success': false,
                'message': 'Not authorized, no token provided',
              },
            ),
          ),
        );
        return;
      }
    }

    // Default headers
    if (options.data is! FormData) {
      options.headers['Content-Type'] = 'application/json';
    }
    options.headers['Accept'] = 'application/json';

    if (kDebugMode) {
      // Redact sensitive authorization token
      final sanitizedHeaders = Map<String, dynamic>.from(options.headers);
      if (sanitizedHeaders.containsKey('Authorization')) {
        sanitizedHeaders['Authorization'] = 'Bearer [REDACTED]';
      }

      final sanitizedBody = sanitizeForLog(options.data);

      debugPrint('--- API REQUEST ---');
      debugPrint('HTTP Method: ${options.method}');
      debugPrint('Request URL: ${options.uri}');
      debugPrint('Headers: $sanitizedHeaders');
      debugPrint('Request Body: $sanitizedBody');
    }

    super.onRequest(options, handler);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    if (kDebugMode) {
      debugPrint('--- API RESPONSE ---');
      debugPrint('HTTP Method: ${response.requestOptions.method}');
      debugPrint('Request URL: ${response.requestOptions.uri}');
      debugPrint('Status Code: ${response.statusCode}');
      debugPrint('Response Body: ${sanitizeForLog(response.data)}');
    }

    super.onResponse(response, handler);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    final status = err.response?.statusCode;
    final path = err.requestOptions.uri.path.isNotEmpty
        ? err.requestOptions.uri.path
        : err.requestOptions.path;
    final isPublic = _isPublicAuthPath(path);

    if (!isPublic && status == 401) {
      debugPrint(
        '[ApiInterceptor] 401 Unauthorized on ${err.requestOptions.uri}. Session expired or invalid.',
      );
      final hadToken =
          err.requestOptions.headers.containsKey('Authorization');
      if (hadToken && !_isHandlingUnauthorized) {
        _isHandlingUnauthorized = true;
        await SharedPreferencesHelper.removeToken();
        onSessionExpired?.call();
        Future<void>.delayed(
          const Duration(seconds: 2),
          () => _isHandlingUnauthorized = false,
        );
      }
    } else if (status == 403) {
      debugPrint(
        '[ApiInterceptor] 403 Forbidden on ${err.requestOptions.uri}. Pending approval or unauthorized.',
      );
    }

    if (kDebugMode) {
      debugPrint('--- API ERROR ---');
      debugPrint('HTTP Method: ${err.requestOptions.method}');
      debugPrint('Request URL: ${err.requestOptions.uri}');
      debugPrint('Status Code: $status');
      debugPrint('Response Body: ${sanitizeForLog(err.response?.data)}');
    }

    super.onError(err, handler);
  }
}
