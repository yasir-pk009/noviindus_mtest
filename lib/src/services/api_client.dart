import 'dart:developer';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ApiClient {
  ApiClient._internal()
    : _dio = Dio(
        BaseOptions(
          baseUrl: 'https://flutter-amr.noviindus.in/api/',
          connectTimeout: const Duration(seconds: 20),
          receiveTimeout: const Duration(seconds: 20),
        ),
      ) {
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (
          RequestOptions options,
          RequestInterceptorHandler handler,
        ) async {
          final SharedPreferences prefs = await SharedPreferences.getInstance();
          final String? token = prefs.getString('auth_token');
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
      ),
    );
    if (kDebugMode) {
      _dio.interceptors.add(
        LogInterceptor(
          request: true,
          requestHeader: true,
          requestBody: true,
          responseHeader: true,
          responseBody: true,
          error: true,
          logPrint: (Object obj) => debugPrint(obj.toString()),
        ),
      );
    }
  }

  static final ApiClient instance = ApiClient._internal();

  final Dio _dio;

  Future<Map<String, dynamic>> get(
    String path, {
    Map<String, dynamic>? query,
  }) async {
    final Response<dynamic> res = await _dio.get<dynamic>(
      path,
      queryParameters: query,
    );
    return _asMap(res.data);
  }

  Future<Map<String, dynamic>> postForm(
    String path,
    Map<String, dynamic> form,
  ) async {
    log(form.toString());

    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? token = prefs.getString('auth_token');

    log("token $token");

    final url = "https://flutter-amr.noviindus.in/api/$path";
    log("url $url");

    final Response<dynamic> res = await _dio.post<dynamic>(
      "https://flutter-amr.noviindus.in/api/$path",
      data: form,
      options: Options(
        headers: {
          "Content-Type": "application/x-www-form-urlencoded",
          if (token != null && token.isNotEmpty)
            'Authorization': 'Bearer $token',
        },
      ),
    );

    return _asMap(res.data);
  }

  Future<Map<String, dynamic>> postUrlEncoded(
    String path,
    Map<String, dynamic> form,
  ) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? token = prefs.getString('auth_token');
    final Map<String, dynamic> payload = <String, dynamic>{
      ...form,
      if (token != null && token.isNotEmpty) 'token': token,
    };
    final Response<dynamic> res = await _dio.post<dynamic>(
      path,
      data: payload,
      options: Options(contentType: Headers.formUrlEncodedContentType),
    );
    return _asMap(res.data);
  }

  Map<String, dynamic> _asMap(dynamic data) {
    if (data is Map<String, dynamic>) {
      return data;
    }
    if (data is Map) {
      return Map<String, dynamic>.from(data);
    }
    return <String, dynamic>{};
  }
}
