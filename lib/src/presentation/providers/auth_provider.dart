import 'dart:developer';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../services/api_client.dart';

class AuthProvider extends ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  String? _token;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get token => _token;

  Future<bool> login({required String email, required String password}) async {
    _setLoading(true);
    _errorMessage = null;
    try {
      final Dio dio = Dio();

      // Set header for x-www-form-urlencoded
      dio.options.headers = {
        'Content-Type': 'application/x-www-form-urlencoded',
      };

      // Prepare data in form-urlencoded format
      final Map<String, dynamic> data = {
        'username': email,
        'password': password,
      };

      final Response response = await dio.post(
        'https://flutter-amr.noviindus.in/api/Login',
        data: FormData.fromMap(data), // ensures proper encoding
      );

      final Map<String, dynamic> res = response.data as Map<String, dynamic>;
      final String? token = res['token'] as String?;

      if (token == null || token.isEmpty) {
        _errorMessage = 'Invalid credentials';
        notifyListeners();
        return false;
      }

      _token = token;
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setString('auth_token', token);

      notifyListeners();
      return true;
    } catch (e) {
      log(e.toString());
      _errorMessage = 'Login failed';
      notifyListeners();
      return false;
    } finally {
      _setLoading(false);
    }
  }

  void logout() {
    _token = null;
    notifyListeners();
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }
}
