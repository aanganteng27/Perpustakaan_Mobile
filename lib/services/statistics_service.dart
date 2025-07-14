import 'dart:convert';
import 'package:http/http.dart' as http;

class StatisticsService {
  static Future<Map<String, dynamic>> fetchChartData() async {
    final response = await http.get(
      Uri.parse('http://192.168.100.26:8000/api/dashboard/statistics'),
      headers: {'Accept': 'application/json'},
    );

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = json.decode(response.body);

      // ✅ Ambil labels dan values dari struktur JSON yang dikirim API
      final labels = List<String>.from(data['labels'] ?? []);
      final values = List<int>.from(data['values'] ?? []);

      return {'labels': labels, 'values': values};
    } else {
      print('❌ Gagal memuat statistik: ${response.body}');
      throw Exception('Gagal memuat data statistik');
    }
  }
}
