import 'package:dio/dio.dart';
import 'package:egypto/core/networking/api_constants.dart';
import 'package:flutter/foundation.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';

class DioFactory {
  DioFactory._();

  static Dio createDio() {
    final dio = _createBaseDio();

    dio.interceptors.add(
      PrettyDioLogger(
        request: true,
        requestHeader: false,
        requestBody: false,
        responseHeader: false,
        responseBody: false,
        error: true,
      ),
    );

    return dio;
  }

  static Dio createRefreshDio() {
    final dio = _createBaseDio();
    //ابقى امسح الترو منهم
    dio.interceptors.add(
      PrettyDioLogger(
        request: true,
        requestHeader: false,
        requestBody: false,
        responseHeader: false,
        responseBody: false,
        error: true,
      ),
    );

    return dio;
  }

  static Dio createNominatimDio() {
    final contactUrl = Uri.parse(ApiConstants.baseUrl).origin;
    return Dio(
      BaseOptions(
        baseUrl: 'https://nominatim.openstreetmap.org/',
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 10),
        sendTimeout: const Duration(seconds: 10),
        headers: {'User-Agent': 'Egypto Flutter app (+$contactUrl)'},
      ),
    );
  }

  static Dio _createBaseDio() {
    final baseUrl = ApiConstants.baseUrl;
    if (kDebugMode) {
      debugPrint('[API] Effective base URL: $baseUrl');
    }
    return Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        sendTimeout: const Duration(seconds: 30),
      ),
    );
  }
}
