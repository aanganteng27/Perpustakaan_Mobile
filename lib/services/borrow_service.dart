import 'dart:convert';
import 'package:http/http.dart' as http;

class BorrowService {
  // Ganti IP server agar bisa diakses dari Flutter Web
  static const String baseUrl = 'http://192.168.100.26:8000';

  // Fungsi untuk meminjam buku
  static Future<void> pinjamBuku({
    required int userId,
    required int bookId,
  }) async {
    final url = Uri.parse('$baseUrl/api/borrow');

    final now = DateTime.now();
    final borrowedAt = now.toIso8601String();
    final dueDate = now.add(Duration(days: 7)).toIso8601String();

    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'user_id': userId,
        'book_id': bookId,
        'borrowed_at': borrowedAt,
        'due_date': dueDate,
      }),
    );

    if (response.statusCode == 201) {
      print('✅ Berhasil meminjam buku');
      print(jsonDecode(response.body));
    } else {
      print('❌ Gagal meminjam buku');
      print('Status code: ${response.statusCode}');
      print('Response body: ${response.body}');
      throw Exception('Gagal meminjam buku');
    }
  }
}
