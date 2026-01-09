import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

/// Centralized interceptor for Dio to handle cross-cutting network concerns.
/// Currently used for unified debug logging of requests, responses, and errors.
class LoggerInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    debugPrint('API Request: ${options.method} ${options.uri}');
    if (options.queryParameters.isNotEmpty) {
      debugPrint('Query Parameters: ${options.queryParameters}');
    }
    return super.onRequest(options, handler);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    debugPrint('API Response: ${response.statusCode} for ${response.requestOptions.uri}');
    return super.onResponse(response, handler);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    debugPrint('API Error: ${err.message} [${err.requestOptions.uri}]');
    return super.onError(err, handler);
  }
}
