import 'dart:convert';
import 'package:http/http.dart' as http;

class AuthService {
  // Ganti IP backend ke IP lokal (sesuai ipconfig)
  static const String baseUrl = 'http://192.168.100.26:8000';

  static Future<Map<String, dynamic>> login(
    String email,
    String password,
  ) async {
    final url = Uri.parse('$baseUrl/api/login');

    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: json.encode({'email': email, 'password': password}),
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);

      if (data['status'] == true || data['token'] != null) {
        return {
          'success': true,
          'userId': data['user']['id'].toString(),
          'name': data['user']['name'],
          'email': data['user']['email'],
          'token': data['token'],
        };
      } else {
        return {'success': false, 'message': data['message'] ?? 'Login gagal'};
      }
    } else {
      return {
        'success': false,
        'message': 'Gagal terhubung ke server (${response.statusCode})',
      };
    }
  }
}
