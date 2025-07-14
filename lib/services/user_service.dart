import 'dart:convert';
import 'package:http/http.dart' as http;

class UserService {
  static const String baseUrl = 'http://192.168.100.26:8000';

  static Future<Map<String, String>> getUser(String userId) async {
    final response = await http.get(Uri.parse('$baseUrl/api/users/$userId'));

    if (response.statusCode == 200) {
      final json = jsonDecode(response.body);
      final data = json['data'];

      return {
        'name': data['name'] ?? '',
        'email': data['email'] ?? '',
        'memberId': data['id'].toString(),
        'Indonesia': 'Indonesia',
        'International Women University': 'IWU',
      };
    } else {
      throw Exception('Gagal mengambil data user');
    }
  }
}
