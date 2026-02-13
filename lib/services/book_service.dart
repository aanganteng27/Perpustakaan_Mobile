import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/book.dart';

class BookService {
  static const String apiUrl = 'http://192.168.100.26:8000/api/books';

  static Future<List<Book>> fetchBooks() async {
    try {
      final response = await http.get(
        Uri.parse(apiUrl),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        print("✅ RESPONSE: $jsonData");

        List<dynamic> bookList;

        if (jsonData is List) {
          bookList = jsonData;
        } else if (jsonData is Map && jsonData.containsKey('data')) {
          bookList = jsonData['data'];
        } else {
          throw Exception("Format data buku tidak dikenali");
        }

        return bookList.map<Book>((bookJson) {
          final Map<String, dynamic> modifiedJson = {
            ...bookJson,
            'cover_url': bookJson['cover_url'], // pakai route baru
          };
          return Book.fromJson(modifiedJson);
        }).toList();
      } else {
        print('❌ RESPONSE ERROR (${response.statusCode}): ${response.body}');
        throw Exception(
          'Gagal mengambil data buku (Kode: ${response.statusCode})',
        );
      }
    } catch (e) {
      print('❌ ERROR FETCHING BOOKS: $e');
      throw Exception('Terjadi kesalahan saat mengambil data buku: $e');
    }
  }
}
