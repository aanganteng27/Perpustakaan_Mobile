import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/loan.dart'; // Gunakan model Loan yang baru kita update

class LoanService {
  // Pastikan IP Address ini sesuai dengan laptop/server kamu
  static const String baseUrl = 'http://192.168.100.26:8000/api';

  /// ✨ Membuat pengajuan pinjaman buku baru (Status: Pending)
  static Future<Loan> createLoan(String bookId, String userId) async {
    final url = Uri.parse('$baseUrl/loans');
    final bodyData = {'book_id': bookId, 'user_id': userId};

    final response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      body: jsonEncode(bodyData),
    );

    print('📤 POST $url | Status: ${response.statusCode}');

    if (response.statusCode == 200 || response.statusCode == 201) {
      final jsonResponse = jsonDecode(response.body);
      final data = jsonResponse['loan'];
      if (data == null) throw Exception('Data peminjaman kosong dari server');
      return Loan.fromJson(data);
    } else {
      // Mengambil pesan error dari backend (misal: "Stok buku habis")
      final errorMsg = jsonDecode(response.body)['message'] ?? 'Gagal meminjam buku';
      throw Exception(errorMsg);
    }
  }

  /// ✨ Ambil semua daftar pinjaman milik user
  static Future<List<Loan>> fetchUserLoans(String userId) async {
    final url = Uri.parse('$baseUrl/loans?user_id=$userId');

    final response = await http.get(
      url,
      headers: {'Accept': 'application/json'},
    );

    print('📤 GET $url | Status: ${response.statusCode}');

    if (response.statusCode == 200) {
      final jsonResponse = jsonDecode(response.body);
      // Backend kita mengirim data dalam format: { status: 'success', data: [...] }
      final dataList = (jsonResponse['data'] as List<dynamic>?) ?? [];
      return dataList.map((e) => Loan.fromJson(e)).toList();
    } else {
      print('📥 Error Body: ${response.body}');
      return [];
    }
  }

  /// ✨ Melaporkan buku hilang (API route untuk Flutter)
  static Future<Loan> reportLost(String loanId) async {
    final url = Uri.parse('$baseUrl/loans/$loanId/lost');

    final response = await http.put(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    );

    print('📤 PUT $url | Status: ${response.statusCode}');

    if (response.statusCode == 200) {
      final jsonResponse = jsonDecode(response.body);
      return Loan.fromJson(jsonResponse['loan']);
    } else {
      final errorMsg = jsonDecode(response.body)['message'] ?? 'Gagal melaporkan buku hilang';
      throw Exception(errorMsg);
    }
  }

  // Catatan: Fungsi returnBook (kembalikan) biasanya dilakukan oleh ADMIN 
  // melalui Dashboard. Tapi jika kamu ingin user bisa klik "Kembalikan" 
  // dari aplikasi, kamu bisa aktifkan fungsi ini.
  static Future<void> returnBook(String loanId) async {
    final url = Uri.parse('$baseUrl/loans/$loanId/return');
    
    final response = await http.put(
      url,
      headers: {'Accept': 'application/json'},
    );

    if (response.statusCode != 200) {
      throw Exception('Gagal memproses pengembalian');
    }
  }
}