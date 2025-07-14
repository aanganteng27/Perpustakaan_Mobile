import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/borrow_history.dart';

class LoanService {
  static const String baseUrl = 'http://192.168.100.26:8000/api';

  // ✅ Meminjam buku
  static Future<BorrowHistory> createLoan(String bookId, String userId) async {
    final url = Uri.parse('$baseUrl/borrow');

    final now = DateTime.now();
    final borrowedAt = now.toIso8601String();
    final dueDate = now.add(const Duration(days: 7)).toIso8601String();

    final bodyData = {
      'book_id': bookId,
      'user_id': userId,
      'borrowed_at': borrowedAt,
      'due_date': dueDate,
    };

    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(bodyData),
    );

    print('📤 POST to $url');
    print('📦 Payload: $bodyData');
    print('🔁 Status Code: ${response.statusCode}');
    print('📥 Response Body: ${response.body}');

    try {
      final json = jsonDecode(response.body);
      if (response.statusCode == 200 || response.statusCode == 201) {
        return BorrowHistory.fromJson(json['data']);
      } else {
        throw Exception('Gagal meminjam buku: ${json['message'] ?? 'Unknown error'}');
      }
    } catch (e) {
      throw Exception('Gagal meminjam buku: Format response tidak valid.');
    }
  }

  // ✅ Mengembalikan buku
  static Future<void> returnBook(String loanId) async {
    final url = Uri.parse('$baseUrl/borrow/$loanId');

    final response = await http.put(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'returned': true}),
    );

    print('📤 PUT to $url');
    print('🔁 Status Code: ${response.statusCode}');
    print('📥 Response Body: ${response.body}');

    if (response.statusCode != 200) {
      throw Exception('Gagal mengembalikan buku');
    }
  }

  // ✅ Melaporkan buku hilang
  static Future<void> reportLost(String loanId) async {
    final url = Uri.parse('$baseUrl/borrow/$loanId/lost');

    final response = await http.put(
      url,
      headers: {'Content-Type': 'application/json'},
    );

    print('📤 PUT to $url');
    print('🔁 Status Code: ${response.statusCode}');
    print('📥 Response Body: ${response.body}');

    if (response.statusCode != 200) {
      try {
        final json = jsonDecode(response.body);
        throw Exception('Gagal melaporkan buku hilang: ${json['message']}');
      } catch (e) {
        throw Exception('Gagal melaporkan buku hilang: Format response tidak valid.');
      }
    }
  }

  // ✅ Daftar buku yang dipinjam
  static Future<List<BorrowHistory>> fetchBorrowedBooks(String userId) async {
    final url = Uri.parse('$baseUrl/borrow?user_id=$userId');

    final response = await http.get(
      url,
      headers: {'Accept': 'application/json'},
    );

    print('📤 GET to $url');
    print('🔁 Status Code: ${response.statusCode}');
    print('📥 Response Body: ${response.body}');

    if (response.statusCode == 200) {
      final json = jsonDecode(response.body);
      final List<dynamic> data = json['data'] ?? json;
      return data.map((e) => BorrowHistory.fromJson(e)).toList();
    } else {
      throw Exception('Gagal memuat daftar pinjaman');
    }
  }

  // ✅ Riwayat peminjaman
  static Future<List<BorrowHistory>> fetchBorrowHistory(String userId) async {
    final url = Uri.parse('$baseUrl/borrow/history?user_id=$userId');

    final response = await http.get(
      url,
      headers: {'Accept': 'application/json'},
    );

    print('📤 GET to $url');
    print('🔁 Status Code: ${response.statusCode}');
    print('📥 Response Body: ${response.body}');

    if (response.statusCode == 200) {
      final json = jsonDecode(response.body);
      final List<dynamic> data = json['data'] ?? json;
      return data.map((e) => BorrowHistory.fromJson(e)).toList();
    } else {
      throw Exception('Gagal memuat riwayat peminjaman');
    }
  }

  // ✅ Alias untuk dashboard
  static Future<List<BorrowHistory>> fetchUserLoans(String userId) async {
    return fetchBorrowedBooks(userId);
  }
}
