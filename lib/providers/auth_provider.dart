import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

class AuthProvider extends ChangeNotifier {
  bool _isLoggedIn = false;
  bool get isLoggedIn => _isLoggedIn;

  String _username = '';
  String get username => _username;

  String _userId = '';
  String get userId => _userId;

  String _token = '';
  String get token => _token;

  Map<String, String> get user => {
    'id': _userId,
    'username': _username,
    'token': _token,
  };

  // Pakai IP LAN agar bisa diakses Flutter Web (bukan 127.0.0.1)
  static const String _baseUrl = 'http://192.168.100.26:8000';

  Future<void> login(String username, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/login'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json', // ✅ Tambahan penting untuk Laravel
        },
        body: jsonEncode({'username': username, 'password': password}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        _isLoggedIn = true;
        _username = data['username'] ?? username;
        _userId = data['id']?.toString() ?? '';
        _token = data['token'] ?? '';

        notifyListeners();
      } else {
        // Print response untuk debugging jika error
        debugPrint('Login gagal: ${response.statusCode} ${response.body}');
        _reset();
        throw Exception('Login gagal: ${response.body}');
      }
    } catch (e) {
      debugPrint('Koneksi error saat login: $e');
      _reset();
      rethrow;
    }
  }

  void logout() {
    _reset();
  }

  void _reset() {
    _isLoggedIn = false;
    _username = '';
    _userId = '';
    _token = '';
    notifyListeners();
  }
}
