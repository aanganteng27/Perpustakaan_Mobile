import 'package:flutter/material.dart';
import 'dart:convert';
import 'dart:io'; // Tetap ada untuk Mobile
import 'package:flutter/foundation.dart'; // Untuk kIsWeb
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart'; // Ditambahkan untuk persistence
import '../models/user.dart'; // Pastikan path ini benar

class AuthProvider extends ChangeNotifier {
  bool _isLoggedIn = false;
  bool get isLoggedIn => _isLoggedIn;

  String _username = '';
  String get username => _username;

  String _userId = '';
  String get userId => _userId;

  String _email = '';
  String get email => _email;

  String _token = '';
  String get token => _token;

  String _role = 'user';
  bool _isActive = false;
  String? _profilePhoto;

  // Constructor untuk auto-load data saat Provider diinisialisasi
  AuthProvider() {
    _loadAuthData();
  }

  // Getter user mengembalikan objek UserProfile lengkap
  UserProfile? get user =>
      _isLoggedIn
          ? UserProfile(
            id: _userId,
            name: _username,
            email: _email,
            memberId: '',
            role: _role,
            isActive: _isActive,
            profilePhoto: _profilePhoto,
          )
          : null;

  // Endpoint Backend
  static const String _baseUrl = 'http://192.168.100.26:8000/api';

  // Fungsi untuk memuat data dari SharedPreferences (Persistence)
  Future<void> _loadAuthData() async {
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString('token') ?? '';
    if (_token.isNotEmpty) {
      _isLoggedIn = true;
      _userId = prefs.getString('userId') ?? '';
      _username = prefs.getString('username') ?? '';
      _email = prefs.getString('email') ?? '';
      _role = prefs.getString('role') ?? 'user';
      _isActive = prefs.getBool('isActive') ?? false;
      _profilePhoto = prefs.getString('profilePhoto');
      notifyListeners();
      debugPrint('--- AUTH: Data dimuat ulang dari Storage ---');
    }
  }

  // Login Function
  Future<void> login(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/login'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({'email': email, 'password': password}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        _isLoggedIn = true;
        _email = data['user']['email'] ?? email;
        _username = data['user']['name'] ?? data['user']['username'] ?? '';
        _userId = data['user']['id']?.toString() ?? '';
        _token = data['access_token'] ?? '';
        _role = data['user']['role'] ?? 'user';

        final activeStatus = data['user']['is_active'];
        _isActive = (activeStatus == 1 || activeStatus == true);
        _profilePhoto = data['user']['profile_photo']?.toString();

        // Simpan ke storage permanen
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('token', _token);
        await prefs.setString('userId', _userId);
        await prefs.setString('username', _username);
        await prefs.setString('email', _email);
        await prefs.setString('role', _role);
        await prefs.setBool('isActive', _isActive);
        if (_profilePhoto != null) {
          await prefs.setString('profilePhoto', _profilePhoto!);
        }

        notifyListeners();
      } else {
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

  /// Upload Foto Profil (Support Mobile & Web)
  Future<bool> uploadProfilePhoto(dynamic imageInput) async {
    try {
      var request = http.MultipartRequest(
        'POST',
        Uri.parse('$_baseUrl/user/update-photo'),
      );

      request.headers.addAll({
        'Authorization': 'Bearer $_token',
        'Accept': 'application/json',
      });

      if (kIsWeb) {
        if (imageInput is Uint8List) {
          request.files.add(
            http.MultipartFile.fromBytes(
              'photo',
              imageInput,
              filename:
                  'profile_web_${DateTime.now().millisecondsSinceEpoch}.jpg',
            ),
          );
        } else {
          debugPrint('Error: Di Web, input harus berupa Uint8List (Bytes)');
          return false;
        }
      } else {
        if (imageInput is File) {
          request.files.add(
            await http.MultipartFile.fromPath('photo', imageInput.path),
          );
        } else {
          debugPrint('Error: Di Mobile, input harus berupa File');
          return false;
        }
      }

      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        // Update URL foto baru dari Backend
        _profilePhoto = data['user']['profile_photo']?.toString();

        // Update di storage permanen supaya tidak hilang saat reload
        if (_profilePhoto != null) {
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString(
            'profile_photo_cached',
            _profilePhoto!,
          ); // Cache tambahan jika perlu
          await prefs.setString('profilePhoto', _profilePhoto!);
        }

        notifyListeners();
        return true;
      } else {
        debugPrint('Upload gagal: ${response.statusCode} ${response.body}');
        return false;
      }
    } catch (e) {
      debugPrint('Error saat upload foto: $e');
      return false;
    }
  }

  void logout() {
    _reset();
  }

  void _reset() async {
    _isLoggedIn = false;
    _username = '';
    _email = '';
    _userId = '';
    _token = '';
    _role = 'user';
    _isActive = false;
    _profilePhoto = null;

    // Bersihkan storage permanen saat logout
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();

    notifyListeners();
  }
}
