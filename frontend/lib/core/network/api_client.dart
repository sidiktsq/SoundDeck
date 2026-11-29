import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../constants/api_constants.dart';

class ApiClient {
  static final ApiClient _instance = ApiClient._internal();
  factory ApiClient() => _instance;

  late final Dio dio;
  String? _token;

  ApiClient._internal() {
    // Select base URL based on platform
    String base = ApiConstants.baseUrl;
    if (kIsWeb || Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
      base = ApiConstants.desktopBaseUrl;
    }

    dio = Dio(BaseOptions(
      baseUrl: base,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 30),
      headers: {
        'Accept': 'application/json',
      },
    ));

    dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        if (_token != null) {
          options.headers['Authorization'] = 'Bearer $_token';
        }
        return handler.next(options);
      },
      onError: (DioException e, handler) {
        debugPrint('[API Error] ${e.response?.statusCode}: ${e.response?.data}');
        return handler.next(e);
      },
    ));

    _loadTokenFromPrefs();
  }

  void setBaseUrl(String newUrl) {
    dio.options.baseUrl = newUrl;
  }

  Future<void> _loadTokenFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString('auth_token');
  }

  void setToken(String? token) {
    _token = token;
  }

  String? get token => _token;
}
