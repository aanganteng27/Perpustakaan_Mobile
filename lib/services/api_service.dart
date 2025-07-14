import 'dart:convert';
import 'package:http/http.dart' as http;

import '../models/book.dart';
import '../models/loan.dart';

class ApiService {
  // Ganti dengan IP lokal server Laravel kamu (sesuai ipconfig)
  static const String baseUrl = 'http://192.168.100.26:8000';

  // Ambil semua buku
  Future<List<Book>> fetchBooks() async {
    final response = await http.get(
      Uri.parse('$baseUrl/api/admin/books'),
      headers: {'Accept': 'application/json'},
    );

    if (response.statusCode == 200) {
      final jsonData = jsonDecode(response.body);
      final List<dynamic> bookList =
          jsonData is List ? jsonData : (jsonData['data'] ?? []);

      return bookList.map((json) => Book.fromJson(json)).toList();
    } else {
      throw Exception(
        'Gagal mengambil data buku (Status ${response.statusCode})',
      );
    }
  }

  // Ambil data peminjaman berdasarkan user_id
  Future<List<Loan>> fetchLoans(String userId) async {
    final response = await http.get(
      Uri.parse('$baseUrl/api/loans?user_id=$userId'),
      headers: {'Accept': 'application/json'},
    );

    if (response.statusCode == 200) {
      final jsonData = jsonDecode(response.body);
      final List<dynamic> loanList =
          jsonData is List ? jsonData : (jsonData['data'] ?? []);

      return loanList.map((json) => Loan.fromJson(json)).toList();
    } else {
      throw Exception(
        'Gagal mengambil data peminjaman (Status ${response.statusCode})',
      );
    }
  }

  // Ambil total denda berdasarkan user_id
  Future<double> fetchFines(String userId) async {
    final response = await http.get(
      Uri.parse('$baseUrl/api/fines?user_id=$userId'),
      headers: {'Accept': 'application/json'},
    );

    if (response.statusCode == 200) {
      final jsonData = jsonDecode(response.body);
      return (jsonData['total_fines'] as num?)?.toDouble() ?? 0.0;
    } else {
      throw Exception(
        'Gagal mengambil data denda (Status ${response.statusCode})',
      );
    }
  }

  // Update status denda
  Future<bool> updateFine(String fineId, Map<String, dynamic> body) async {
    final response = await http.put(
      Uri.parse('$baseUrl/api/fines/$fineId'),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      body: jsonEncode(body),
    );

    return response.statusCode == 200;
  }
}
