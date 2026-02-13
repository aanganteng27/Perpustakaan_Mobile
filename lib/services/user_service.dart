import 'dart:convert';
import 'package:http/http.dart' as http;

class UserService {
  static const String baseUrl = 'http://192.168.100.26:8000';

  static Future<Map<String, String>> getUser(String userId) async {
    final response = await http.get(Uri.parse('$baseUrl/api/users/$userId'));

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body); // langsung user object
      return {
        'name': data['name'] ?? '',
        'email': data['email'] ?? '',
        'memberId': data['id'].toString(),
        'country': 'Indonesia', // konsisten dengan dashboard_screen
        'institution': 'International Women University',
      };
    } else {
      throw Exception('Gagal mengambil data user');
    }
  }
}
